# NOOR (نور) — Design System Specification

**Design System Lead:** Senior Product Designer & Mobile UI/UX Architect  
**Approved Palette:** Parchment & Pine  
**Status:** Active Production Specification  
**Version:** 1.0.0  

---

## 1. Design Philosophy & Principles

NOOR is engineered as a calm, trustworthy, accessible, and distraction-free Islamic companion. It rejects the commercialization of worship, intrusive ads, subscription paywalls, and manipulative gamification loops.

### Foundational Principles
1. **Sacred Typography First:** The Holy Quran and Prophetic Hadiths are visually paramount. UI chrome must never compete with or distract from the sacred text.
2. **Contemplative Restraint:** A zero-elevation, tactile parchment aesthetic avoids noisy drop shadows, garish gradients, and aggressive animations.
3. **Inclusive Ergonomics & Accessibility:** High contrast (AAA targets for body and verse text), accessible 48×48dp minimum touch targets, dynamic type scaling support, and native RTL alignment.
4. **Offline Sanctuary:** Zero network dependencies for core worship journeys. All styling, typography, prayers, and content reside permanently on device.

---

## 2. Color Palette & Semantic Tokens

NOOR uses the approved five-color core palette:
- **Pine Teal (`#0E4749`)**: Primary brand color representing life, peace, and spiritual depth.
- **Antique Gold (`#C9A24B`)**: Sacred highlight accent applied with strict restraint.
- **Warm Ivory (`#FAF8F4`)**: Organic parchment ground that reduces eye strain and screen glare.
- **Deep Obsidian (`#0F1615`)**: Contemplative dark mode ground optimized for OLED displays.
- **Charcoal (`#1B2423`)**: High-contrast, warm dark text with 14.2:1 AAA contrast against ivory.

### 2.1 Color Tokens Table

| Token | Light Theme | Dark Theme | Purpose / Usage |
| :--- | :--- | :--- | :--- |
| `AppColors.tealPrimary` | `#0E4749` | `#6FBFB4` (accent) | Primary branding, buttons, active elements |
| `AppColors.gold` | `#C9A24B` | `#C9A24B` | Sacred accent, Ayah rosettes, prayer highlight |
| `AppColors.background(context)` | `#FAF8F4` (Warm Ivory) | `#0F1615` (Obsidian) | Full screen scaffold background |
| `AppColors.surface(context)` | `#FFFFFF` | `#17201F` | Card surfaces, dialogs, sheets |
| `AppColors.surfaceSubtle(context)` | `#F3EFE6` | `#1D2827` | Chip background, search input fill |
| `AppColors.cardBorder(context)` | `#EAE4D4` | `#243230` | Subtle 1.0px card and container borders |
| `AppColors.divider(context)` | `#E5DFC9` | `#2B3A38` | Structural dividers, tab bar borders |
| `AppColors.textPrimary(context)` | `#1B2423` (Charcoal) | `#EDEDED` (Chalk) | Primary headings, titles, verse text |
| `AppColors.textSecondary(context)` | `#5A6664` | `#A0ABA9` | Translations, body text, subheadings |
| `AppColors.textTertiary(context)` | `#8A9694` | `#6B7775` | Input placeholders, captions, disabled states |
| `AppColors.accent(context)` | `#0E4749` (Teal) | `#C9A24B` (Gold) | Active highlight matching theme contrast |
| `AppColors.accentSubtle(context)` | `Teal (12% alpha)` | `Gold (15% alpha)` | Badges, active chip fills, icon containers |
| `AppColors.accentBorder(context)` | `Teal (25% alpha)` | `Gold (25% alpha)` | Border around highlighted cards |
| `AppColors.error` | `#B3261E` | `#B3261E` | Destructive actions, calculation errors |
| `AppColors.success` | `#2E7D32` | `#2E7D32` | Verified status badges, checkmarks |

---

## 3. Typographic System

NOOR maintains strict boundaries between Quranic Uthmani typography, Prophetic Hadith Arabic typography, and the general application UI.

### 3.1 Font Families
- **`AmiriQuran`**: Reserved strictly for the Holy Quran Uthmani text. Rendered with a generous `height: 2.1` line-height to guarantee that multi-level vowel diacritics (*Tashkeel*) and pause signs (*Al-Waqf*) never clip.
- **`Amiri`**: Used for classical Arabic Hadith matn and high-dignity Arabic display labels.
- **System Naskh / Sans-Serif**: Used for general UI, buttons, and English translations to ensure maximum platform readability and full Dynamic Type scaling compatibility.

### 3.2 Typographic Hierarchy Table

