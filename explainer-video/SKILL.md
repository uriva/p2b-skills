---
name: p2b-explainer-video
description: Turn any blog post, essay, product idea, or manifesto into a sharp 45-90s animated explainer video with bespoke per-beat visual storytelling (kinetic whiteboard, real product UI, or editorial art), core-idea narration free of technical spec jargon, deterministic trimmed audio pacing, music + synced SFX, and a dedicated brand end card.
---

# p2b-explainer-video

Turn any article, essay, or product idea into a sharp **45–90 second animated explainer** that lands the core thesis cleanly both with sound and muted.

---

## Core Creative Principles

Every visual and audio decision obeys eight non-negotiable rules:

1. **Explain the core idea with a 3-act arc — never recite a technical spec.** Always tell the story in three clear acts: **(1) Start from the problem**, **(2) Explain why existing solutions don't solve it well**, and **(3) Explain what we can do**. Cut implementation plumbing (SMTP/DNS records, HTTP status codes, JSON fields, cryptographic formats, protocol headers) unless the user explicitly requested a code-level API walkthrough. Test every line: *"Would a smart founder care about this if they never saw the schema?"*
2. **Concrete examples > abstract slogans (and > dry protocol plumbing).** Skipping low-level technicalities does NOT mean being vague. Ground both the problem and solution in specific, relatable real-world examples (e.g., a builder trying to reach users over email, a legitimate pitch getting buried in spam) rather than abstract buzzwords.
3. **Bespoke visual storytelling per beat — zero cookie-cutter templates.** NEVER recycle generic multi-purpose diagram widgets (e.g., swapping new strings into the same 3-box list, generic arrow-between-dots, or dashed bypass arc) and never stamp multiple videos with the same dark feathered AI-image layout. Every 4–7 second beat must dramatize *that exact spoken idea* with a custom prop, physical metaphor, or live UI interaction (a tilting seesaw, a coin dropping into an escrow fork, a CAPTCHA stamped obsolete, an ad-monopoly tollbooth).
4. **One unmistakable focal point per beat, readable muted.** No walls of 14px prose or cluttered dashboards. Each beat shows a single clear headline (`56–74px`), one expressive animated hero visual, and crisp short captions in a dedicated bottom safe zone.
5. **Match the visual register to the piece:**
   - **Kinetic Whiteboard / Story-Driven SVG (default for essays, manifestos, and product theses):** Bright sunlit dot-grid paper canvas (`#fdfcf7`), thick ink strokes (`#23211e`), hard offset shadows, marker highlight banners, expressive display + clean sans typography, custom animated SVG props with crisp `easeOutBack` entrances and clean transitions between beats.
   - **Real Product UI / Technical Proof (only when demoing a live dev tool or benchmark):** Real interface flows, real chat threads, or real side-by-side before/after results matching the product's exact palette and design tokens — never abstract filler art.
   - **Editorial Illustrated (optional accent for non-product essays):** Bespoke single-subject editorial illustrations (zero text inside generated images, feathered cleanly into a fresh palette per essay) — only when custom art serves the story better than kinetic SVG.
6. **Calm, conversational narration (~1.0x default — NOT peppy or rushed).** Write spoken copy like a thoughtful founder explaining an idea over coffee: specific, direct, zero corporate hype, zero em dashes, zero filler ("essentially", "here's the thing", "let that sink in"). Default to natural **1.0x** speed (avoid `1.15x–1.18x` speed-ups, hyped/peppy ad-voice delivery, or rapid-fire beat jumps that make the argument hard to follow). Give each point room to land. Default to **costless neural TTS (`edge-tts` via `uvx`, $0)** unless studio ElevenLabs voice/timestamps (`FAL_KEY`) are available or requested.
7. **Deterministic trimmed audio pacing (NO random hangs, NO 0s collisions).** Always trim leading and trailing dead air from every raw TTS clip using word timestamps (or `silencedetect`) BEFORE placing clips on the timeline. Schedule chapters from trimmed `speechEnd` with a uniform, explicit `TARGET_SPEECH_GAP` (`1.00–1.25s` at calm conversational pace for a clean ~1.0–1.5s acoustic pause between chapters, or `~0.42s` only if a tight-gap kinetic piece is explicitly requested) — never from raw untrimmed `ffprobe` file durations, and never let visual transition overlaps eat into spoken gaps. Verify every inter-chapter gap programmatically and via `ffmpeg silencedetect` before rendering.
8. **Restrained major-key audio + tactile beat SFX + dedicated end card.** Pair narration with a warm, unobtrusive major-key instrumental bed (ducked cleanly under speech, swelling gently on the ~2.5s closing brand card) plus light whoosh/pop/chime SFX synced to real beat switches.

---

## Credentials & Defaults

