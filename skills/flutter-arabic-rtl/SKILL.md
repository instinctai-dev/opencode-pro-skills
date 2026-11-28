---
name: flutter-arabic-rtl
description: Use when building or reviewing Flutter UI for Arabic-first (RTL) apps: localization, fonts, directionality, spacing, and professional look.
---

# Flutter Arabic-first (RTL)

Setup:
- `flutter_localizations` + `intl` in pubspec; `MaterialApp(locale: Locale('ar'), supportedLocales: [Locale('ar'), Locale('en')], localizationsDelegates: GlobalMaterialLocalizations.delegates)`.
- Use Google Fonts via the `google_fonts` package or bundle a font (Cairo, Tajawal, Noto Kufi Arabic, IBM Plex Sans Arabic). Bundling works offline.
- Put all strings in ARB files (`lib/l10n/app_ar.arb`, `app_en.arb`), not hardcoded.

Layout rules:
- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start/end`, never `left/right`.
- Icons that imply direction (back, forward, progress) must mirror: use `Directionality`-aware icons or `matchTextDirection: true`.
- Numbers: decide Arabic-Indic vs Western digits once, apply everywhere with `intl` `NumberFormat`.
- Mixed text (English words, URLs) inside Arabic: wrap in `Directionality(textDirection: TextDirection.ltr)` when needed.
- Line height 1.4+ for Arabic; avoid letter spacing (breaks joining).
- Charts and timelines: check they flow right to left.

Professional polish: Material 3, one seed color, light + dark theme, consistent 8pt spacing, empty states, loading states, error states with a retry button, touch targets at least 48dp.

Verify with `flutter analyze`, a widget test that pumps the app in `ar`, and screenshots if a device or web build is available.
