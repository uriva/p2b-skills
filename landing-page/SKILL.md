---
name: p2b-landing-page
description: Design and build high-craft editorial product landing pages with full-bleed brand color-field heroes, bespoke Bayer-dithered pixel-dissolving HTML5 canvas motifs, Archivo + Hanken Grotesk typography, 3-beat typographic manifestos with dotted orbs and hand-drawn SVG ovals, luminous curved horizon dividers, full-bleed expanding vertical pillar columns, monumental torn-edge halftone footers, and mandatory desktop/mobile screenshot QA.
---

# p2b-landing-page

Build distinctive, editorial, high-craft product landing pages (inspired by the visual grammar of `the8x.com`) while preserving 100% of a product's own brand palette, live interactive widgets, routes, SEO metadata, and test invariants.

---

## Core Design Principles

1. **Adapt the Visual Grammar, Never Clone the Palette.** Each product keeps its own authentic brand color field (e.g. electric Brand Purple `#9333ea` for nightlife, cinema plum & projector-gold `#7c2352` / `#e8c872` for film, steel-blue & copper for developer protocols). Never stamp two products with the same color scheme.
2. **Audit Existing Constraints, Theme Support & Iconic Art First.** Before writing a line of CSS or TSX, read the repo's `AGENTS.md`, design-system tests, landing tests, build/SSR prerender config, and existing routes. Preserve every live widget, CTA analytics hook, SEO/OG tag, legal/footer route, and design-system token constraint.
   - **Respect dark/light mode:** If the site has a light/dark theme toggle (`.dark` class, `data-theme`, or `prefers-color-scheme`), every lower section (manifesto, horizon, pillars, secondary sections, and monumental footer) MUST adapt cleanly to both light mode (warm paper surface + dark ink, just like `the8x.com`'s lower sections) and dark mode — never hardcode dark-only surfaces over a light-mode toggle.
   - **Preserve iconic brand illustrations:** If the product already has a recognizable hero illustration or character mark, feature and integrate that real artwork prominently instead of replacing it with a generic procedural silhouette.
3. **Typography Does the Heavy Lifting.** Pair **Archivo (700–900)** uppercase condensed display type (`line-height: 0.88`, tight negative tracking `-0.025em`) for the hero headline and monumental footer watermark with **Hanken Grotesk (300–700)** (`letter-spacing: -0.03em`) for crisp editorial manifesto beats, section headers, and UI copy. Keep existing app/script fonts (such as `Heebo` for Hebrew or `JetBrains Mono` for code) loaded alongside them.
4. **Full-Bleed Color-Field Hero (`100svh`) + Bespoke Dithered Canvas.**
   - Open with a full-viewport saturated brand color field layered with radial depth and a subtle SVG `fractalNoise` film-grain overlay.
   - Frame the viewport with a minimalist transparent top nav bar (clean left-to-right navigation without a redundant centered logo in the top middle when the hero already announces the brand), a vertical rotated edge rail label (`writing-mode: vertical-rl; transform: rotate(180deg)`) on desktop, and a bottom-right interactive mode/scene switcher (`• Mode A / Mode B / Mode C`) that subtly shifts the hero color field, copy, and canvas accent.
   - Render a **bespoke 4×4 Bayer-dithered pixel-dissolving `<canvas>` motif** tailored to the product (e.g., silhouette, 35mm camera, bot bust, signal relay) with gentle pointer parallax and `prefers-reduced-motion` support. Zero external raster dependencies.
   - Use a **glowing dark pill primary CTA** (deep surface-black pill with a blurred brand-colored bottom rim bloom on hover) paired with a frosted glass secondary pill. Always set `white-space: nowrap` and consistent `48px` height so CTA labels never wrap onto two lines.
5. **Cinematic 3-Beat Typographic Manifesto on Deep Dark.**
   - Transition immediately from the saturated hero into a pure dark (`#0a0a0c`) manifesto with generous vertical breathing room:
     - **Beat 1:** High-contrast headline split by a small glowing dotted orb (`.orb`) with bright vs. muted word contrast.
     - **Beat 2:** Three-line thesis where the core phrase is circled by a hand-drawn animated SVG oval (`stroke-dasharray` draw-in) with generous padding so the stroke clears descenders.
     - **Beat 3:** Asymmetric two-column split statement separated by a hairline brand-tinted vertical rule.
   - Close the manifesto with a **luminous curved horizon arc** (radial brand glow rising behind a curved dark mask) that bridges cleanly into the live product preview or feature showcase.
6. **Full-Bleed Expanding Vertical Pillar Columns.**
   - Present the product's core capabilities as tall, full-bleed dark-tinted columns separated by `1px` hairline vertical rules (`rgba(255,255,255,0.10)`), layered with halftone dot matrix texture, film grain, oversized `01`–`04` indices, icons, concise copy, and smooth desktop flex-expand on hover (`flex: 1` → `flex: 1.35`).
7. **Monumental Torn-Edge Editorial Footer.**
   - Open the footer with a crisp jagged/torn-edge SVG ridge, a bold left-aligned tagline + primary CTA, structured 3-column navigation preserving all product/legal routes, accessible copyright contrast, and a giant condensed halftone-horizon brand watermark rising across the bottom.
8. **Clean Copy, Zero AI Tells, Zero Em/En Dashes.** Write tight, direct, concrete product copy. Never use em dashes (`—`) or en dashes (`–`), fake testimonials, or generic SaaS buzzwords.
9. **Keep CSS & SSR Clean.** Import the dedicated landing stylesheet from the main CSS entry (e.g., `@import "./styles/landing.css";`) rather than from a `.tsx` file when Deno tests import TSX modules directly. Guard all `window` / `document` / `matchMedia` / `requestAnimationFrame` usage for SSR prerendering.
10. **Mandatory Desktop + Mobile Visual QA Before Finishing.** Never ship blind. Build the production bundle, serve it locally, capture headless Chromium screenshots at desktop (`1440×900` across hero, manifesto, pillars, and footer) and mobile (`390×844`), inspect every image visually, and fix any button wrapping, canvas/text collision, oval clipping, or contrast issues before declaring done.

---

## Workflow

1. **Discover & Lock Invariants:** Read repo `AGENTS.md`, tests, routes, and existing palette/brand tokens. Identify the product's authentic color field, interactive hero/body widgets to preserve, and custom motif for the dithered `<canvas>`.
2. **Typography & Design System CSS:** Add `Archivo` + `Hanken Grotesk` to `index.html` and author the scoped landing CSS module using the product's brand tokens.
3. **Hero Canvas & Page Composition:** Implement the Bayer-dithered `<canvas>` motif and rebuild the landing page (Hero → Manifesto → Horizon → Live Product Section → Full-Bleed Pillars → Harmonized Secondary Sections → Monumental Footer).
4. **Automated Checks:** Run formatter, linter, typechecker, test suite, and full client + SSR build. Confirm zero em/en dashes and zero design-system test regressions.
5. **Visual QA Loop:** Serve the built bundle locally, capture desktop (`1440×900`) and mobile (`390×844`) screenshots, visually inspect them, fix any overlap or wrapping defects, and re-verify.

---

## References

- `references/hero-and-canvas.md` — Color-field hero CSS architecture, glowing dark pill CTA, film grain, rotated rail, and the 4×4 Bayer-dithered pixel-dissolving `<canvas>` implementation pattern.
- `references/sections-and-qa.md` — 3-beat manifesto (orb, hand-drawn SVG oval, split beat), luminous curved horizon arc, full-bleed expanding pillar columns, torn-edge halftone footer, and the headless Chromium screenshot QA checklist.
