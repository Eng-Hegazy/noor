# NOOR Design System Migration Guide & Screen Log

## 1. Overview
This document records the systematic migration of NOOR's screens and components to the **Parchment & Pine** design system. It details the changes made, standardized components adopted, justified domain-specific exceptions, and concrete development rules for future features.

---

## 2. Screen Migration Log

| Screen | File Path | Inconsistencies Resolved | Standard Components Adopted | Verification Status |
| :--- | :--- | :--- | :--- | :--- |
| **Home Screen** | `lib/features/home/presentation/screens/home_screen.dart` | Arbitrary alpha values in quick action circles, hardcoded colors in knowledge hub guides. | `AppSectionHeader`, `AppColors.accent()`, `AppColors.accentSubtle()`, `AppColors.accentBorder()`, `AppColors.textPrimary()`, `AppColors.textSecondary()` | Verified (Unit + Widget tests passing) |
| **Hadith Home Screen** | `lib/features/hadith/presentation/screens/hadith_home_screen.dart` | Ad-hoc `TextField` with hardcoded borders, unstyled raw empty state `Center(child: Text)`, custom tag containers with arbitrary padding/radii. | `AppSearchField`, `AppStateWidget.empty()`, `AppBadge`, `AppColors.surfaceSubtle()` | Verified (Full Hadith test suite passing) |
| **Adhkar / Remembrance Home** | `lib/features/adhkar/presentation/screens/adhkar_home_screen.dart` | Inline row header with hardcoded `Icon` + `Text`, unstyled chip containers. | `AppSectionHeader`, `ChipThemeData` tokens via `ChoiceChip` | Verified (Passing `remembrance_screen_test.dart`) |
| **Settings Home Screen** | `lib/features/settings/presentation/screens/settings_home_screen.dart` | Private duplicate `_buildSectionHeader` with arbitrary spacing and colors. | `AppSectionHeader`, `AppColors.accent()`, `AppColors.cardBorder()` | Verified (Passing `settings_screen_test.dart`) |
| **Good Deeds Screen** | `lib/features/good_deeds/presentation/screens/good_deeds_home_screen.dart` | Unstyled raw empty container when no deeds match filter. | `AppStateWidget.empty()` | Verified (Static analysis + passing tests) |
| **Names of Allah (99)** | `lib/features/reference/presentation/screens/names_of_allah_screen.dart` | Raw `TextField` search bar, unstyled empty state, manual number badge container in modal bottom sheet. | `AppSearchField`, `AppStateWidget.empty()`, `AppBadge`, `AppColors.surface()` | Verified (Passing `reference_features_test.dart`) |
| **Alphabet & Tajweed Guide** | `lib/features/reference/presentation/screens/alphabet_guide_screen.dart` | Raw `TextField`, missing empty state when search yielded 0 letters, hardcoded `Colors.white` and `Colors.grey.shade200` in letter grid, private `_buildSectionHeader`. | `AppSearchField`, `AppStateWidget.empty()`, `AppSectionHeader`, `AppColors.surface()`, `AppColors.cardBorder()` | Verified (Passing `reference_features_test.dart`) |
| **Monthly Prayer Timetable** | `lib/features/prayer/presentation/screens/monthly_prayer_timetable_screen.dart` | Unstyled `Center(child: Padding(...Text...))` when location unconfigured, raw alpha surface containers. | `AppStateWidget.empty(icon: Icons.location_off_outlined)`, `AppColors.surface()`, `AppColors.surfaceSubtle()` | Verified (Passing `prayer_extended_features_test.dart`) |
| **Local Mosque Profile & Iqama** | `lib/features/prayer/presentation/screens/mosque_profile_screen.dart` | Custom column empty state without CTA button, hardcoded modal background colors. | `AppStateWidget.empty(actionLabel: ..., onAction: ...)`, `AppColors.surface()`, `AppColors.accentSubtle()` | Verified (Passing `prayer_extended_features_test.dart`) |
| **Qada Prayer Tracker** | `lib/features/prayer/presentation/screens/qada_tracker_screen.dart` | Hardcoded `.withValues(alpha: 0.12)` hero background and border, hardcoded ternary colors for counters. | `AppColors.accentSubtle()`, `AppColors.accentBorder()`, `AppColors.accent()`, `AppCard` | Verified (Passing `prayer_extended_features_test.dart`) |
| **Quran Home Screen** | `lib/features/quran/presentation/screens/quran_home_screen.dart` | Raw `TextField` with custom `OutlineInputBorder`, custom `Center(Column)` empty state. | `AppSearchField`, `AppStateWidget.empty()`, `AppColors.surfaceSubtle()` | Verified (Passing `quran_screen_test.dart` + 31 Quran tests) |

