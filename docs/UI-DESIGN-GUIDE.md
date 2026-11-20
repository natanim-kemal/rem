# rem UI Design Guide

> Living document for UI components and design decisions

> **Document status — partially current (2026-11-20).** The design philosophy is accurate, but the
> palette below is the original iOS-blue spec: the shipped app uses a teal accent
> (`#2FBF9A`/`#12836B`) and DM Sans, with transparent dividers (see `app_theme.dart`). The bottom bar
> has **4 tabs** (Home, Chat, Stats, You), not 5. The "Screens (To Be Implemented)" table is stale —
> all screens exist; see [CURRENT-STATE.md](CURRENT-STATE.md) §8 for the actual tokens.

---

## Design Philosophy

### Style: iOS-Inspired Minimal
- Clean, sophisticated iOS aesthetic
- Focus on typography and whitespace
- Subtle animations and transitions
- Depth through shadows and layering

### Color Palette: Monochromatic
```dart
// Light Mode (app_theme.dart)
background: #FFFFFF        // Pure white
surface: #FAFAF9
surfaceElevated: #F4F4F2   // Cards
textPrimary: #111111
textSecondary: #666666
textTertiary: #9A9A9A
divider: transparent

// Dark Mode
background: #0B0B0B
surface: #151515
surfaceElevated: #1E1E1E
textPrimary: #F5F5F5
textSecondary: #9B9B9B
textTertiary: #6B6B6B
divider: transparent

// Accent (minimal use)
accent: #2FBF9A            // teal (accentOnLight: #12836B)
destructive: #1A8A6E
```

### Rules
1. **NO EMOJIS** - Icons only
2. **Monochromatic** - Black/white with grayscale intensity
3. **Accent sparingly** - Blue only for primary actions
4. **Icons** - SF Symbols style (user-provided)
5. **Typography** - Clean, readable, hierarchy through weight

---

## Typography

### Font: DM Sans (via google_fonts)
```dart
// Hierarchy
largeTitle: 34px / Bold
title1: 28px / Bold  
title2: 22px / Bold
title3: 20px / Semibold
headline: 17px / Semibold
body: 17px / Regular
callout: 16px / Regular
subhead: 15px / Regular
footnote: 13px / Regular
caption: 12px / Regular
```

---

## Spacing & Layout

### iOS-Style Metrics
```dart
// Margins
screenHorizontal: 16px
screenVertical: 20px
cardPadding: 16px
listItemSpacing: 12px

// Corners
cardRadius: 12px
buttonRadius: 10px
searchRadius: 10px

// Shadows (for elevated cards)
shadowColor: #000000 @ 8%
shadowOffset: (0, 2)
shadowBlur: 8px
```

## Components

### Top App Bar
*Reference: User-provided image*

**Style:**
- Full-width, edge-to-edge
- Background: theme.scaffoldBackground
- No elevation/shadow (flat)

**Layout:**
```
[<] -------- [Title] -------- [Icon] [Icon]
```

**Elements:**
| Position | Element | Notes |
|----------|---------|-------|
| Left | Back chevron | Only on sub-screens (not home) |
| Center | Title | Semibold, white |
| Right | Action icons | 1-2 icons max |

**Home Screen Variation:**
```
[rem] ----------------------- [Filter] [Notif]
```
- Left-aligned large title "rem"
- Right action icons

**Dimensions:**
```dart
height: 44px (content) + safeArea
horizontalPadding: 16px
iconSize: 22px
titleSize: 17px / Semibold
backChevronSize: 28px
```

**Colors (theme-aware):**
- Background: theme.scaffoldBackground
- Title: theme.textPrimary
- Icons: theme.textPrimary (or theme.textSecondary for secondary)

---

### Bottom Navigation Bar
*Reference: User-provided image*

**Style:**
- Floating pill shape
- Background: theme.surface (white in light, dark gray in dark)
- Subtle shadow
- Positioned above screen bottom with margin
- Rounded corners (full radius / pill)

**Tabs (4):**
| # | Page | Icon (outlined) | Icon (filled) |
|---|------|-----------------|---------------|
| 1 | Home | house | house.fill |
| 2 | Chat | bubble | bubble.fill |
| 3 | Stats | chart.bar | chart.bar.fill |
| 4 | You | person | person.fill |

