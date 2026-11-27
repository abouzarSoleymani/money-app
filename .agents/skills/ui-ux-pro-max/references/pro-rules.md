# UI/UX Pro Max: Professional Polish Rules & Checklist

## Pre-Delivery Polish Checklist

### 1. Safe Area & Edge Insets
- Wrap root screens in `SafeArea` (Flutter) or apply `env(safe-area-inset-*)` (CSS) to prevent content being occluded by camera notches, dynamic islands, or navigation home bars.

### 2. High-Contrast Dark Mode
- In dark themes, avoid pure `#000000` backgrounds with pure `#FFFFFF` text to prevent eye fatigue. Use dark charcoal (`#121212` or `#1E1E2E`) with off-white (`#EDEDED`) text.

### 3. Empty & Error States
- Never leave screens blank during zero-data states. Display helpful illustrations, descriptive text explaining why it is empty, and a clear Call to Action (CTA) button.
