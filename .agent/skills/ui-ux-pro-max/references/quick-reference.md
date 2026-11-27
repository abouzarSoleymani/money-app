# UI/UX Pro Max: Quick Reference Guidelines

## Priority 1: Accessibility (CRITICAL)
- **Contrast Ratio:** Minimum 4.5:1 for normal body text; 3:1 for large text (>= 18pt or >= 14pt bold).
- **Interactive Targets:** Every clickable/tappable element must have an accessible label (`Semantics` in Flutter, `aria-label` or visible text in HTML/React).
- **Keyboard Navigation:** Every interactive element must be reachable and actionable via keyboard Tab/Enter/Space. Never suppress focus indicators without providing an accessible custom focus ring.

## Priority 2: Touch & Interaction (CRITICAL)
- **Minimum Target Size:** 44x44 points/pixels minimum for all touch targets. Add padding or use `IconButton(constraints: ...)` to expand hit areas.
- **Spacing:** Minimum 8px spacing between adjacent touch targets to eliminate accidental taps.
- **Immediate Visual Feedback:** Buttons and interactive elements must transition state on press/hover within 100ms. Provide loading spinners or disabled states during async operations.

## Priority 3: Performance (HIGH)
- **Image Optimization:** Serve WebP/AVIF images sized to viewport display dimensions.
- **Reserved Layout Space:** Always declare explicit width and height or aspect-ratio on images and dynamic containers to prevent Cumulative Layout Shift (CLS < 0.1).
- **Const Widgets & Memoization:** In Flutter, mark widgets `const` wherever possible. In React, stabilize callbacks and avoid redundant re-renders.

## Priority 4: Style Selection & Consistency (HIGH)
- **Consistency:** Maintain a coherent design language across the application (flat, semi-flat, glassmorphism, or material). Do not mix discordant styles.
- **Vector Icons:** Use scalable SVG / vector icon libraries (Lucide, Material Icons, FontAwesome). Never use emoji as interactive UI buttons.

## Priority 5: Layout & Responsive Breakpoints (HIGH)
- **Breakpoints:**
  - Compact / Mobile: < 600px
  - Medium / Tablet: 600px - 1024px
  - Expanded / Desktop: > 1024px
- **No Horizontal Scrolling:** Text and content containers must fluidly reflow. Never allow unwanted horizontal scrollbars on mobile.

## Priority 6: Typography & Color Hierarchy (MEDIUM)
- **Base Size:** Default body font size should be 16px (1rem). Never set primary readable text below 12px.
- **Line Height:** Body line-height should be between 1.4 and 1.6 for readability.
- **Semantic Tokens:** Use semantic color tokens (`primary`, `onPrimary`, `surface`, `error`, `textSecondary`) rather than raw hex codes.

## Priority 7: Animation & Motion (MEDIUM)
- **Purposeful Motion:** Animations must clarify spatial continuity or user feedback (e.g., drawer slides from edge, modal zooms from center).
- **Duration:** Micro-interactions (hover, press): 150-200ms. Screen transitions: 250-350ms. Never exceed 400ms for routine navigation.
- **Reduced Motion:** Respect user preferences (`prefers-reduced-motion` in CSS, `MediaQuery.of(context).disableAnimations` in Flutter).

## Priority 8: Forms & Validation Feedback (MEDIUM)
- **Visible Labels:** Never rely solely on placeholder text as a field label. Placeholders disappear upon typing, confusing users.
- **Inline Validation:** Validate fields upon blur or submit. Display error messages directly below the corresponding input field with clear remediation steps.

## Priority 9: Navigation Patterns (HIGH)
- **Predictable History:** The system Back button/gesture must consistently return to the preceding logical view.
- **Bottom Navigation:** Limit bottom navigation bars to 3-5 top-level destinations.

## Priority 10: Charts & Accessible Data (LOW)
- **Accessible Data Visualization:** Never convey quantitative information through color alone. Combine color with shapes, labels, or patterns. Always provide data tables or textual summaries for screen readers.
