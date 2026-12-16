---
name: p2b-explainer-video
description: Turn any blog post, essay, product idea, or manifesto into a sharp 45-90s animated explainer video with bespoke per-beat visual storytelling (kinetic whiteboard, real product UI, or editorial art), core-idea narration free of technical spec jargon, deterministic trimmed audio pacing, calm music + restrained/optional SFX, and a dedicated brand end card.
---

# p2b-explainer-video

Turn any article, essay, or product idea into a sharp **45–90 second animated explainer** that lands the core thesis cleanly both with sound and muted.

---

## Core Creative Principles

Every visual and audio decision obeys eight non-negotiable rules:

1. **Explain the core idea with a clean conversational arc — defer technical plumbing and never recite specs.** Follow five crisp beats: **(1) concrete pain for both sides**, **(2) why existing solutions fail** (e.g., ad monopolies) + clear criteria for a better model, **(3) the core conceptual model uninterrupted by protocol/infrastructure plumbing**, **(4) a brief plain-English "How would this work technically?" + discovery beat near the end** (still zero spec dumps: no SMTP/DNS/HTTP/JSON schemas), and **(5) a concise end-to-end visual recap right before the brand end card**. Keep transitions logically bridged — never shoehorn unrelated historical attempts if they break the narrative flow. Test every line: *"Would a smart founder care about this if they never saw the schema?"*
2. **Concrete examples > abstract slogans (and > dry protocol plumbing).** Skipping low-level technicalities does NOT mean being vague. Ground both the problem and solution in specific, relatable real-world examples (e.g., a builder trying to reach users over email, a legitimate pitch getting buried in spam) rather than abstract buzzwords.
3. **Bespoke visual storytelling per beat — zero cookie-cutter templates.** NEVER recycle generic multi-purpose diagram widgets (e.g., swapping new strings into the same 3-box list, generic arrow-between-dots, or dashed bypass arc) and never stamp multiple videos with the same dark feathered AI-image layout. Every 4–7 second beat must dramatize *that exact spoken idea* with a custom prop, physical metaphor, or live UI interaction (a tilting seesaw, a coin dropping into an escrow fork, a CAPTCHA stamped obsolete, an ad-monopoly tollbooth).
4. **One unmistakable focal point per beat, readable muted.** No walls of 14px prose or cluttered dashboards. Each beat shows a single clear headline (`56–74px`), one expressive animated hero visual, and crisp short captions in a dedicated bottom safe zone.
5. **Match the visual register to the piece:**
   - **Kinetic Whiteboard / Story-Driven SVG (default for essays, manifestos, and product theses):** Bright sunlit dot-grid paper canvas (`#fdfcf7`), thick ink strokes (`#23211e`), hard offset shadows, marker highlight banners, expressive display + clean sans typography, custom animated SVG props with crisp `easeOutBack` entrances and clean transitions between beats.
   - **Real Product UI / Technical Proof (only when demoing a live dev tool or benchmark):** Real interface flows, real chat threads, or real side-by-side before/after results matching the product's exact palette and design tokens — never abstract filler art.
   - **Editorial Illustrated (optional accent for non-product essays):** Bespoke single-subject editorial illustrations (zero text inside generated images, feathered cleanly into a fresh palette per essay) — only when custom art serves the story better than kinetic SVG.
6. **Calm, conversational narration (~1.0x default — NOT peppy or rushed).** Write spoken copy like a thoughtful founder explaining an idea over coffee: specific, direct, zero corporate hype, zero em dashes, zero filler ("essentially", "here's the thing", "let that sink in"). Default to natural **1.0x** speed (avoid `1.15x–1.18x` speed-ups, hyped/peppy ad-voice delivery, or rapid-fire beat jumps that make the argument hard to follow). Give each point room to land. Strictly default to **$0 local/open-source TTS (local Kokoro-82M or `edge-tts`)** even when `FAL_KEY` is configured in the environment — paid APIs such as ElevenLabs via `fal.ai` must ONLY be used when the user explicitly requests them.
7. **Deterministic trimmed audio pacing & fresh TTS cache (NO stale clips, NO random hangs).** Invalidate/clear cached TTS clips whenever chapter copy changes so stale audio is never reused. Trim leading and trailing dead air from every raw TTS clip using word timestamps (or `silencedetect`) BEFORE placing clips on the timeline. Schedule chapters from trimmed `speechEnd` with a uniform, explicit `TARGET_SPEECH_GAP` (`~1.05s`, range `1.00–1.25s`, yielding clean `~1.1–1.3s` acoustic pauses on `silencedetect`, or `~0.42s` only if tight-gap kinetic pacing is explicitly requested) — never from raw untrimmed `ffprobe` durations, and never let visual transition overlaps eat into spoken gaps. Verify every inter-chapter gap programmatically and via `ffmpeg silencedetect`.
8. **Calm ambient audio, minimal/no hype SFX & dedicated end card.** For grounded founder/essay explainers, pair 1.00x narration with a calm ambient bed (`~88 BPM`, ducked cleanly under speech and swelling gently on the `~2.5s` closing brand card) and **omit bouncy/cartoony pop SFX** on beat switches (keep SFX minimal or none so it never feels like a hype ad; reserve crisp whoosh/pop accents for upbeat kinetic product teasers).

---

## Credentials & Defaults

