# Visual Storytelling, Kinetic Whiteboard Architecture & Rendering

## 0. Anti-Cookie-Cutter Rule (CRITICAL)

NEVER build an explainer by feeding strings into a shared library of generic diagram templates (`sketch-trio`, `sketch-block`, `sketch-beam`, `sketch-arc`, `sketch-flip`, or swapping text inside identical boxes across posts) and never default every post to the same dark feathered AI-image template.

Every visual beat (typically evolving every 5–8 seconds, never chopping a sentence to force a 4s swap) MUST have its own **story-specific visual prop, physical metaphor, or real UI interaction** that dramatizes the developing thought being spoken:
- False choice / tradeoff → literal tilting seesaw balancing two hand-drawn cards.
- Spam flood vs locked inbox → swarming envelopes slamming into a bolted inbox door.
- Ad monopoly rent → cash bills flying into a giant tollbooth gatekeeper.
- Escrow / refundable deposit → coin dropping into a transparent escrow vault that forks into two animated paths (`DECLINE → KEEP $0.25` vs `INTERESTED → INSTANT REFUND → UNLOCK`).
- Obsolete gatekeeper (e.g., CAPTCHA) → grid tiles auto-checking in 0.14s followed by a tilted red `OBSOLETE!` stamp slamming down.

If two consecutive beats share the same composition geometry, redesign one.

---

## 1. Register A (Default for Essays & Product Theses): Kinetic Whiteboard SVG (`aliceandbot.com` Pattern)

Proven on `aliceandbot.com`, this register stays bright, memorable, endlessly customizable, fast to render, and readable muted on any feed:

- **Canvas:** Warm sunlit paper gradient (`#fffefb → #faf6ec`), subtle `34px` dot-grid (`rgba(35,33,30,0.065)`), soft pastel corner radial glows (no expensive CSS blur filters!), rounded subtle outer border frame.
- **Ink & Cards:** Crisp `#23211e` thick-ink outlines (`4.5–6px`), hard offset shadows (`+9px, +9px`, `rgba(35,33,30,0.12)`), warm pastel fills (`#fef3d6` gold, `#e3f4fa` cyan, `#e0f7ec` mint, `#fde6e5` coral/red, `#f0ebfc` plum).
- **Typography:**
  - Expressive hand-lettered display headlines (`Caveat` 700, `64–78px`) over a rounded pastel highlighter bar (`headlineBanner`).
  - Friendly annotation labels (`Patrick Hand`, `24–36px`) and crisp bold sans (`Plus Jakarta Sans`) for bottom caption pills (`rgba(35,33,30,0.94)` dark pill with `#fdfcf7` 25px bold text).
  - Top chrome: minimal top-left chapter pill (`01 · THE PROBLEM`) + top-right site/brand pill (`uriv.me`), plus a thin `6px` bottom gradient progress bar.
- **Kinetic Motion Discipline:**
  - Every beat enters briskly (`0.32–0.36s` `easeOutBack` spring from varied directions: `right`, `left`, `bottom`, `top`) and whooshes out cleanly in its last `0.22–0.24s` (`easeIn`).
  - Inside each beat, tie physical micro-animations to exact spoken keyword times (`lt`, `wordTime(ch, "keyword")`): stamps slamming down, coins flying along Bézier arcs, counters ticking, scales tipping, cards sliding apart.
  - Keep `1` clear focal action per beat — never crowd 4 unrelated widgets onto one screen.

---

## 2. Register B: Real Product UI / Technical Proof (When Demoing a Live Dev Tool)

Use only when actually showcasing a live interface, real agent chat, or benchmark (never for conceptual essays):
- Mirror the product's exact palette, fonts, and window chrome.
- Show real interface flows, actual agent conversations, or real before/after comparisons with legible `18–21px` code/text (always use `<div>` per line rather than `inline-block` spans inside `<pre>`).
- Keep the same **core-idea rule**: never read out raw schemas or protocol headers unless the code itself IS the story.

---

## 3. Register C: Editorial Illustrated (Optional Accent for Personal Essays)

