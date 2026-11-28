---
name: flutter-apk-github-actions
description: Use to build a Flutter Android APK in the cloud with GitHub Actions and publish it as a release, so no local Android SDK is needed (works from a phone).
---

# Flutter APK via GitHub Actions

Create `.github/workflows/build-apk.yml`:

```yaml
name: Build APK
on:
  push:
    branches: [main]
    tags: ['v*']
  workflow_dispatch:
permissions:
  contents: write
jobs:
  apk:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: '17' }
      - uses: subosito/flutter-action@v2
        with: { channel: stable, cache: true }
      - run: flutter pub get
      - run: flutter analyze --no-fatal-infos
      - run: flutter test
      - run: flutter build apk --release --split-per-abi
      - uses: actions/upload-artifact@v4
        with: { name: apk, path: build/app/outputs/flutter-apk/*.apk }
      - name: Release
        if: startsWith(github.ref, 'refs/tags/v')
        uses: softprops/action-gh-release@v2
        with: { files: build/app/outputs/flutter-apk/*.apk }
```

Notes:
- Most phones need `app-arm64-v8a-release.apk`.
- Release builds signed with the debug key install fine for testing. For Play Store, create a keystore, store it as GitHub Secrets (base64) and never commit it.
- If the repo has no `android/` folder: `flutter create --platforms=android .` first.
- Common failures: Java version (use 17), `minSdk` too low for a plugin (raise in `android/app/build.gradle`), missing `INTERNET` permission in release manifest.
- Verify: `gh run watch`, then `gh release view --json assets`. State clearly that the APK was built but not installed/tested unless a human confirmed.
