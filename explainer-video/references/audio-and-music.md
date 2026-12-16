# Audio, Trimmed Speech Pacing, Timestamps & Music

## 0. Costless Neural Voiceover (Default, $0, Zero API Key)

When you want natural narration at **zero cost** with no paid API key required, use Microsoft Edge's neural TTS via `uvx edge-tts` or local open-weights **Kokoro-82M**:

### Option A: `uvx edge-tts` (recommended zero-cost default)
- **Best voices (CRITICAL: use monolingual `*Neural`, NOT `*MultilingualNeural`):**
  - `en-US-AndrewNeural` — warm, calm, articulate, natural cadence.
  - `en-US-BrianNeural` — crisp, casual, approachable narrator.
  - `en-US-AriaNeural` / `en-US-JennyNeural` — clear female narrators.
  - **Gotcha:** Avoid `*MultilingualNeural` voices for English-only scripts — per-clause language detection can misfire into Spanish/Portuguese on short phrases.
- **Command (per chapter):**
  ```bash
  uvx edge-tts \
    --voice en-US-AndrewNeural \
    --rate="+0%" \
    --text "..." \
    --write-media audio/ch01.mp3 \
    --write-subtitles audio/ch01.vtt
  ```
  - Keep natural `1.0x` pacing (`+0%`, or at most `+5%` only if a voice drags). Avoid `+15%`–`+18%` speed-ups or peppy ad-voice cadence so each point stays easy to follow.

### Option B: Local Kokoro-82M (`kokoro-onnx` / `kokoro`)
- **100% offline & costless** (~300 MB ONNX model download once).

---

## 1. Studio Upgrade: ElevenLabs TTS with Exact Character Timestamps (`FAL_KEY`)

Using fal.ai's ElevenLabs TTS endpoint returns both the MP3 and exact character-level timestamps in one request — zero Whisper pass and zero spelling drift:
- **Endpoint:** `https://fal.run/fal-ai/elevenlabs/tts/turbo-v2.5` (or discover active endpoints via `GET https://api.fal.ai/v1/models?category=text-to-audio`).
- **Voice:** Calm, grounded, conversational narrator — NOT peppy, hyped, or ad-voice (e.g., `Matilda`, `Jessica`, `Liam`, or `Chris`).
- **Settings:** `stability: 0.42–0.50` (even, unhurried delivery without exaggerated inflections), `similarity_boost: 0.78`, `speed: 1.0` (natural `1.0x` default; at most `1.03–1.05` only if a voice drags, NEVER `1.15–1.18` speed-ups or rapid-fire delivery; if adjusting in ffmpeg, keep `atempo=1.0`–`1.05`), `timestamps: true`.
- **Per-chapter generation & caching:** Generate one MP3 per chapter (`ch01.mp3`, `ch02.mp3`, ...) and cache by `(narration, voice, speed)`.

---

## 2. Flattening Multi-Chunk Character Timestamps (CRITICAL)

ElevenLabs may split a chapter's `timestamps` array into multiple blocks mid-word (`"chatbo"` + `"t"`). Always:
1. Concatenate all blocks into flat `chars[]`, `starts[]`, `ends[]` arrays BEFORE splitting on whitespace.
2. Reconcile tokens against `narration.trim().split(/\s+/)` so tokens never split mid-word while keeping exact first-char `startSec` and last-char `endSec`.

---

## 3. Speech-Bound Trimming & Deterministic Segment-End Pacing (CRITICAL BUG FIX)

**NEVER schedule chapters using raw `ffprobe format=duration` + `leadIn + tailSec + overlapSec`.**

Why raw-duration scheduling breaks explainers:
1. TTS engines inject unpredictable leading (`0.03–0.12s`) and trailing (`0.15–0.85s+`) dead air per clip. Adding fixed `tailSec + leadInSec` on top creates erratic 1.4–1.5s awkward stalls on some chapters while other chapters snap in abruptly.
2. Subtracting visual `transitionFrames` from `cursorFrame` without compensating the speech clock collapses pauses to near-zero (or slices off the breathing hold before the closing end card).
3. TTS models can also insert `0.9–1.2s` mid-chapter sentence silences that sound longer than actual chapter breaks.

