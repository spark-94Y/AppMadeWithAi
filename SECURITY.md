# Security Guidelines for AuraScan

## 🔒 Sensitive Files NOT to Commit

### Never commit these files to GitHub:
- **.env, .env.local** - Environment variables with API keys, tokens, secrets
- **android/key.properties** - Android signing key configuration
- **android/**/*.jks, **.keystore** - Android keystore files
- **google-services.json** - Firebase credentials
- **GoogleService-Info.plist** - iOS Firebase credentials
- **secrets.json, credentials.json** - Any authentication tokens
- **local.properties** - Local development configuration

### Automatically Ignored:
- All `/build/` directories (build artifacts, temporary files)
- `.gradle/` - Gradle cache
- `.idea/` - IDE settings
- `.vscode/` - VS Code settings
- `.dart_tool/` - Dart toolchain cache
- `pubspec.lock` - Can be regenerated

## 📋 Pre-commit Checklist

Before pushing to GitHub, verify:
- [ ] No API keys or tokens in code
- [ ] No private signing keys committed
- [ ] No `.env` files committed
- [ ] Build artifacts excluded (.apk, .aab not in repo)
- [ ] Android keystore (.jks) not committed
- [ ] No personal/debug data in commits
- [ ] No credentials in git history

## 🔑 Handling Sensitive Data

If you accidentally commit sensitive data:
1. **Never** just delete and re-commit - it stays in git history
2. Use `git filter-branch` or `git-filter-repo` to remove from history
3. **Rotate all exposed credentials immediately**
4. Force-push only if repo is private

Example removal:
```bash
git rm --cached .env
git filter-branch --tree-filter 'rm -f .env' HEAD
```

## 📦 Environment Variables Template

Create a `.env.example` file (safe to commit) showing required variables:
```
GOOGLE_MAPS_API_KEY=your_api_key_here
FIREBASE_PROJECT_ID=your_project_id
DEBUG_MODE=false
```

## 🛡️ Best Practices

1. **Use `.env.example`** - Commit template, not actual secrets
2. **Rotate keys regularly** - Don't rely on gitignore alone
3. **Use GitHub Secrets** - For CI/CD, use repository secrets
4. **Review history** - Regularly audit git history for leaks
5. **Use git hooks** - Prevent accidental commits with pre-commit hooks

## 🚀 Safe Deployment

- Always use signed APKs for production
- Never hardcode credentials in code
- Use Android Keystore properly
- Implement secure credential storage
