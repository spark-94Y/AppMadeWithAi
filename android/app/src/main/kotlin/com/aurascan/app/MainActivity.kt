package com.aurascan.app

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "com.aurascan.app/usage_stats"

    data class TimeWindow(val start: Long, val end: Long)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getScreenTime" -> {
                    if (hasUsageStatsPermission()) {
                        result.success(getDailyScreenTime())
                    } else {
                        result.success(-1.0)
                    }
                }
                "requestPermission" -> {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                }
                "checkPermission" -> {
                    result.success(hasUsageStatsPermission())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun getDailyScreenTime(): Double {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()
        val launchablePackages = getLaunchablePackages()
        val unlockSessions = getUnlockSessions(
            usageStatsManager = usageStatsManager,
            midnight = startTime,
            endTime = endTime
        )

        val totalByEvents = calculateByUsageEvents(
            usageStatsManager = usageStatsManager,
            midnight = startTime,
            endTime = endTime,
            launchablePackages = launchablePackages,
            unlockSessions = unlockSessions
        )
        val totalByStats = calculateByUsageStats(
            usageStatsManager = usageStatsManager,
            startTime = startTime,
            endTime = endTime,
            launchablePackages = launchablePackages
        )
        val totalBySessions = unlockSessions.sumOf { (it.end - it.start).coerceAtLeast(0L) }

        // Use the higher of app-foreground and unlock-session totals so the value keeps
        // progressing even when one signal stream is delayed on specific OEM builds.
        val sessionAware = maxOf(totalByEvents, totalBySessions)
        val totalTimeMillis = maxOf(sessionAware, totalByStats)
        return totalTimeMillis.toDouble() / (1000 * 60 * 60)
    }

    private fun getUnlockSessions(
        usageStatsManager: UsageStatsManager,
        midnight: Long,
        endTime: Long
    ): List<TimeWindow> {
        val queryStart = midnight - (1000L * 60 * 60 * 12)
        val events = usageStatsManager.queryEvents(queryStart, endTime)
        val event = UsageEvents.Event()
        val sessions = mutableListOf<TimeWindow>()

        var unlockedSince: Long? = null
        var sawKeyguardSignal = false

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            when (event.eventType) {
                UsageEvents.Event.KEYGUARD_HIDDEN -> {
                    sawKeyguardSignal = true
                    if (unlockedSince == null) {
                        unlockedSince = maxOf(event.timeStamp, midnight)
                    }
                }

                UsageEvents.Event.KEYGUARD_SHOWN -> {
                    sawKeyguardSignal = true
                    val startedAt = unlockedSince ?: midnight
                    val effectiveStart = maxOf(startedAt, midnight)
                    if (event.timeStamp > effectiveStart) {
                        sessions.add(TimeWindow(effectiveStart, event.timeStamp))
                    }
                    unlockedSince = null
                }
            }
        }

        if (unlockedSince != null && endTime > unlockedSince) {
            sessions.add(TimeWindow(maxOf(unlockedSince, midnight), endTime))
        }

        // Some OEMs do not emit KEYGUARD events consistently.
        return if (sawKeyguardSignal) sessions else emptyList()
    }

    private fun calculateByUsageEvents(
        usageStatsManager: UsageStatsManager,
        midnight: Long,
        endTime: Long,
        launchablePackages: Set<String>,
        unlockSessions: List<TimeWindow>
    ): Long {
        // Look back before midnight so sessions crossing midnight are counted correctly.
        val queryStart = midnight - (1000L * 60 * 60 * 12)
        val events = usageStatsManager.queryEvents(queryStart, endTime)
        val event = UsageEvents.Event()
        val foregroundStartByPackage = mutableMapOf<String, Long>()
        var totalTimeMillis = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkgName = event.packageName ?: continue
            if (!isTrackablePackage(pkgName, launchablePackages)) continue

            when (event.eventType) {
                UsageEvents.Event.MOVE_TO_FOREGROUND,
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    // Preserve earliest active timestamp for this package.
                    if (!foregroundStartByPackage.containsKey(pkgName)) {
                        foregroundStartByPackage[pkgName] = event.timeStamp
                    }
                }
                UsageEvents.Event.MOVE_TO_BACKGROUND,
                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.ACTIVITY_STOPPED -> {
                    val startedAt = foregroundStartByPackage.remove(pkgName) ?: continue
                    val effectiveStart = maxOf(startedAt, midnight)
                    if (event.timeStamp > effectiveStart) {
                        totalTimeMillis += overlapDuration(
                            start = effectiveStart,
                            end = event.timeStamp,
                            sessions = unlockSessions
                        )
                    }
                }
            }
        }

        // Count sessions still in foreground at query end.
        for ((_, startedAt) in foregroundStartByPackage) {
            val effectiveStart = maxOf(startedAt, midnight)
            if (endTime > effectiveStart) {
                totalTimeMillis += overlapDuration(
                    start = effectiveStart,
                    end = endTime,
                    sessions = unlockSessions
                )
            }
        }

        return totalTimeMillis
    }

    private fun overlapDuration(start: Long, end: Long, sessions: List<TimeWindow>): Long {
        if (end <= start) return 0L
        if (sessions.isEmpty()) return end - start

        var total = 0L
        for (session in sessions) {
            if (session.end <= start) continue
            if (session.start >= end) break
            val overlapStart = maxOf(start, session.start)
            val overlapEnd = minOf(end, session.end)
            if (overlapEnd > overlapStart) {
                total += (overlapEnd - overlapStart)
            }
        }
        return total
    }

    private fun calculateByUsageStats(
        usageStatsManager: UsageStatsManager,
        startTime: Long,
        endTime: Long,
        launchablePackages: Set<String>
    ): Long {
        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        var totalTimeMillis = 0L
        for (usage in stats) {
            val pkgName = usage.packageName ?: continue
            if (!isTrackablePackage(pkgName, launchablePackages)) continue

            val appTime = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                usage.totalTimeVisible
            } else {
                usage.totalTimeInForeground
            }
            if (appTime > 0) totalTimeMillis += appTime
        }
        return totalTimeMillis
    }

    private fun isTrackablePackage(pkgName: String, launchablePackages: Set<String>): Boolean {
        if (pkgName == packageName) return false
        if (pkgName == "android" || pkgName == "com.android.systemui") return false
        return launchablePackages.contains(pkgName)
    }

    private fun getLaunchablePackages(): Set<String> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return packageManager.queryIntentActivities(intent, 0)
            .mapNotNull { it.activityInfo?.packageName }
            .toSet()
    }
}
