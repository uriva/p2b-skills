# Hero Architecture & Bayer-Dithered Canvas

## 1. Typography Setup (`index.html`)

Load `Archivo` (700–900) for monumental uppercase display type and `Hanken Grotesk` (300–700) for editorial statements alongside any existing app fonts:

```html
<link
  href="https://fonts.googleapis.com/css2?family=Archivo:wght@700;800;900&family=Hanken+Grotesk:wght@300;400;500;600;700&display=swap"
  rel="stylesheet"
/>
```

```css
.lp-root {
  --lp-display: "Archivo", "Inter", "Arial Narrow", sans-serif;
  --lp-editorial: "Hanken Grotesk", "Inter", -apple-system, sans-serif;
  font-family: var(--lp-editorial);
}

.lp-display {
  font-family: var(--lp-display);
  letter-spacing: -0.025em;
  line-height: 0.88;
}

.lp-editorial {
  font-family: var(--lp-editorial);
  letter-spacing: -0.03em;
}
```

## 2. Full-Bleed Color-Field Hero (`100svh`)

Define a rich primary brand color field (`--lp-field`) with radial spotlight depth and subtle `data-scene` variations driven by the bottom-right mode switcher:

```css
.lp-hero {
  position: relative;
  min-height: 100svh;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  overflow: hidden;
  background-color: var(--lp-field);
  background-image:
    radial-gradient(90% 80% at 72% 48%, var(--lp-glow-soft) 0%, var(--lp-field-mid) 38%, var(--lp-field-deep) 100%),
    linear-gradient(135deg, var(--lp-field) 0%, var(--lp-field-bright) 45%, var(--lp-field-deep) 100%);
  transition: background-color 0.6s ease;
}

.lp-grain {
  position: absolute;
  inset: 0;
  pointer-events: none;
  opacity: 0.22;
  mix-blend-mode: overlay;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 220 220' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.88' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='1'/%3E%3C/svg%3E");
  background-size: 220px 220px;
}
```

> Never add rotated sideways (`writing-mode: vertical-rl`) edge text that forces readers to tilt their head, and never auto-cycle hero copy or colors on a `setInterval` timer (mode switches should be click-only).

## 3. Glowing Dark Pill CTA & Frosted Secondary Pill

Keep both pills at `height: 48px; min-height: 48px; white-space: nowrap;` and give their parent enough width (`max-w-xl`) so button labels never wrap on desktop:

```css
.lp-glow-pill {
  position: relative;
  background: #0a0a0c;
  color: #ffffff;
  border: 1px solid rgba(255, 255, 255, 0.16);
  box-shadow: 0 12px 32px -8px rgba(10, 10, 12, 0.65);
  overflow: hidden;
  transition: transform 0.25s cubic-bezier(0.22, 1, 0.36, 1), border-color 0.25s ease, box-shadow 0.25s ease;
}

.lp-glow-pill::after {
  content: "";
  position: absolute;
  left: 14%;
  right: 14%;
  bottom: -10px;
  height: 18px;
  background: radial-gradient(ellipse at center, var(--lp-accent-bright) 0%, var(--lp-accent) 55%, transparent 80%);
  filter: blur(8px);
  opacity: 0.85;
  pointer-events: none;
}

.lp-ghost-pill {
  background: rgba(10, 10, 12, 0.24);
  backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.32);
  color: #ffffff;
}
```

## 4. Bespoke 4×4 Bayer-Dithered Pixel-Dissolving `<canvas>`

Render a product-specific silhouette onto an offscreen canvas, then quantize it through a 4×4 Bayer matrix with a left-edge scatter/dissolve zone so the figure emerges out of floating stippled pixels on the right side of the hero:

- **Positioning:** Place the silhouette center at `cx = width * 0.65`, `cy = height * 0.58` on desktop (below the centered header mark, clear of the left copy block) and adjust scale/offset on mobile (`width < 640`) so text and search/CTA controls remain high-contrast and unobstructed.
- **Bayer matrix:**
  ```ts
  const BAYER_4X4 = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
  ];
  ```
- **Sampling step:** `step = width < 520 ? 5 : 6` px. Classify pixels into `dark` (deep ink), `light` (rim highlight / optics / lens beam), and `accent` (product brand highlight).
- **Dissolve zone:** For `normX = x / width < 0.48`, increase drop probability and negative-X scatter using a deterministic hash (`Math.sin(x * 12.9898 + y * 78.233)`) so pixels dissolve organically without flickering on resize.
- **Motion & SSR safety:** Respect `globalThis.matchMedia?.("(prefers-reduced-motion: reduce)").matches`. Only start `requestAnimationFrame` and `pointermove` parallax inside client lifecycle hooks (`useEffect` / post-mount callback), and always clean up listeners and animation frames on unmount.