| Token Method | Size (sp) | Weight | Line Height | Usage |
| :--- | :--- | :--- | :--- | :--- |
| `AppTypography.quranVerse(context)` | 20.0–32.0 (default 24.0) | Normal | 2.1 | Quran Uthmani text flow |
| `AppTypography.hadithArabic(context)` | 18.0–22.0 (default 18.0) | Normal | 1.9 | Hadith Arabic text |
| `AppTypography.translation(context)` | 14.0 | Normal | 1.6 | Verse English translations |
| `AppTypography.headlineLarge(context)` | 22.0 | Bold | 1.4 | Prominent screen titles |
| `AppTypography.headlineMedium(context)` | 18.0 | Semi-bold | 1.4 | Subheaders, section group titles |
| `AppTypography.cardTitle(context)` | 16.0 | Semi-bold | 1.4 | Card headers, list item titles |
| `AppTypography.sectionHeaderTitle(context)` | 15.0 | Bold | 1.3 | Category & section dividers |
| `AppTypography.bodyMedium(context)` | 14.0 | Normal | 1.5 | General descriptions, info dialogs |
| `AppTypography.bodySmall(context)` | 12.0 | Normal | 1.4 | Secondary notes, attributions |
| `AppTypography.badge(context)` | 11.5 | Bold | 1.2 | Status pills, tags, number badges |
| `AppTypography.caption(context)` | 12.0 | Normal | 1.4 | Captions, timestamps, counts |
| `AppTypography.searchHint(context)` | 14.0 | Normal | 1.3 | Search input placeholder |
| `AppTypography.button(context)` | 14.0 | Semi-bold | 1.2 | Interactive buttons and CTAs |

---

## 4. Spacing, Shapes & Layout Grid

NOOR follows a disciplined 4pt/8pt grid:

- **Metrics**:
  - `xxs`: 2.0 dp
  - `xs`: 4.0 dp
  - `sm`: 8.0 dp
  - `md`: 12.0 dp
  - `base`: 16.0 dp
  - `lg`: 20.0 dp
  - `xl`: 24.0 dp
  - `xxl`: 32.0 dp
  - `hero`: 48.0 dp
- **Border Radii**:
  - `radiusSm`: 8.0 dp (Badges, inner icons)
  - `radiusMd`: 12.0 dp (Inputs, buttons)
  - `radiusLg`: 16.0 dp (Cards, modal sheets)
  - `radiusXl`: 24.0 dp (Hero panels)
  - `radiusPill`: 999.0 dp (Chips, tags)
- **Zero Elevation**:
  - Drops shadows are avoided in favor of crisp 1.0dp borders (`AppColors.cardBorder(context)`).

---

## 5. Core Reusable Component Library

All screens must utilize these standardized components rather than re-implementing raw containers:

1. **`AppCard`**: Zero-elevation card container with 16dp radius, 1.0dp border, and accessible touch feedback.
2. **`AppButton`**: Primary, secondary, outline, and ghost buttons with strictly enforced 48dp minimum touch height.
3. **`AppChip`**: Interactive pill chip supporting `onSelected` or `onTap`, leading icons, and badge counters. Replaces raw `ChoiceChip` and `FilterChip`.
4. **`AppBadge`**: Standardized status indicator (e.g. Sahih grading, Surah numbers, licensing deeds).
5. **`AppSearchField`**: Unified search input with 48dp touch-target clear button and RTL support.
6. **`AppSectionHeader`**: Clean section header with optional icon, subtitle, and trailing action button.
7. **`AppDialog`**: Overflow-safe dialog conforming to Parchment & Pine design tokens. Replaces raw `AlertDialog`.
8. **`AppStateWidget`**: Pre-built `.loading()`, `.empty()`, and `.error()` state views with actionable buttons.
9. **`AyahRosette`**: Sacred geometric verse ending rosette rendering the Arabic Ayah number.
10. **`NoorAppBar`**: Top app bar with brand emblem, title, and persistent settings action (`⚙`).

---

## 6. Accessibility & RTL Conventions

1. **Touch Targets**: Every interactive element must satisfy the WCAG 2.1 minimum of 48×48dp via `AccessibleTapTarget`.
2. **Color Contrast**: Body and Quran text maintain > 14:1 AAA contrast in both Light and Dark themes. Secondary text exceeds 4.5:1 AA contrast.
3. **Right-to-Left (RTL)**:
   - Natural Arabic text alignment is strictly right-aligned (`TextAlign.right` or `TextAlign.start` in RTL).
   - Distorted justified alignment (`TextAlign.justify`) is prohibited for Arabic script.
   - Chevron navigation icons flip automatically based on locale direction.
4. **Dynamic Scaling**: Text layouts must remain overflow-free up to 200% system font scaling.
