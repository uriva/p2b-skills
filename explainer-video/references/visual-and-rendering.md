# Visual Grammar, Remotion Rendering & Web Playback

## 0. Technical / Developer Product Visual Grammar (Text + Code + Metrics)

For developer tools, languages, APIs, and architecture case studies, structured typography and real artifacts communicate faster than abstract illustrations — and stay 100% legible even when watched muted on a landing page or social feed:

- **Consistent shell (`SceneShell`):** Subtle technical grid (`64px` low-opacity lines), top-left chapter index (`01 — THE QUESTION`), top-right brand domain watermark, and a 3px bottom timeline progress bar.
- **Typographic hierarchy:** Display headlines at `56–70px` monospace, subtitles and bottom takeaways at `24–30px` sans, code and terminal rows at `18–21px` monospace (always legible even in a 700px-wide web embed).
- **High-signal developer patterns:**
  - **Animated strikethrough chips** for removed complexity (`for`, `while`, `try/catch`, `async/await`).
  - **Side-by-side metric comparison cards** with animated horizontal bars + bold delta badge (`-25%`, `-35%`) + bottom stat strip.
  - **Before/after code windows** (`WindowCard` with red/emerald status dot, filename, LOC badge, real code — use `<div>` per line rather than `inline-block` spans inside `<pre>` to prevent horizontal overflow on highlighted diff lines).
  - **Verification & test-runner consoles** where each row transitions cleanly from `SCAN` → `PROVEN` or `ok testAdd (cached)` with truncated SHA-256 hashes.
- **Landing-page embed pattern:** Wrap the `<video poster="/explainer-poster.png">` in the same window chrome as the site's code blocks, show a clean Play button overlay before first playback, include a direct MP4 download link, and render a **clickable chapter-jump strip** underneath using each scene's exact start timestamp (`startFrame / fps`).

---

## 1. Editorial Illustration Prompting & Latest-Model Selection

Always query the provider's live model catalog before generating images so you pick the newest active image generation model (e.g., `models/gemini-nano-banana-3` on Google AI Studio or `google/nano-banana-3` on fal.ai — check `GET https://generativelanguage.googleapis.com/v1beta/models?key=$NANO_BANANA_API_KEY&pageSize=200` or `GET https://api.fal.ai/v1/models?q=nano-banana` and pick the highest non-lite generation):

Lock one base style block per video so every generated illustration blends into the exact same visual world:
- **Canvas match:** Explicitly name the exact background hex (e.g., `#070B14` dark obsidian, `#0B1512` deep forest, `#14100C` warm espresso) and ask for **plenty of clean negative space** around a single centered subject.
- **Editorial / comic-ink craft:** Bold ink outlines, subtle halftone dot shading, 1–2 focal accent hues, simple instantly readable silhouette.
- **Hard negative rules:** *Strictly no text, no letters, no numbers, no logos, no UI cards, no speech-bubble text, no photorealistic human faces.*
- **Vary palettes on personal blogs:** Keep brand blogs anchored to brand colors; on personal blogs, pick a fresh harmonious palette per essay (obsidian + amber/terracotta, forest + mint/gold, indigo + coral, slate + cyan) so the archive feels curated rather than templated.

## 2. Seamless Canvas Integration & Single-Focus `BeatStage`

- **Radial edge feathering:** Never drop a dark illustration into a sharp bordered rectangle. Apply:
  ```css
  border-radius: 28px;
  mask-image: radial-gradient(ellipse 74% 72% at 50% 50%, black 48%, transparent 96%);
  -webkit-mask-image: radial-gradient(ellipse 74% 72% at 50% 50%, black 48%, transparent 96%);
  ```
  combined with a subtle slow Ken Burns drift (`scale: 1.0 → 1.045`).