Add-item is a header action on Home, not a nav tab.

**States:**
- Active: Filled icon + accent color + label
- Inactive: Outlined icon + gray + label

**Dimensions:**
```dart
height: 70px
horizontalMargin: 24px
bottomMargin: 20px
iconSize: 24px
labelSize: 11px
itemSpacing: equal distribution
```

**Implementation:**
- Use `Container` with `BoxDecoration` for pill shape
- `Row` with `Expanded` children for equal spacing
- Wrap in `Positioned` at bottom of `Stack`

---

### List Items
- Full-width tap target
- Chevron for navigation
- Trailing accessories aligned right
- Dividers between items (not on last)

---

### Search Bar
*Reference: User-provided image*

**Style:**
- Pill shape, full width
- Background: theme.surfaceContainer
- No border

**Layout:**
```
[Search Icon] [Placeholder text...] [Filter Icon]
```

**Dimensions:**
```dart
height: 44px
horizontalMargin: 16px
borderRadius: 22px (full pill)
iconSize: 20px
textSize: 16px
internalPadding: 12px
```

---

### Filter Chips
*Reference: User-provided image*

**Style:**
- Horizontal scroll (no scrollbar)
- Pill-shaped chips
- Icon (optional) + text

**States:**
- **Inactive**: Outlined border, transparent fill
- **Active**: Filled with theme.surface, darker border

**rem Filters:**
| Chip | Icon |
|------|------|
| All | none |
| Unread | circle |
| Links | link |
| Images | photo |
| Videos | play |
| Books | book |

**Dimensions:**
```dart
chipHeight: 36px
chipPadding: 12px horizontal
chipSpacing: 8px
borderRadius: 18px (full pill)
iconSize: 16px
textSize: 14px
scrollPadding: 16px (left/right edges)
```

---

### Content Cards (Item Cards)
*Reference: User-provided image*

**Style:**
- Full-width cards
- Large thumbnail image (16:9 or square)
- Rounded corners
- Action button overlay (top-right)

**Layout:**
```
+---------------------------+
|  [Image]           [Save] |
|                           |
+---------------------------+
| Title                [DL] |
| Source/URL                |
| Meta • Meta • Meta        |
+---------------------------+
```

**Elements:**
| Element | Style |
|---------|-------|
| Thumbnail | Rounded 12px, fills width |
| Save/Bookmark | Icon button, top-right overlay |
| Title | 17px Semibold, 2 lines max |
| Source | 14px Regular, theme.textSecondary |
| Metadata | 13px Regular, theme.textTertiary, dot-separated |

**rem Metadata:**
- Priority indicator (subtle)
- Estimated read time
- Date saved

**Dimensions:**
```dart
cardMargin: 16px horizontal
cardSpacing: 16px vertical
imageHeight: 200px (or aspect ratio)
imageRadius: 12px
contentPadding: 12px
actionButtonSize: 32px
actionButtonMargin: 8px from edges
```

---

### List Items (Alternative to Cards)
For compact view:

**Layout:**
```
[Thumb] | Title                    | [>]
        | Source • Read time       |
```

**Dimensions:**
```dart
height: 72px
thumbnailSize: 56px
thumbnailRadius: 8px
```

---

---

## Icons
*User will provide icon set*
- Style: SF Symbols / Outlined
- Weight: Regular (1.5px stroke)
- Size: 24px default

---

## Screens

All listed screens exist in `presentation/screens/`; the design polish below is ongoing.

| Screen | Status | Notes |
|--------|--------|-------|
| Home | Implemented | Item list, search, filters, swipe actions |
| Add Item | Implemented | Bottom sheet (`add_item_sheet.dart`) |
| Item Detail | Implemented | Webview + AI chat entry |
| Chat | Implemented | Streaming AI chat + sessions |
| Profile / Settings | Implemented | Preferences, notification history, export |
| Stats | Implemented | Ranges, streaks, weekly chart |
| Auth | Implemented | Clerk sign-in |
| Extension pairing | Implemented | 8-character code flow |

---

## User-Provided Designs

*Components will be added here as user provides them*

---

*Last updated: 2026-02-03*