Only use AI-generated illustrations when bespoke art adds emotion that kinetic SVG cannot:
- Query live model catalogs before generating; never hardcode stale model IDs.
- Lock one shared style block matching the exact canvas hex, **strictly zero text/letters/numbers/logos inside the image**, and feather edges invisibly with:
  ```css
  border-radius: 28px;
  mask-image: radial-gradient(ellipse 74% 72% at 50% 50%, black 48%, transparent 96%);
  ```
- Vary palettes across personal blog essays so the archive never looks stamped from one template.

---

## 4. Captions & Dedicated End Card

- **Captions (follow speech — never chop narration to fit one pill):** Split flowing sentences across **2–3 sequential pills** (`≤58` chars each) at natural commas, clauses, or balanced character halves; rebalance 1–2 word orphan tails with the preceding chunk, place in a dedicated bottom safe zone (`bottom: 28–36px`) that never collides with stage artwork, and clamp `captions[i].end <= captions[i+1].start - 0.025`. Let the visual scene evolve smoothly in place across a developing multi-clause sentence rather than cutting mid-thought.
- **Dedicated End Card (`~2.5–2.9s`):** After the final spoken word finishes plus a clean breathing beat, spring in a full-screen closing lockup: brand emblem/wordmark, crisp one-line takeaway, URL pill, and subtle expanding glow/sparkle while the music bed swells gently and fades out.

---

## 5. Fast Rendering Architecture (Playwright Multi-Worker OR Remotion)

Both pipelines produce crisp 30fps H.264 MP4s — choose whichever fits the scene:

### Option A: Single-File HTML/SVG + Multi-Worker Playwright → FFmpeg (`aliceandbot.com` pattern)
- Zero bundler overhead, zero webpack `public/` cache bugs, instant preview stills (`--preview` renders 10–20 keyframes in ~4 seconds!), and 4 parallel Playwright workers piping PNG frames straight into `ffmpeg -f image2pipe` then concatenating + muxing `master-audio.wav`.
- Pass existing Playwright Chromium (`CHROME_PATH=/root/.cache/ms-playwright/chromium-*/chrome-linux64/chrome`) with `--no-sandbox --disable-gpu-sandbox --font-render-hinting=none`.

### Option B: Remotion (React/TSX)
- Great when reusing existing React components or `@remotion/google-fonts`.
- **Gotchas:**
  1. Clear webpack cache (`rm -rf node_modules/.cache`) whenever `public/` assets change.
  2. Reuse existing Playwright Chromium via `--browser-executable=<path> --chrome-mode=chrome-for-testing` to skip headless-shell download bugs.
  3. Use `--concurrency=4` (avoids EPIPE crashes), `--crf=20–22` (or `1280x720 -crf 24` for compact web/chat MP4s), and always remux with `ffmpeg -c copy -movflags +faststart`.

### Mandatory Visual QA Before & After Full Render
1. **Pre-encode 3×3 contact sheet:** Render a **3×3 contact sheet** (9 representative frames spanning every chapter, peak mid-beat actions such as arrows, stamps, pills, and balance scales, plus the end card) BEFORE starting the full-MP4 encode.
2. **Inspect and fix early:** Visually inspect the contact sheet (and zoom individual frames if needed) to catch overlapping arrows, stamps, pills, clipped text, awkward captions, or layout repetition. Fix every defect before full render.
3. **Post-encode MP4 verification:** After encoding the final MP4, extract and visually inspect a **final 3×3 contact sheet directly from the encoded MP4** before delivering.

---

## 6. Landing-Page Embed & Lightweight Client-Side Playback

- **Standalone MP4 embed:** Pair `<video poster="/explainer-poster.jpg">` with a clean Play overlay, direct MP4 link, and clickable chapter-jump pills synced to `chapter.start`.
- **Large static blog (many posts):** If hosting dozens of explainers, you can optionally ship a responsive `16:9` client-side stage (`ResizeObserver` scaling `1920x1080`) driven by `audio.currentTime` in `requestAnimationFrame` — **only if every post still gets its own bespoke scene module** rather than a shared generic `sketch-*` template!
