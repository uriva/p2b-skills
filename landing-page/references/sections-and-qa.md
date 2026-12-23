# Manifesto, Horizon, Pillars, Footer & Visual QA

## 1. 3-Beat Typographic Manifesto (`#manifesto`)

Set on deep dark surface (`#0a0a0c`) with generous vertical padding (`py-28 sm:py-36`, `space-y-24 sm:space-y-32`):

- **Beat 1 (Orb Split):** High-contrast statement (`text-3xl sm:text-5xl md:text-6xl`) with bright white opening phrase, inline glowing dotted orb (`.lp-orb`), and muted zinc closing phrase.
  ```css
  .lp-orb {
    position: relative;
    display: inline-flex;
    width: 1.05em;
    height: 1.05em;
    border-radius: 9999px;
    vertical-align: -0.14em;
    background: radial-gradient(circle at 32% 30%, var(--lp-accent-bright), var(--lp-field-deep) 60%, #0a0a0c 100%);
    box-shadow: 0 0 26px var(--lp-accent-glow);
    overflow: hidden;
  }
  .lp-orb::before {
    content: "";
    position: absolute;
    inset: 0;
    background-image: radial-gradient(rgba(255, 255, 255, 0.55) 1px, transparent 1px);
    background-size: 5px 5px;
    opacity: 0.55;
    animation: lp-orb-drift 18s linear infinite;
  }
  ```
- **Beat 2 (Hand-Drawn Animated SVG Oval):** Wrap the key payoff phrase in `relative inline-block px-7 sm:px-10 py-2.5` (ample padding so the stroke clears descenders like `g`, `y`, `p`) with an inline SVG oval (`viewBox="0 0 420 100"`, `preserveAspectRatio="none"`, `stroke-dasharray: 900` animated draw-in).
- **Beat 3 (Asymmetric Split):** 2-column grid (`text-left sm:text-right` on left, `border-l` brand accent hairline + `pl-6` on right) pairing crisp white and muted lines.

## 2. Luminous Curved Horizon Divider

A full-bleed `clamp(110px, 16vw, 220px)` band with a blurred elliptical brand-light radial gradient (`::before`) masked from below by a curved `#0a0a0c` horizon (`::after`). Bridges cleanly from the dark manifesto into the live product preview or feature showcase.

## 3. Full-Bleed Expanding Vertical Pillar Columns

- Display a 2-line editorial header (`"Four ways in."` / `"One scene."`) above a full-bleed bordered flex row (`flex-col lg:flex-row`).
- Each column (`min-h-[300px] lg:min-h-[460px]`) has:
  - `flex: 1` transitioning smoothly to `lg:hover:flex-[1.35]` (`0.55s cubic-bezier(0.22, 1, 0.36, 1)`).
  - Hairline borders (`border-white/10`), distinct radial brand tint (`data-tone="0..3"`), halftone dot overlay, and film grain.
  - Top row: `01`–`04` index + subtle circular icon badge.
  - Bottom row: Editorial heading + diagonal `ArrowUpRight` cue + 1–2 sentence description.

## 4. Monumental Torn-Edge Editorial Footer

- Top edge: Full-width jagged/torn-edge SVG path (`viewBox="0 0 1440 36"`, `preserveAspectRatio="none"`) matching the section background above it.
- Main row: Left brand mark + editorial tagline + glowing pill CTA; right 3-column structured navigation (`Explore / Product / Legal` or product-specific groups) preserving every existing route.
- Bottom band: Accessible copyright line (`text-xs text-gray-400`, never low-contrast `text-gray-500`) above a full-bleed halftone-dot horizon with a giant `clamp(5.5rem, 20vw, 15rem)` `Archivo 900` uppercase watermark (`opacity: 0.12`) rising from the bottom edge.

## 5. Mandatory Visual QA Checklist

After running formatter, linter, typecheck, tests, and production build:
1. Serve the built `dist/` bundle locally on an ephemeral port.
2. Capture headless Chromium screenshots at:
   - **Desktop (`1440×900`):** Hero (0%), Manifesto, Horizon/Live Section, Pillar Columns, and Footer (100%).
   - **Mobile (`390×844`, `deviceScaleFactor: 2`):** Hero and full-page scroll.
3. Inspect every screenshot visually and verify:
   - Zero console or runtime page errors.
   - Hero H1, subcopy, primary/secondary CTAs, and mode switcher all fit cleanly above the fold without awkward button text wrapping.
   - Dithered canvas motif does not collide with the centered header logo or obscure hero copy on mobile or desktop.
   - Hand-drawn SVG oval clears all ascenders and descenders.
   - Footer links, copyright contrast, and giant watermark render cleanly without horizontal overflow.
