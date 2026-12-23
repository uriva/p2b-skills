# Pillars, Footer & Visual QA

## 1. Full-Bleed Expanding Vertical Pillar Columns

Go directly from the color-field hero into real product proof (live preview, tonight's events, or interactive feature columns) — never insert a generic filler manifesto screen with a floating dotted orb and circled word.

- Display a 2-line editorial header (`"Four ways in."` / `"One scene."`) above a full-bleed bordered flex row (`flex-col lg:flex-row`).
- Each column (`min-h-[300px] lg:min-h-[460px]`) has:
  - `flex: 1` transitioning smoothly to `lg:hover:flex-[1.35]` (`0.55s cubic-bezier(0.22, 1, 0.36, 1)`).
  - Hairline borders (`border-white/10` in dark mode, `rgba(15, 23, 42, 0.1)` in light mode), distinct radial brand tint (`data-tone="0..3"`), halftone dot overlay, and film grain.
  - Top row: `01`–`04` index + subtle circular icon badge.
  - Middle (optional): If a pillar includes a custom SVG diagram, size it generously (`h-[144px] sm:h-[164px]`) directly on the transparent pillar surface rather than trapping it in a tiny boxed white card.
  - Bottom row: Editorial heading + diagonal `ArrowUpRight` cue + 1–2 sentence description.

## 2. Monumental Torn-Edge Editorial Footer

- Top edge: Full-width jagged/torn-edge SVG path (`viewBox="0 0 1440 36"`, `preserveAspectRatio="none"`) matching the section background above it (and adapting cleanly to both light and dark modes).
- Main row: Left brand mark + editorial tagline + glowing pill CTA; right 3-column structured navigation preserving every existing route.
- Bottom band: Accessible copyright line (`text-xs text-gray-400` in dark mode, `#5c5852` / `text-slate-600` in light mode) above a full-bleed halftone-dot horizon with a giant `clamp(5.5rem, 20vw, 15rem)` `Archivo 900` uppercase watermark rising from the bottom edge.

## 3. Mandatory Visual QA Checklist

After running formatter, linter, typecheck, tests, and production build:
1. Serve the built `dist/` bundle locally on an ephemeral port.
2. Capture headless Chromium screenshots at:
   - **Desktop (`1440×900`):** Hero, Live Section / Pillar Columns, and Footer — in **both light mode and dark mode** whenever the site has a theme toggle.
   - **Mobile (`390×844`, `deviceScaleFactor: 2`):** Hero and full-page scroll.
3. Inspect every screenshot visually and verify:
   - Zero console or runtime page errors.
   - Hero H1, subcopy, primary/secondary CTAs, and click-only mode switcher all fit cleanly above the fold without button text wrapping or rotated sideways text.
   - Hero artwork/canvas does not collide with the top nav or obscure copy on desktop or mobile.
   - Pillar diagrams scale generously inside their columns with zero awkward clipping or cramped boxes.
   - Footer links, copyright contrast, and giant watermark render cleanly in both light and dark modes without horizontal overflow.