- **Voiceover (strict default, $0, no paid API):** Local/open-source TTS — local **Kokoro-82M** or `uvx edge-tts` (monolingual voices like `en-US-AndrewNeural` or `en-US-BrianNeural` — avoid `*MultilingualNeural` which misfires into other languages on short technical clauses). Always use this $0 default even when `FAL_KEY` is configured in the environment.
- **Paid Cloud Voiceover (explicit user request only):** ElevenLabs TTS via `fal.ai` (`FAL_KEY`) with exact character-level timestamps must ONLY be used when explicitly requested by the user — never auto-select paid TTS just because `FAL_KEY` exists. For music, prefer local synthesized beds (`Node PCM` / `ffmpeg`) unless paid `fal.ai` music is explicitly requested.
- **Rendering environment:** Node.js + Playwright Chromium (or Remotion with `--browser-executable` pointing to existing Chromium) + `ffmpeg`/`ffprobe`. A single-file HTML/SVG renderer driven by Playwright workers (`render.mjs`) or Remotion composition both work cleanly — pick whichever makes custom per-beat animation fastest and sharpest.

---

## End-to-End Production Workflow

### Stage 1 — Distill the Core Thesis & Align on Spoken Script
1. **Verify against reality:** Check live code/docs/post so claims are accurate, then strip away implementation minutiae that obscure the main idea.
2. **Follow the 5-step conversational arc (~140–190 words total across 4–6 punchy chapters for 60–80s):**
   - **Concrete Pain (Both Sides):** Start straight on real pain for both parties. Zero throat-clearing.
   - **Why Current Fixes Fail + Criteria:** Show existing workarounds breaking down (e.g., ad monopolies, arms races) and state clear criteria for a better model — without shoehorning unrelated historical attempts that break flow.
   - **Core Conceptual Model (Uninterrupted):** Explain the central mechanism in clear, concrete 4–7s custom-drawn visual beats without interrupting it with protocol or infrastructure plumbing.
   - **How It Works Technically + Discovery (Near the End):** Add a brief, plain-English technical + discovery explanation near the end (zero spec dumps — no SMTP/DNS/HTTP/JSON schemas).
   - **End-to-End Visual Recap → Dedicated End Card (+2.5s):** Close with a concise visual recap of the whole flow right before the clean brand wordmark + URL lockup.
3. **Align on the script before rendering:** For essays and conceptual explainers, align on the plain-English spoken script structure before generating audio or rendering video.
4. **Design a bespoke visual beat for every 4–7 seconds** before generating audio. If two beats share the same layout, redesign one. Give each point room to land — avoid rapid-fire jumps that outpace the listener.

### Stage 2 — Audio First (Fresh TTS, Trimmed Speech Bounds, Uniform Gaps & Bed)
1. **Generate one voice clip per chapter** (`ch01.mp3`, `ch02.mp3`, ...) using the strict $0 local/open-source TTS default (local **Kokoro-82M** or `uvx edge-tts`; parse `.vtt` cue timestamps or detect speech bounds via `silencedetect`). Only use paid ElevenLabs TTS via `fal.ai` if explicitly requested by the user (in which case, flatten multi-chunk blocks and reconcile against source narration so words never split). Always invalidate/clear cached clips whenever chapter copy changes.
2. **Trim dead air on every clip FIRST** (`[max(0, firstWordStart - 0.04s), min(rawDur, lastWordEnd + 0.08s)]`) and check internal silences via `silencedetect`.
3. **Place clips on a deterministic speech clock** (`speechStart[i] = speechEnd[i-1] + TARGET_SPEECH_GAP`, e.g. `~1.05s` uniform speech-to-speech gap yielding `~1.1–1.3s` acoustic pauses on `silencedetect`; never subtract transition overlap from speech gaps or from the closing hold). Assert all measured inter-chapter gaps before proceeding.
4. **Mix master audio** (`loudnorm=I=-16:TP=-1.5` on VO, calm ambient bed around `~88 BPM` for founder/essay explainers ducked under speech and swelling on the end card; omit bouncy/cartoony pop SFX on beat switches).

### Stage 3 — Build Bespoke Animated Scenes
- Drive every beat directly from exact spoken word timestamps (`wordTime(ch, "keyword")`).
- Vary entrance/exit motion, geometry, color accents, and props across beats so every 4 seconds feels freshly hand-crafted.
- Keep captions concise (`≤58` chars per pill, split cleanly on punctuation/halves, zero orphan 1–2 word tails) in a dedicated bottom safe zone.

### Stage 4 — Mandatory Visual QA Before Full Render
Never encode a full MP4 blind:
1. Render a **3×3 contact sheet** (9 representative frames) spanning every chapter, peak mid-action beats (arrows, stamps, pills, forks), and the end card BEFORE final full-MP4 encode.
2. Visually inspect the contact sheet (and zoom individual stills if needed) for overlapping arrows/stamps/pills, clipped text, awkward captions, contrast, and visual variety. Fix every defect before encoding.

### Stage 5 — Encode & Verify Delivery
- Render 1080p (or 720p for fast web/chat sharing) H.264 `yuv420p` + AAC with `-movflags +faststart`, plus a crisp JPG poster frame.
- Extract and visually inspect a **final 3×3 contact sheet directly from the encoded MP4** before delivering.
- Verify loudness with `ffmpeg -af volumedetect` (`-22` to `-16 dB` mean, peak `< -1.0 dB`) AND verify exact `~1.1–1.3s` inter-chapter acoustic pauses on the rendered voice stem via `silencedetect`.

---

## References

- `references/audio-and-music.md` — Speech-bound trimming, deterministic `CHAPTER_GAP` math & assertions, strict $0 local/open-source TTS default (Kokoro-82M / `edge-tts`), explicit-request-only ElevenLabs timestamp flattening, synthesized & AI music beds, SFX, and loudness verification.
- `references/visual-and-rendering.md` — Kinetic whiteboard SVG architecture (`aliceandbot.com` pattern), anti-cookie-cutter beat design, Playwright/FFmpeg & Remotion rendering tips, end-card craft, and client-side web playback.