### Mandatory Speech-Clock Pipeline (Exact Algorithm)
1. **Trim every raw clip to speech bounds FIRST:**
   - With word timestamps (`firstS = words[0].s`, `lastE = words[words.length - 1].e`):
     ```js
     const trimStart = Math.max(0, firstS - 0.04);
     const trimEnd = Math.min(rawDur, lastE + 0.08);
     const rawClipDur = trimEnd - trimStart;
     ```
   - Without word timestamps (e.g., plain `edge-tts` without `.vtt` parse): detect exact speech bounds with `ffmpeg -i raw.mp3 -af silencedetect=noise=-38dB:d=0.05 -f null -` and trim `[firstNonSilent - 0.04, lastNonSilent + 0.08]`.
   - Render each trimmed clip to 48 kHz stereo WAV (`ffmpeg -ss trimStart -t rawClipDur -af "atempo=...,highpass=f=80"`), then measure `clipDur` with `ffprobe` and rescale word timestamps by `scale = clipDur / rawClipDur`.
2. **Schedule directly on a master speech clock:**
   - Choose one explicit, uniform inter-chapter speech gap:
     - Default calm, unhurried conversational pace (~`1.0x` default, NEVER peppy or rushed at `1.15x–1.18x+`): **`TARGET_SPEECH_GAP = 1.05s`** (range `1.00–1.25s`, yielding a clean, consistent `~1.0–1.5s` acoustic pause on `silencedetect` between chapters so every point has room to land).
     - Tight-gap kinetic mode (only if explicitly requested, e.g., `aliceandbot.com`): **`TARGET_SPEECH_GAP = 0.42s`**.
   - Place each clip so true `nextFirstWordStart - prevLastWordEnd === TARGET_SPEECH_GAP` (exact to ±15 ms):
     ```js
     // Pad already included inside trimmed clips:
     // prevTrail = (trimEnd - lastE) * scale, nextLead = (firstS - trimStart) * scale
     const clipGap = Math.max(0, TARGET_SPEECH_GAP - prevTrail - nextLead);
     speechStart[i] = speechEnd[i - 1] + clipGap;
     ```
   - Place visual chapter boundaries mid-gap (`chapterStart = speechStart - gap/2`) — NEVER subtract visual transition frames from `speechStart` or from the final chapter's post-speech hold (`END_CARD_HOLD = 2.6–2.9s` after `lastWordEnd`).
3. **Assert gaps programmatically before rendering video:**
   - Log every `ch[i] -> ch[i+1]` true speech gap (`nextFirstWordGlobal - prevLastWordGlobal`) and fail the build if any gap deviates outside `[TARGET - 0.08, TARGET + 0.08]`.
   - Also run `ffmpeg -i vo_norm.wav -af silencedetect=noise=-38dB:d=0.15 -f null -` to confirm zero accidental 1.2s+ dead-air holes inside or between chapters.

---

## 4. Background Music, Synced SFX & Loudness

- **Voiceover normalization:** Mix trimmed VO clips via `adelay` + `amix=normalize=0`, then apply `loudnorm=I=-16:TP=-1.5:LRA=11` so speech stays warm, even, and punchy.
- **Music bed:**
  - **Zero-cost crisp option (proven on `aliceandbot.com`):** Synthesize a clean, warm major-key plucked marimba/rhodes arpeggio bed (`C -> Am -> F -> G` at `116–128 BPM`) directly in Node PCM, swelling `1.5x` gently during the end card and fading cleanly to `0`. Zero dull drones, zero licensing issues, exact duration match.
  - **Studio AI option (`FAL_KEY`):** ElevenLabs Music (`fal-ai/elevenlabs/music`) or Lyria (`fal-ai/lyria2`), prompted for *instrumental only, bright modern minimalist tech explainer groove, warm major key, 112–120 BPM, light plucked guitars/marimba, plenty of midrange space for voiceover*, ducked to `0.10–0.15` under speech and swelling gently on the end card.
- **Beat-switch SFX:** Subtle filtered air-whoosh + crisp soft pop (`0.18–0.24s`) triggered on real beat transitions (slightly louder on chapter switches, softer on sub-beats) — never spam every animation tick.
- **Final loudness check:** Run `ffmpeg -i out.mp4 -af volumedetect -f null /dev/null` — target `-20` to `-15 dB` mean, `max_volume < -1.0 dB` (zero clipping).
