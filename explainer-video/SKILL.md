---
name: p2b-explainer-video
description: Turn any blog post, essay, product idea, or technical architecture into a crisp 60-90s animated explainer video. Enforces single-focus visual beats that switch on spoken words, cohesive editorial illustrations feathered seamlessly into the canvas, open-canvas animated SVG sketches (never nested dashboard boxes), word-synced upbeat narration, studio-grade generated background music, and a dedicated full-screen brand end card. Supports both H.264 MP4 delivery and lightweight client-side web playback.
---

# p2b-explainer-video

Turn any article, essay, or technical topic into a sharp **60–90 second animated explainer** that looks like an editorial illustrated film rather than a generic slide deck.

---

## Core Creative Principles

Every visual and audio decision obeys six non-negotiable rules:

1. **One thing on screen at a time.** Never stack nested SaaS cards, multi-column dashboards, or walls of 14px text. At any instant, the viewer's eye should land on **one unmistakable visual idea** (one illustration, one animated SVG transformation, or one bold 3–6 word thesis), then switch or morph cleanly every **3–6 seconds** right on the spoken beat.
2. **Illustrations + open-canvas sketches, not boxes over boxes.** Alternate between:
   - **Bespoke editorial / comic-ink illustrations** — one clear iconic subject centered on a matching solid background with generous negative space, **zero text inside the generated image**, feathered seamlessly into the canvas with a radial mask so no rectangular frame edge shows.
   - **Open-canvas animated SVG sketches** — crisp hand-inked vector transformations (a hollow dashed key morphing mid-flight through a shield into a solid key, an arc bypassing a node, names morphing into hashes, an upgrade counter ticking up) floating directly on the open canvas.
3. **Color matches the piece.** For branded product blogs, align with the brand's palette and visual DNA. For personal essays or standalone explainers, vary the color palette freely to fit the topic's mood (e.g., deep obsidian + amber gold, forest emerald + warm cream, slate + coral, midnight indigo + cyan) instead of stamping every video with the same blue template.
4. **Tight, conversational, lightly upbeat narration (~1.15–1.2x pace).** Write spoken copy like a sharp engineer explaining an idea to a peer: direct, opinionated, concise, no corporate hype, no em dashes, no filler ("essentially", "here's the thing", "let that sink in"). Pick a warm, slightly energetic voice (never solemn or monotone) with natural dynamic range and crisp pace (~150–185 words for a 65–85s video).
5. **Real studio-grade background music + subtle SFX.** Never synthesize background music with raw sine waves or monotonous minor-key drones. Generate an actual upbeat, warm, unobtrusive instrumental music track via a dedicated music-generation model (or use a curated royalty-free studio instrumental), ducked cleanly under narration (`~12–16%` volume, rising gently into the closing card), paired with crisp subtle UI ticks and confirmation chimes on key beat switches.
6. **Dedicated snazzy full-screen end card.** Never squeeze a tiny domain link below the last slide. After the final spoken sentence settles, transition cleanly into a dedicated ~2.5s full-screen closing card featuring the brand logo/mark, bold domain wordmark, animated accent sweep, and a short tagline.

---

## Credentials & Preflight

Before generating assets or promising a render, check existing environment variables for available keys and request any missing credentials through a secure secret link rather than asking the user to paste keys in chat:

- **Voiceover + word timestamps + studio music + SFX:** `FAL_KEY` (unified access to ElevenLabs TTS with character-level timestamps, studio music generation, and sound effects).
- **Editorial illustrations:** Built-in image generation tool if available, or `NANO_BANANA_API_KEY` / `GOOGLE_AI_API_KEY` (Gemini image generation) or `FAL_KEY` image endpoints.
- **Always use the latest generation models:** Never hardcode stale generation IDs. Before generating assets, dynamically query the provider's live model catalog (`GET https://generativelanguage.googleapis.com/v1beta/models?key=...` or `GET https://api.fal.ai/v1/models?...`) and pick the latest active generation for illustrations (e.g., Nano Banana 3 / newest Gemini image model), TTS, and music.
- **Rendering environment:** A persistent Linux VM with Node.js, Remotion, and `ffmpeg`/`ffprobe` (for MP4 rendering), or static build integration (for client-side web playback).

Always verify active endpoint names and credentials with a lightweight check before running a full batch.

---

## End-to-End Production Workflow

### Stage 1 — Fact-Check & Beat-by-Beat Script
1. **Verify against reality:** If explaining a live product or codebase, verify claims against current code/docs so the video never repeats outdated behavior from an older blog draft.
2. **Structure into 5–6 chapters (~150–190 words total):**
   - **Hook (0–10s):** Open directly with the sharpest claim or failure mode. Zero wind-up.
   - **Tension / Contrast (10–24s):** Show the real constraint or false choice visually.
   - **Core Mechanism / Argument (24–55s):** Break into 2–3 distinct visual switches — never stay on one static diagram for 25 seconds.
   - **Payoff (55–78s):** Land the closing thesis with maximum restraint (minimal text, stillness sells confidence).
   - **Dedicated End Card (+2.5s):** Clean fade to full-screen brand lockup.
