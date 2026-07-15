---
name: Freshness Narrative
colors:
  surface: '#f8f9fa'
  surface-dim: '#d9dadb'
  surface-bright: '#f8f9fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f5'
  surface-container: '#edeeef'
  surface-container-high: '#e7e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#404943'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#f0f1f2'
  outline: '#707973'
  outline-variant: '#bfc9c1'
  surface-tint: '#2c694e'
  primary: '#0f5238'
  on-primary: '#ffffff'
  primary-container: '#2d6a4f'
  on-primary-container: '#a8e7c5'
  inverse-primary: '#95d4b3'
  secondary: '#895100'
  on-secondary: '#ffffff'
  secondary-container: '#fd9d1a'
  on-secondary-container: '#663b00'
  tertiary: '#94001d'
  on-tertiary: '#ffffff'
  tertiary-container: '#bc162d'
  on-tertiary-container: '#ffcecc'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#b1f0ce'
  primary-fixed-dim: '#95d4b3'
  on-primary-fixed: '#002114'
  on-primary-fixed-variant: '#0e5138'
  secondary-fixed: '#ffdcbc'
  secondary-fixed-dim: '#ffb86b'
  on-secondary-fixed: '#2c1700'
  on-secondary-fixed-variant: '#683d00'
  tertiary-fixed: '#ffdad8'
  tertiary-fixed-dim: '#ffb3b1'
  on-tertiary-fixed: '#410007'
  on-tertiary-fixed-variant: '#92001c'
  background: '#f8f9fa'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
typography:
  display:
    fontFamily: Inter
    fontSize: 34px
    fontWeight: '700'
    lineHeight: 41px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 25px
  body-md:
    fontFamily: Inter
    fontSize: 17px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  status-badge:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '600'
    lineHeight: 18px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  margin-horizontal: 16px
  gutter: 12px
---

## Brand & Style

The design system is centered on the concept of "Mindful Consumption." It aims to evoke a sense of calm organization and environmental responsibility. The UI should feel like a digital extension of a well-ordered pantry—clean, accessible, and life-affirming.

The chosen style is **Corporate / Modern** with a lean toward **Minimalism**. It utilizes the native iOS aesthetic to ensure instant familiarity and reliability. The interface prioritizes clarity of information through generous whitespace, high-quality typography, and a "content-first" hierarchy that makes managing food inventory feel effortless rather than chore-like.

## Colors

The color palette is rooted in nature and clarity. The **Primary Fresh Green** is deep and stable, avoiding neon tones to maintain a professional, eco-friendly feel.

- **Primary (Fresh Green):** Used for healthy states, primary actions, and branding elements.
- **Secondary (Warm Orange):** Specifically reserved for "Approaching Expiry" warnings to create urgency without panic.
- **Tertiary (Soft Red):** Dedicated to "Expired" status and destructive actions.
- **Neutral Surface:** A light gray background (`#F8F9FA`) distinguishes the cards from the base layer.
- **Typography:** Deep charcoal (`#212529`) for body text and a softer slate (`#6C757D`) for secondary metadata.

## Typography

This design system utilizes **Inter** (as a highly legible alternative to San Francisco) to provide a systematic and utilitarian feel.

- **Hierarchy:** Use `display` for screen titles and `headline-lg` for card titles (item names).
- **Date Clarity:** Expiry dates should use `body-md` with tabular figures to ensure numbers align perfectly when scanning lists.
- **Status Labels:** Use `label-caps` for category headers and `status-badge` for item state indicators (Fresh, Warning, Expired).

## Layout & Spacing

The layout follows a **Fluid Grid** model optimized for mobile viewpoints.

- **The 4px Rule:** All spacing and sizing must be multiples of 4px to maintain visual rhythm.
- **Margins:** A standard 16px horizontal margin is applied to all main views.
- **Card Spacing:** Elements within cards use 12px padding (`sm`), while the vertical gap between cards is 12px (`sm`) to keep the list feeling compact yet breathable.
- **Safe Areas:** Adhere strictly to iOS safe area insets for home indicators and notches.

## Elevation & Depth

To maintain a modern, clean aesthetic, this design system avoids heavy shadows. Depth is communicated through **Tonal Layers** and **Low-contrast Outlines**.

- **Level 0 (Background):** Solid `#F8F9FA`.
- **Level 1 (Cards):** Pure white `#FFFFFF` with a 1px subtle border (`#E9ECEF`). No shadow is used for static cards.
- **Level 2 (Active/Modals):** For elements that are being touched or for floating action buttons, use a very soft ambient shadow: `0px 4px 12px rgba(0, 0, 0, 0.05)`.
- **Backdrop:** Use a 20px blur for any modal overlays to keep the context of the food list visible behind the interaction.

## Shapes

The shape language is friendly and approachable.
- **Standard Cards:** Use `rounded-lg` (12px-16px) to echo the curvature of modern iPhone hardware.
- **Input Fields:** Match the card roundedness for consistency.
- **Status Badges:** Use a full pill-shape (circular ends) to distinguish them from structural elements.
- **Progress Bars:** For freshness indicators, use `rounded-lg` for both the track and the fill.

## Components

### Buttons
- **Primary:** Solid Fresh Green with white text. 16px corner radius.
- **Secondary:** Transparent background with Fresh Green 1.5px border.
- **Ghost:** Minimal padding, slate text, used for less frequent actions like "See All."

### Status Badges
- **Fresh:** Light green background with Dark Green text.
- **Warning:** Light orange background with Dark Orange text.
- **Expired:** Light red background with Dark Red text.

### Food Cards
Cards are the primary data container. They must include:
- A high-quality category icon (SF Symbols or custom 24px line art).
- Item name (Headline-lg).
- Progress bar representing "Days remaining" vs "Total shelf life."
- Distinct expiry date label.

### Lists
Lists are grouped by category (Fruits, Veggies, etc.). Use sticky headers with a slight background blur (systemMaterial) when scrolling.

### Input Fields
Standard iOS-style inputs with floating labels. Include a "Quick-Add" scanner button within the input field for barcodes.
