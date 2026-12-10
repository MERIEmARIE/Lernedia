# Lernedia — Frontend Style Guide

## 1. Introduction

This document defines the common design styles and frontend conventions used in the Lernedia Flutter application.

All frontend developers must follow these shared styles when implementing screens and reusable widgets.

The purpose is to:
- Maintain visual consistency across the application.
- Avoid duplicated styling code.
- Make the frontend easier to maintain.
- Ensure that all screens follow the Figma design.
- Allow global design changes without modifying every screen individually.

**Figma is the main visual reference for the application.**

---

## 2. Theme Folder Structure

All shared styles are located in:

```text
lib/
└── core/
    └── theme/
        ├── app_colors.dart
        ├── app_text_styles.dart
        ├── app_spacing.dart
        └── app_theme.dart
```

### File responsibilities

| File | Responsibility |
|---|---|
| `app_colors.dart` | Defines the application's color palette. |
| `app_text_styles.dart` | Defines shared typography styles. |
| `app_spacing.dart` | Defines spacing, dimensions and border radii. |
| `app_theme.dart` | Configures the global Flutter theme and components. |

---

## 3. Dependencies

The project uses the `google_fonts` package for typography.

Installation:

```bash
flutter pub add google_fonts
```

After pulling the latest project changes, run:

```bash
flutter pub get
```

**Important:** The dependency is already included in the project's `pubspec.yaml`. Teammates do not need to add it again.

Google Fonts may require an internet connection to download fonts at runtime. For offline or production use, consider bundling the font files locally.

---

## 4. Color Palette

The following colors are taken from the Lernedia design.

| Color name | Hexadecimal | Usage |
|---|---|---|
| Midnight | `#00030E` | Deep dark elements |
| Navy | `#0B0E1A` | Dark interface elements |
| Plum Ink | `#2C1B2F` | Main text and headings |
| Action | `#5E3A5C` | Primary actions and buttons |
| Mauve | `#B47A9A` | Secondary accents |
| Blush | `#F3E9EC` | Main background |
| Blush Dark | `#E3CBD6` | Highlighted and selected backgrounds |
| White | `#FFFFFF` | Cards and surfaces |

### Semantic colors

The application also provides semantic aliases:

| Name | Purpose |
|---|---|
| `background` | Main screen background |
| `surface` | Card and input backgrounds |
| `textPrimary` | Main text |
| `textSecondary` | Supporting text |
| `border` | Component borders |
| `primary` | Primary actions |
| `selected` | Selected elements |

### Usage example

```dart
Container(
  color: AppColors.background,
)
```

For text:

```dart
Text(
  'Welcome to Lernedia',
  style: AppTextStyles.heading,
)
```

**Rule:** Always use `AppColors` instead of manually defining hexadecimal colors in individual screens.

---

## 5. Typography

Lernedia uses two font families:

### Lora

Used for:
- Main headings.
- Editorial titles.
- Article-reading content.

### Inter

Used for:
- Body text.
- Buttons.
- Supporting descriptions.
- Labels.
- Form fields.

### Typography specifications

| Style | Font | Size | Line height |
|---|---|---:|---:|
| Heading | Lora | 28 px | Default |
| Title | Lora | 22 px | Default |
| Reader | Lora | 16 px | 28 px |
| Body | Inter | 15 px | 22.5 px |
| Supporting | Inter | 13 px | 19.5 px |
| Button | Inter | 14 px | Default |
| Label | Inter | 12 px | Default |

The heading, title, button and label sizes are initial implementation choices. The body, reader and supporting sizes follow the design specifications.

### Usage examples

Heading:

```dart
Text(
  'Welcome to Lernedia',
  style: AppTextStyles.heading,
)
```

Article content:

```dart
Text(
  articleContent,
  style: AppTextStyles.reader,
)
```

Supporting text:

```dart
Text(
  'Your learning journey starts here.',
  style: AppTextStyles.supporting,
)
```

**Rule:** Use the shared typography styles instead of defining font sizes and families repeatedly.

---

## 6. Spacing and Dimensions

The shared spacing scale is:

| Token | Value |
|---|---:|
| `xs` | 4 px |
| `sm` | 8 px |
| `md` | 16 px |
| `lg` | 24 px |
| `xl` | 32 px |
| `xxl` | 40 px |

Other dimensions:

| Element | Value |
|---|---:|
| Screen padding | 24 px |
| Button height | 54 px |
| Control radius | 12 px |
| Card radius | 18 px |
| Pill radius | 100 px |
| Border width | 1 px |

### Usage examples

Spacing:

```dart
Padding(
  padding: const EdgeInsets.all(AppSpacing.lg),
  child: YourWidget(),
)
```

Rounded corners:

```dart
BorderRadius.circular(AppRadius.card)
```

**Rule:** Prefer the predefined spacing and radius values whenever possible.

---

## 7. Global Flutter Theme

The global theme is configured in `app_theme.dart`.

It defines the default appearance of:

- Scaffold backgrounds.
- Color scheme.
- AppBars.
- Elevated buttons.
- Outlined buttons.
- Input fields.
- Dividers.
- Default text theme.

The theme must be connected to the root `MaterialApp`:

```dart
MaterialApp(
  theme: AppTheme.lightTheme,
  // Other application configuration
)
```

### Buttons

Use standard Flutter buttons:

```dart
ElevatedButton(
  onPressed: () {},
  child: const Text('Continue'),
)
```

```dart
OutlinedButton(
  onPressed: () {},
  child: const Text('Cancel'),
)
```

Their default appearance comes from the global theme.

### Input fields

Use Flutter's `TextField` or `TextFormField`.

```dart
TextField(
  decoration: const InputDecoration(
    labelText: 'Email address',
    hintText: 'Enter your email',
  ),
)
```

Their default background, padding, border and focused appearance are configured globally.

---

## 8. Development Guidelines

All frontend developers should follow these conventions:

1. Use `AppColors` for shared colors.
2. Use `AppTextStyles` for shared typography.
3. Use `AppSpacing` and `AppRadius` for dimensions.
4. Use the global `AppTheme` for standard Flutter components.
5. Avoid duplicating shared styles inside individual screens.
6. Keep feature-specific widgets within their corresponding feature folders when appropriate.
7. Do not independently modify shared theme files without informing the team.
8. If a new shared style is needed, coordinate with the team before adding it.
9. Follow the Figma design when implementing screens.
10. Test the interface on the available target devices.

---

## 9. Updating the Design System

When the Figma design changes:

1. Identify the affected design token.
2. Update the corresponding shared theme file.
3. Inform the frontend team.
4. Verify that existing screens still look correct.
5. Commit and communicate the changes.

For example, if the primary action color changes, update `AppColors.action` instead of modifying every button individually.

---

## 10. Git Collaboration

The shared theme is maintained through the common frontend structure branch:

```text
chore/frontend-structure-and-theme
```

Suggested commit message:

```text
chore: add shared frontend styles and documentation
```

Files included in the shared theme contribution:

- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_text_styles.dart`
- `lib/core/theme/app_spacing.dart`
- `lib/core/theme/app_theme.dart`
- `lib/app/app.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `docs/FRONTEND_STYLE_GUIDE.md`

After the Pull Request is merged, teammates should pull the latest changes and run:

```bash
flutter pub get
```

---

## 11. Final Convention

All frontend developers should