- **One visual beat at a time (`BeatStage`):** Wrap each 3–6s beat inside a stage component that crossfades cleanly (`6–8 frames`) from the previous visual to the next on `cueFrame(scene, /keyword/i, fallbackFraction)`. When Beat B enters, Beat A exits — never accumulate a cluttered screen of 4 simultaneous boxes.
- **Open-canvas SVG sketches:** For mechanisms (network proxies, bypass arcs, pipeline filters, counters, morphs), draw clean thick-stroke SVG paths (`strokeWidth: 4–6`) floating directly on the open canvas with at most 2–4 word labels.
- **Orphan-proof captions:** Group caption words into `≤64`-char / `≤11`-word chunks in a dedicated bottom safe zone (`bottom: 36px`), and if the final chunk has `≤2` words, rebalance it evenly with the previous chunk.

## 3. Dedicated Full-Screen Brand End Card (`BrandEndCard`)

Append a standalone `~75–80 frame` (`2.5s @ 30fps`) sequence after the final spoken chapter via a `12-frame` fade transition:
- Expanding concentric glowing halo rings (calm-sharp ease-out).
- Brand logo/emblem entering with a damped spring (`damping: 24, stiffness: 190`).
- Huge display domain wordmark (`96–112px`, two-tone split on the TLD, e.g., `prompt2bot` + `.com` or `uriv` + `.me`) with a glowing gradient underline sweeping outward from center.
- Concise uppercase monospace tagline (`3–4` short beats separated by middots).
- For personal sites with celestial/minimal themes, echo subtle twinkling stars or texture cues from the site itself.

## 4. Remotion Rendering Gotchas & Fast QA Loop

1. **Always inspect stills before rendering full MP4s:** Render 4–6 stills (`remotion still ... --frame=N`) across illustrations, SVG beats, and the end card (~0.4s/still once bundled) and visually inspect every still.
2. **Clear webpack cache whenever `public/` assets change:** Remotion aggressively caches `public/` files across runs — run `rm -rf node_modules/.cache` before rendering after swapping audio or image assets.
3. **Linux Chromium discovery & Headless Shell quirk:** If Playwright Chromium is already installed (e.g., `~/.cache/ms-playwright/chromium-*/chrome-linux64/chrome`), pass `--browser-executable=<path> --chrome-mode=chrome-for-testing` directly to `remotion still` / `remotion render` — it's faster and avoids headless-shell download/unpack bugs. Otherwise, if Remotion downloads `chromium-headless-shell-linux-x64-*.zip` into `node_modules/.remotion/chrome-headless-shell/` and exits early without unpacking, unzip it manually into `linux64/`, `chmod +x chrome-headless-shell`, and pass `--browser-executable=...`.
4. **Concurrency & web-ready MP4 encoding:** Use `--concurrency=4` (avoids EPIPE crashes), `--crf=22` for 1080p masters (or `scale=1280:720 -crf 27 -b:a 64k -ac 1` for compact ~2–3 MB web MP4s), and always remux with `ffmpeg -c copy -movflags +faststart` so browsers start playback immediately.

## 5. Lightweight Client-Side Web Player (for Large Blogs)

When attaching explainers to dozens of blog posts on a static Preact/React site, rendering and hosting 10–20 MB MP4s per post wastes gigabytes of bandwidth and hours of CPU rendering. Because every scene is pure JSX + SVG + CSS driven by a single `frame` number:

- **Per-post payload (~750 KB total instead of ~15 MB):**
  - One merged `40–48 kbps` Opus/MP3 audio track (`~500 KB` for 80s).
  - 4–6 WebP illustrations (`scale=1280:-2`, quality 80 → `~40 KB` each = `~200 KB`).
  - `timing.json` (`~5 KB`) + lazy-loaded scene JSX module (`~8 KB`).
- **Player runtime (~120 lines, zero video codec overhead):**
  - Render a responsive `16:9` container scaling a fixed `1920x1080` virtual stage via `ResizeObserver` + `transform: scale(containerWidth / 1920)`.
  - Drive `frame = Math.floor(audio.currentTime * fps)` inside `requestAnimationFrame` while playing, with play/pause, scrub bar, chapter markers, mute, and fullscreen controls.
  - Keep an optional CLI `remotion render` command in the repo whenever you want a standalone MP4 to post natively to X, LinkedIn, or YouTube.
