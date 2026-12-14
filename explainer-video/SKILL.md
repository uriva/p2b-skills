---
name: p2b-explainer-video
description: Turn any blog post, essay, product idea, or technical architecture into a crisp 45-90s animated explainer video. Supports two visual registers — technical typography + real code/terminal/metric panels (readable even muted on landing pages) and cohesive editorial illustrations + open-canvas SVG sketches — paired with costless neural voiceover (edge-tts / Kokoro) or studio ElevenLabs TTS, music + subtle SFX, and a dedicated full-screen brand end card. Supports both H.264 MP4 delivery and lightweight client-side web playback.
---

# p2b-explainer-video

Turn any article, essay, or developer product into a sharp **45–90 second animated explainer** that reads cleanly both with sound and muted on a landing page or social feed.

---

## Core Creative Principles

Every visual and audio decision obeys six non-negotiable rules:

1. **One clear idea per scene, readable even muted.** Never dump walls of 14px prose or cluttered multi-widget dashboards. Each scene lands **one unmistakable point** with bold typographic hierarchy (a 56–70px headline, one focal visual, and at most one concise takeaway line) so a viewer scrolling muted still gets the full story.
2. **Match the visual register to the subject.** Choose between two proven visual languages (or combine them intentionally):
   - **Technical / Developer Product register (best for dev tools, languages, APIs, benchmarks):** Crisp Swiss-grid technical canvas matching the product's exact design tokens (monospace display headings, sharp 1px frames, high-contrast before/after code diffs, terminal runs, animated metric comparison bars, and startup policy-check tables). Real code and real numbers beat abstract metaphors.
   - **Editorial / Illustrated register (best for essays, concepts, non-code stories):** Bespoke single-focus editorial/comic-ink illustrations (zero text inside the generated image, feathered seamlessly into the canvas with a radial mask) alternating with open-canvas animated SVG sketches.
3. **Color matches the piece.** For branded product landing pages and blogs, mirror the brand's exact palette, fonts, and border geometry (e.g., sharp 0px technical cards vs soft editorial framing). For personal essays, vary the color palette freely to fit the topic's mood instead of stamping every video with the same template.
4. **Tight, conversational, lightly upbeat narration (~1.1–1.2x pace).** Write spoken copy like a sharp engineer explaining an idea to a peer: direct, opinionated, concise, no corporate hype, no em dashes, no filler ("essentially", "here's the thing", "let that sink in"). Default to **costless neural TTS (`edge-tts` via `uvx`, \$0, zero API key)** unless the user specifically asks for studio ElevenLabs voices or exact character-level word highlighting.
5. **Restrained background audio + crisp beat SFX.** Pair narration with a warm, unobtrusive instrumental bed ducked cleanly under speech (`~10–16%` volume, swelling gently on the closing card) plus light tactile UI clicks/chimes synced to key transitions and `PASS`/`PROVEN` beats. Use generated studio music (`FAL_KEY`) when budget allows, or a minimal major-key ambient bed / royalty-free stem for zero-cost builds (never monotonous minor-key drones).
6. **Dedicated full-screen end card + interactive chapter jumps.** After the final beat settles, fade into a clean ~2.5s full-screen closing lockup with the brand wordmark, one-line takeaway, and install/URL pills. When embedding on a landing page, pair the player with a clean poster frame, direct MP4 download, and clickable chapter-jump buttons synced to scene timestamps.

---

## Credentials & Costless Defaults

Before generating assets, check what's available and prefer **zero-cost defaults** unless paid studio quality is requested:

- **Costless Voiceover (default, \$0, no key needed):** `uvx edge-tts` (use monolingual English voices like `en-US-AndrewNeural` or `en-US-BrianNeural`, NOT `*MultilingualNeural` which can misfire into Spanish/Portuguese on short tech clauses like "No loops, no recursion") or local open-weights **Kokoro-82M** (`kokoro-onnx`).
- **Paid Studio Voiceover + Music + SFX (optional upgrade):** `FAL_KEY` (unified access to ElevenLabs Turbo TTS with character-level timestamps, studio music generation, and sound effects).
- **Editorial illustrations (when using the Illustrated register):** Built-in image generation tool if available, or `NANO_BANANA_API_KEY` / `GOOGLE_AI_API_KEY` / `FAL_KEY` image endpoints. Always query the provider's live model catalog rather than hardcoding stale model IDs.
- **Rendering environment:** Linux/macOS with Node.js, Remotion, an available Chromium binary (reuse an existing Playwright Chromium via `--browser-executable` when present), and `ffmpeg`/`ffprobe`.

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

### Stage 2 — Audio First (Costless or Studio Voiceover, Exact Durations, Music & SFX)
1. **Generate voiceover per scene/chapter:**
   - **Costless default:** `uvx edge-tts --voice en-US-AndrewNeural --rate="+10%" --text "..." --write-media scene.mp3 --write-subtitles scene.vtt` (zero cost; use monolingual `*Neural` voices, not `*MultilingualNeural`, and audition clips before full render).
   - **Paid studio upgrade:** ElevenLabs Turbo via `FAL_KEY` with character-level timestamps. Flatten multi-chunk timestamp blocks before splitting on whitespace and reconcile tokens against the source narration string so words never split (`chatbo t`).
2. **Measure exact durations with `ffprobe`** and compute each scene's frame budget (`leadIn + audioDuration + breathingHold + transitionOverlap`). Cache per-chapter audio by narration hash so editing one scene only regenerates that clip.
3. **Add restrained background music + subtle SFX** matched to the piece's mood (major-key warm modern instrumental, ducked under speech, plus light ticks/chimes on key reveals).

### Stage 3 — Visual Assets (Technical Panels or Editorial Illustrations)
- **Technical / Developer Product register:** Build crisp typographic panels directly in React/JSX using the product's exact fonts (`@remotion/google-fonts`), colors, real code diffs, animated metric bars, terminal runs, and policy-check rows. Keep code at `18–21px` monospace so every line is legible inside a 700px landing-page embed, and pair each screen with a short headline + single bottom takeaway line.
- **Editorial / Illustrated register:** Lock one shared style block (matching solid canvas background hex, bold ink/editorial grammar, one centered silhouette, **strictly no text inside the image**), generate 4–6 bespoke 16:9 illustrations in parallel, and inspect every image before wiring it in.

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

- `references/audio-and-music.md` — Costless neural TTS (`edge-tts` via `uvx`, local Kokoro-82M), ElevenLabs TTS with character-timestamp chunk flattening, music ducking, studio AI music via fal.ai, and loudness verification.
- `references/visual-and-rendering.md` — Technical code/metric panel grammar, editorial illustration prompting & radial-mask feathering, `BrandEndCard`, Remotion Chromium rendering tips, landing-page chapter-jump player, and lightweight client-side web playback.
