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
   - Frame the viewport with a minimalist transparent top nav bar (clean left-to-right navigation without a redundant centered logo in the top middle when the hero already announces the brand) and a bottom-right **user-controlled** interactive mode/scene switcher (`• Mode A / Mode B / Mode C`) that shifts the hero color field, copy, and canvas accent **only on click** — never auto-cycle hero copy or colors on a timer, and never place rotated sideways (`vertical-rl`) text that forces readers to tilt their head.
   - Render a **bespoke 4×4 Bayer-dithered pixel-dissolving `<canvas>` motif** tailored to the product (e.g., silhouette, 35mm camera, bot bust, signal relay) with gentle pointer parallax and `prefers-reduced-motion` support. Zero external raster dependencies.
   - Use **flat, matte, non-metallic buttons** (solid dark pill primary CTA + clean flat translucent secondary pill — zero chrome/glossy underglow bars, zero metallic inset borders, zero right arrows `→` / `&rarr;` or textual arrows on buttons). Always set `white-space: nowrap` and consistent `48px` height so CTA labels never wrap onto two lines.
5. **Go Straight From Hero Into Real Product Proof.**
   - Do NOT insert a generic filler manifesto screen with a floating dotted orb and hand-drawn circled word between the hero and the product. Transition directly from the full-bleed color-field hero into live product value (live preview, interactive showcase, tonight's events, or real feature pillars).
6. **Full-Bleed Expanding Vertical Pillar Columns.**
   - Present the product's core capabilities as tall, full-bleed dark-tinted columns separated by `1px` hairline vertical rules (`rgba(255,255,255,0.10)`), layered with halftone dot matrix texture, film grain, oversized `01`–`04` indices, icons, concise copy, and smooth desktop flex-expand on hover (`flex: 1` → `flex: 1.35`).
7. **Monumental Torn-Edge Editorial Footer.**
   - Open the footer with a crisp jagged/torn-edge SVG ridge, a bold left-aligned tagline + flat primary CTA (no right arrow), structured 3-column navigation preserving all product/legal routes, accessible copyright contrast, and a giant condensed halftone-horizon brand watermark rising across the bottom.
8. **Clean Copy, Zero AI Tells, Zero Em/En Dashes.** Write tight, direct, concrete product copy. Never use em dashes (`—`) or en dashes (`–`), fake testimonials, or generic SaaS buzzwords.
9. **Zero FOUC (Flash of Unstyled Content) & Clean SSR.**
   - Always import the landing stylesheet from the **main entry stylesheet or entry module** (e.g. `@import "./styles/landing.css";` in `index.css` / `app.css` or `import "./landing.css";` in `entry.tsx`), NEVER solely inside a `lazy()` route component — otherwise prerendered HTML paints completely unstyled until JS downloads the lazy CSS chunk.
   - Inline minimal critical hero background/color styles in `index.html` and `<link rel="preload" as="font" ...>` any self-hosted hero display `.woff2` fonts.
   - If `index.html` contains a static SSR boot splash (`.ssr-shell`), style it to match the actual hero color field and typography so first paint never flashes bare unstyled text.
   - Guard all `window` / `document` / `matchMedia` / `requestAnimationFrame` usage for SSR prerendering.
10. **Mandatory Desktop + Mobile Visual QA Before Finishing.** Never ship blind. Build the production bundle, serve it locally, capture headless Chromium screenshots at desktop (`1440×900` across hero, manifesto, pillars, and footer) and mobile (`390×844`), inspect every image visually, and fix any button wrapping, canvas/text collision, oval clipping, or contrast issues before declaring done.

---

## Workflow

1. **Discover & Lock Invariants:** Read repo `AGENTS.md`, tests, routes, and existing palette/brand tokens. Identify the product's authentic color field, interactive hero/body widgets to preserve, and custom motif for the dithered `<canvas>`.
2. **Typography & Design System CSS:** Add `Archivo` + `Hanken Grotesk` to `index.html` and author the scoped landing CSS module using the product's brand tokens.
3. **Hero Canvas & Page Composition:** Implement the hero visual (iconic brand art or Bayer-dithered `<canvas>` motif) and rebuild the landing page (Hero → Live Product Proof → Full-Bleed Pillars → Harmonized Secondary Sections → Monumental Footer).
4. **Automated Checks:** Run formatter, linter, typechecker, test suite, and full client + SSR build. Confirm zero em/en dashes and zero design-system test regressions.
5. **Visual QA Loop:** Serve the built bundle locally, capture desktop (`1440×900`) and mobile (`390×844`) screenshots, visually inspect them, fix any overlap or wrapping defects, and re-verify.

---

## References

- `references/hero-and-canvas.md` — Color-field hero CSS architecture, glowing dark pill CTA, film grain, rotated rail, and the 4×4 Bayer-dithered pixel-dissolving `<canvas>` implementation pattern.
- `references/sections-and-qa.md` — 3-beat manifesto (orb, hand-drawn SVG oval, split beat), luminous curved horizon arc, full-bleed expanding pillar columns, torn-edge halftone footer, and the headless Chromium screenshot QA checklist.