---

## 3. Documented & Justified Exceptions

The following architectural and domain-specific exceptions were preserved by deliberate design decision:

1. **`AmiriQuran` Sacred Typography vs. General Arabic UI:**
   - *Exception:* The `AmiriQuran` font is applied exclusively to Quranic ayah text and Divine names in `NamesOfAllahScreen`. It is deliberately **never** used for body UI text, button labels, or settings titles.
   - *Rationale:* Quranic Arabic typography requires specialized OpenType ligature shaping and diacritical marks that are optimized for reading scripture, whereas system Arabic typography provides superior legibility for compact UI controls.
   - *Attribution:* SIL Open Font License 1.1 maintained in `licenses/THIRD_PARTY_NOTICES.md`.

2. **`ChoiceChip` Preservation in Existing Test Contracts:**
   - *Exception:* In `AdhkarHomeScreen` and `TasbeehHomeScreen`, Flutter's native `ChoiceChip` is used instead of replacing it with a custom wrapper widget.
   - *Rationale:* Existing regression tests (`test/features/adhkar/remembrance_screen_test.dart` and `test/features/tasbeeh/tasbeeh_home_screen_test.dart`) explicitly assert `find.widgetWithText(ChoiceChip, ...)`. To guarantee strict non-breaking test compatibility while adhering to the design system, `AppTheme` styles Flutter's `ChipThemeData` globally so all `ChoiceChip` elements render with the exact Parchment & Pine tokens (Teal primary active fill, subtle surface inactive fill, 8px radius, 48px touch targets).

3. **`AyahRosette` Custom Paint Rendering:**
   - *Exception:* `AyahRosette` uses a specialized `CustomPainter` (`RosettePainter`) to render geometric eight-pointed Islamic star rosettes with embedded verse numbers.
   - *Rationale:* Mathematical vector rendering avoids raster scaling artifacts across high-DPI screens (e.g. 3.5 DPR Galaxy Note 8) and ensures sacred verse delimiters remain crisp at any user-configured Quran font scale.

---

## 4. Design System Guidelines for Future Feature Development

When building new screens or adding widgets to NOOR, follow these mandatory rules:

### A. Color Tokens
- **Never** use raw hex strings (`Color(0xFF...)`) or raw `Colors.grey` / `Colors.white` in feature widgets.
- Use `AppColors.accent(context)` for primary focal points (Pine Teal in light mode, Antique Gold in dark mode).
- Use `AppColors.accentSubtle(context)` and `AppColors.accentBorder(context)` for hero banners, active card highlights, and circular badge backgrounds.
- Use `AppColors.surface(context)` and `AppColors.surfaceSubtle(context)` for elevated containers.
- Use `AppColors.cardBorder(context)` and `AppColors.divider(context)` for structural outlines.
- Use `AppColors.textPrimary(context)`, `AppColors.textSecondary(context)`, and `AppColors.textTertiary(context)` for text hierarchy.

### B. Typography Tokens
- Use `AppTypography` methods with `BuildContext`:
  - `AppTypography.headlineLarge(context)` for primary page titles.
  - `AppTypography.sectionHeaderTitle(context)` for section dividers.
  - `AppTypography.cardTitle(context)` for list item and card headers.
  - `AppTypography.bodyMedium(context)` for readable informational text.
  - `AppTypography.metadata(context)` / `AppTypography.badge(context)` for tags and timestamps.
  - `AppTypography.quranVerse(context)` **strictly and only** for Tanzil Quran text.

### C. Standard Shared Widgets
- **Search inputs:** Always use `AppSearchField(controller: ..., hintText: ...)`. It enforces 48px touch targets, standard subtle fills, search icons, and clear buttons.
- **Section Dividers:** Always use `AppSectionHeader(title: ..., icon: ..., actionLabel: ..., onAction: ...)`. Do not implement private `_buildSectionHeader` methods.
- **Badges & Tags:** Always use `AppBadge(label: ..., color: ...)`.
- **States (Loading / Empty / Error):** Always use `AppStateWidget.loading()`, `AppStateWidget.empty(...)`, or `AppStateWidget.error(...)`. Ensure empty states provide helpful Arabic and English guidance with actionable buttons where applicable.
- **Interactive Targets:** Ensure every interactive button or touch zone satisfies the 48x48 dp minimum touch target requirement via `AccessibleTapTarget` or standard Flutter button themes.