3. **Plan every 3–6s visual beat before generating anything:** Map each spoken phrase to either a **bespoke text-free illustration** or an **open-canvas animated SVG beat**.

### Stage 2 — Audio First (Voiceover, Exact Word Timestamps, Studio Music & SFX)
1. **Generate voiceover per chapter** with character/word timestamps returned natively by the TTS API.
2. **Flatten multi-chunk timestamp blocks before splitting on whitespace:** TTS providers often split character arrays across chunk boundaries (which otherwise creates broken caption tokens like `chatbo t` or `V M`). Concatenate all blocks first and reconcile merged tokens against the source narration string.
3. **Measure exact durations with `ffprobe`** and cache per-chapter audio by narration hash so iterating on one scene never re-generates unchanged chapters.
4. **Generate studio background music** matched to the piece's mood (bright, curious, warm modern instrumental — never gloomy or intrusive) plus 3–4 light tactile SFX (`tick`, `confirm`, `soft-block`, `whoosh`).

### Stage 3 — Cohesive Single-Focus Illustrations
1. Lock a shared style block across all illustrations in a video: matching solid canvas background color, bold ink/comic or editorial illustration grammar, one clear centered silhouette, generous negative space, and **strictly no text, letters, numbers, or UI chrome inside the image**.
2. Generate 4–6 bespoke 16:9 illustrations in parallel (reusing an existing hero illustration if the post already has one in the same style).
3. **Inspect every generated image** before wiring it into the timeline — regenerate any frame that accidentally contains garbled text, clutter, or off-palette background color.

### Stage 4 — Compose Single-Focus Animated Beats
1. **Drive every animation from `frame` and spoken keyword cues (`cueFrame`):** Every visual switch, arrow draw, morph, and SFX fires on the exact frame the narrator speaks the trigger word.
2. **Enforce calm-sharp motion discipline:** One easing curve (`cubic-bezier(0.22, 1, 0.36, 1)`), clean crossfades (`8–12 frames`), subtle slow drift (`1.0 → 1.045` scale) on illustrations, zero bouncy toy overshoots on serious points, and ≥0.3s stillness holds after reveals.
3. **Feather illustrations seamlessly:** Apply a radial alpha mask (`ellipse 74% 72% at 50% 50%, black 48%, transparent 96%`) so every illustration melts invisibly into the background canvas with zero rectangular edge.
4. **Clean, balanced lower-third captions:** Place captions in a dedicated bottom safe zone that never overlaps the visual stage; rebalance 1–2 word orphan tail chunks with the preceding line so no awkward two-word bubble lingers.

### Stage 5 — Visual QA Before Full Render
Never jump straight to encoding a full MP4 blind:
1. Typecheck the project.
2. Render **4–6 inspection stills** spanning illustrations, open-canvas SVG sketches, beat transitions, and the closing brand end card.
3. Visually inspect every still for: split caption words, overlapping elements, visible rectangular image edges, brand accuracy, and contrast. Fix defects first.

### Stage 6 — Encode & Deliver (MP4 or Client-Side Web Player)
Choose the delivery format that fits where the video lives:
- **Social / WhatsApp / YouTube / Standalone MP4:** Render 1080p (or compact 720p) H.264 + AAC with `-movflags +faststart`, verify audio loudness (`-22` to `-16 dB` mean, peak `< -1.0 dB`, zero clipping), and deliver the MP4 plus a crisp JPG poster frame.
- **Large Blog Embedding (dozens of posts):** Avoid storing gigabytes of MP4s. Ship a lightweight client-side web player (Preact/React `requestAnimationFrame` synced to a single compressed 40–64 kbps Opus/MP3 audio mix + lazy-loaded WebP illustrations + JSX/SVG scenes) — **~750 KB per post** instead of 12–20 MB MP4s, zero multi-minute video encoding, and infinite Retina sharpness.

For implementation details, Remotion & Chromium gotchas, fal.ai TTS/music API patterns, and client-side player architecture, consult the references below.

---

## References

- `references/audio-and-music.md` — ElevenLabs TTS with character-timestamp chunk flattening, word reconciliation, caching, studio AI music generation via fal.ai, and loudness verification.
- `references/visual-and-rendering.md` — Illustration prompting & radial-mask feathering, single-focus `BeatStage` and `BrandEndCard` patterns, Remotion headless-shell rendering gotchas, and lightweight client-side web player design.