- **Costless Voiceover (default, $0, no key needed):** `uvx edge-tts` (monolingual voices like `en-US-AndrewNeural` or `en-US-BrianNeural` — avoid `*MultilingualNeural` which misfires into other languages on short technical clauses) or local **Kokoro-82M**.
- **Studio Voiceover + Music + SFX (when `FAL_KEY` is configured):** ElevenLabs TTS via `FAL_KEY` with exact character-level timestamps, plus studio music or synthesized major-key marimba/pluck bed + whoosh/pop SFX.
- **Rendering environment:** Node.js + Playwright Chromium (or Remotion with `--browser-executable` pointing to existing Chromium) + `ffmpeg`/`ffprobe`. A single-file HTML/SVG renderer driven by Playwright workers (`render.mjs`) or Remotion composition both work cleanly — pick whichever makes custom per-beat animation fastest and sharpest.

---

## End-to-End Production Workflow

### Stage 1 — Distill the Core Thesis & Beat-by-Beat Storyboard
1. **Verify against reality:** Check live code/docs/post so claims are accurate, then strip away implementation minutiae that obscure the main idea.
2. **Follow the 3-act narrative arc (~140–190 words total across 4–6 punchy chapters for 60–80s):**
   - **Act 1 — The Problem (0–15s):** Start straight on the real human/market pain. Zero throat-clearing.
   - **Act 2 — Why Existing Solutions Don't Solve It Well (15–35s):** Show each current workaround breaking down visually (arms races, monopoly rent, human friction).
   - **Act 3 — What We Can Do & Payoff (35–75s):** Introduce the core shift and break the mechanism into clear, unhurried custom-drawn visual beats (4–7s each) grounded in concrete examples that show the idea working in motion, then land the consequence cleanly.
   - **Dedicated End Card (+2.5s):** Clean brand wordmark + URL lockup.
3. **Design a bespoke visual beat for every 4–7 seconds** before generating audio. If two beats share the same layout, redesign one. Give each point room to land — avoid rapid-fire jumps that outpace the listener.

### Stage 2 — Audio First (Trimmed Speech Bounds, Uniform Gaps, Bed & SFX)
1. **Generate one voice clip per chapter** (`ch01.mp3`, `ch02.mp3`, ...) with word/character timestamps (flatten multi-chunk ElevenLabs blocks and reconcile against source narration so words never split).
2. **Trim dead air on every clip FIRST** (`[max(0, firstWordStart - 0.04s), min(rawDur, lastWordEnd + 0.08s)]`) and check internal silences via `silencedetect`.
3. **Place clips on a deterministic speech clock** (`speechStart[i] = speechEnd[i-1] + TARGET_SPEECH_GAP`, e.g. `1.00–1.20s` uniform speech-to-speech gap giving a clean `~1.0–1.5s` acoustic pause; never subtract transition overlap from speech gaps or from the closing hold). Assert all measured inter-chapter gaps before proceeding.
4. **Mix master audio** (`loudnorm=I=-16:TP=-1.5` on VO, subtle major-key bed ducked under speech and swelling on the end card, crisp synced beat SFX).

### Stage 3 — Build Bespoke Animated Scenes
- Drive every beat directly from exact spoken word timestamps (`wordTime(ch, "keyword")`).
- Vary entrance/exit motion, geometry, color accents, and props across beats so every 4 seconds feels freshly hand-crafted.
- Keep captions concise (`≤58` chars per pill, split cleanly on punctuation/halves, zero orphan 1–2 word tails) in a dedicated bottom safe zone.

### Stage 4 — Mandatory Visual QA Before Full Render
Never encode a full MP4 blind:
1. Render **6–8 inspection stills** covering every chapter, key mid-action animations (e.g., decision forks, stamps, balances), and the end card.
2. Visually inspect EVERY still for overlapping text, clipped cards, awkward captions, contrast, and visual variety. Fix every defect before final render.

### Stage 5 — Encode & Verify Delivery
- Render 1080p (or 720p for fast web/chat sharing) H.264 `yuv420p` + AAC with `-movflags +faststart`, plus a crisp JPG poster frame.
- Verify loudness with `ffmpeg -af volumedetect` (`-22` to `-16 dB` mean, peak `< -1.0 dB`) AND verify exact inter-segment gaps on the rendered voice stem.

---

## References

- `references/audio-and-music.md` — Speech-bound trimming, deterministic `CHAPTER_GAP` math & assertions, costless neural TTS (`edge-tts` / Kokoro), ElevenLabs timestamp flattening, synthesized & AI music beds, SFX, and loudness verification.
- `references/visual-and-rendering.md` — Kinetic whiteboard SVG architecture (`aliceandbot.com` pattern), anti-cookie-cutter beat design, Playwright/FFmpeg & Remotion rendering tips, end-card craft, and client-side web playback.
