# Audio, Costless & Studio Voiceover, Timestamps & Music

## 0. Costless Neural Voiceover (Default, $0, Zero API Key)

When you want natural-sounding technical narration at **zero cost** with no paid API key required, use Microsoft Edge's neural TTS via `uvx edge-tts` (instant, no weights download) or local open-weights **Kokoro-82M**:

### Option A: `uvx edge-tts` (recommended zero-cost default)
- **Zero install & zero cost:** Runs directly via `uvx edge-tts` (requires only `uv` and outbound HTTPS).
- **Best voices for engineering explainers (CRITICAL: use monolingual `*Neural`, NOT `*MultilingualNeural`):**
  - `en-US-AndrewNeural` — warm, calm, articulate, natural cadence (great default).
  - `en-US-BrianNeural` — crisp, casual, approachable technical narrator.
  - `en-US-AriaNeural` / `en-US-JennyNeural` — clear female narrators.
  - **Gotcha:** Avoid `*MultilingualNeural` voices for English-only technical scripts — their per-clause language detector can misfire into Spanish or Portuguese on short code phrases (e.g., `"No loops, no recursion..."`). Always audition generated clips before running the full video encode.
- **Command (per scene, run scenes in parallel with `ThreadPoolExecutor`):**
  ```bash
  uvx edge-tts \
    --voice en-US-AndrewNeural \
    --rate="+12%" \
    --text "Does removing half the language make real backends simpler?" \
    --write-media public/vo/01-question.mp3 \
    --write-subtitles public/vo/01-question.vtt
  ```
- **Prosody tips:** Use clean punctuation (commas and periods) for natural pacing, spell tricky identifiers phonetically only if mispronounced (test once and listen/check), and generate one MP3 per scene so you can measure each clip with `ffprobe` and set each Remotion scene's exact `durationInFrames`.

### Option B: Local Kokoro-82M (`kokoro-onnx` / `kokoro`)
- **100% offline & costless** (~300 MB ONNX model download once). Great when running in an air-gapped environment or batch-rendering hundreds of clips without external requests.

---

## 1. Paid Studio Upgrade: ElevenLabs TTS with Exact Character-Level Timestamps (fal.ai)

Using fal.ai's ElevenLabs Turbo TTS endpoint returns both the spoken MP3 and exact character-level start/end timestamps in a single request — no separate Whisper pass and zero spelling drift on technical identifiers (`OpenAPI`, `llms.txt`, `Safescript`, domain names).

Recommended narration parameters for crisp, lightly upbeat engineering explainers:
- **Endpoint:** `https://fal.run/fal-ai/elevenlabs/tts/turbo-v2.5` (discover active endpoints dynamically via `GET https://api.fal.ai/v1/models?category=text-to-audio` if needed).
- **Voice:** Warm, articulate, slightly energetic narrator (e.g., `Liam` or `Chris` — avoid deep/solemn voices unless the topic explicitly calls for gravity).
- **Settings:** `stability: 0.35–0.40` (natural inflection without melodrama), `similarity_boost: 0.78`, `speed: 1.15–1.20`, `timestamps: true`.
- **Per-chapter generation & caching:** Generate one MP3 per chapter (`01-hook.mp3`, `02-tension.mp3`, ...) and cache against `(narration, voice, speed)`. Editing one scene only regenerates that single file in ~2 seconds.

## 2. Flattening Multi-Chunk Character Timestamps (CRITICAL)

ElevenLabs may split a chapter's `timestamps` array into multiple blocks mid-word (e.g., `"chatbo"` in block 0 and `"t"` in block 1, or `"V"` and `"M"`). Always:
1. **Concatenate all blocks first** into flat `chars[]`, `starts[]`, `ends[]` arrays before splitting on whitespace.
2. **Reconcile against `scene.narration.split(/\s+/)`** so any token split across punctuation or chunk boundaries merges back cleanly while preserving the first character's `startSec` and the last character's `endSec`.

```js
function charTimestampsToWords(timestampBlocks, leadInSec, fps) {
  const chars = [], starts = [], ends = [];
  for (const b of timestampBlocks) {
    for (let i = 0; i < (b.characters?.length ?? 0); i++) {
      chars.push(b.characters[i]);
      starts.push(b.character_start_times_seconds?.[i] ?? 0);
      ends.push(b.character_end_times_seconds?.[i] ?? 0);
    }
  }
  const words = [];
  let cur = "", wStart = null, wEnd = null;
  for (let i = 0; i < chars.length; i++) {
    if (/\s/.test(chars[i])) {
      if (cur) {
        words.push({
          word: cur,
          startSec: Number((wStart + leadInSec).toFixed(3)),
          endSec: Number((wEnd + leadInSec).toFixed(3)),
          startFrame: Math.round((wStart + leadInSec) * fps),
          endFrame: Math.round((wEnd + leadInSec) * fps),
        });
        cur = ""; wStart = null; wEnd = null;
      }
    } else {
      if (wStart === null) wStart = starts[i];
      wEnd = ends[i];
      cur += chars[i];
    }
  }
  if (cur) {
    words.push({
      word: cur,
      startSec: Number((wStart + leadInSec).toFixed(3)),
      endSec: Number((wEnd + leadInSec).toFixed(3)),
      startFrame: Math.round((wStart + leadInSec) * fps),
      endFrame: Math.round((wEnd + leadInSec) * fps),
    });
  }
  return words;
}
```

Measure each MP3's true duration with `ffprobe` (`-show_entries format=duration`), add tight `leadInSec` (`~0.20s`), `tailSec` (`~0.35s`, `~0.65s` before the closing brand card), plus transition overlap (`transitionFrames / fps`) on non-final chapters.

## 3. Background Music, Subtle SFX & Ducking

For paid studio polish, generate instrumental stems using active audio models on `fal.ai` (discover via `GET https://api.fal.ai/v1/models?category=text-to-audio`):
- **Music beds:** ElevenLabs Music (`fal-ai/elevenlabs/music`), Google Lyria (`fal-ai/lyria2`, `fal-ai/lyria3/pro`), or Stable Audio (`fal-ai/stable-audio-25/text-to-audio`).
  - **Prompting guidance:** Specify *instrumental only, no vocals, no heavy drums, bright modern minimalist electronic / indie-acoustic tech explainer groove, warm major key, steady 108–118 BPM, light plucked guitars/marimba/soft Rhodes, curious and optimistic mood, clean loopable rhythm, leaves plenty of midrange space for voiceover*.
- **Zero-cost fallback (no music API key):** Use a curated royalty-free warm major-key instrumental stem, or a very quiet, tasteful major9 ambient bed + crisp harmonic pluck chimes synced to scene transitions and `PROVEN`/`PASS` beats (never loud raw sine waves or gloomy minor-key drones).
- **UI & beat-switch SFX:** Use `fal-ai/elevenlabs/sound-effects/v2` (or crisp synthesized harmonic plucks/soft thumps) for subtle ticks and confirmation chimes (`0.15–0.35s` each).
- **Mixing & loudness:**
  - Voiceover at `1.0` volume.
  - Background music ducked to `0.10–0.16` under speech, swelling gently during the dedicated ~2.5s closing brand card before fading to `0`.
  - SFX at `0.25–0.38` volume, triggered strictly on meaningful visual switches (never spam every frame).
  - Verify final MP4 levels with `ffmpeg -i out.mp4 -af volumedetect -f null /dev/null`: target `-22` to `-16 dB` mean, `max_volume < -1.0 dB` (zero clipping).
