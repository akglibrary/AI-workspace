# speak-reply config

Settings for the `speak-reply` hook. Copy this file and name it `speak-reply.config.md`.

- **Global config (all projects):** put it in this folder, `.claude/hooks/speak-reply/`.
- **Project config (one project):** put it in that project root. It replaces the global config fully.

## Settings

- **enabled:** true
- **engine:** spd-say
- **language:** hinglish
- **translate:** true
- **voice_hi:**
- **voice_en:**
- **speed_hi:** 0
- **speed_en:** -15
- **sentence_pause:** 0.4
- **max_chars:** 500
- **skip_code:** true
- **replay_button:** true

## Meaning of each key

- `enabled`: turn the voice on or off (`true` or `false`).
- `engine`: the offline TTS engine, `spd-say` or `piper`.
- `language`: the spoken language: `hinglish` (default), `hi` (Hindi) or `en` (English).
  - The hook reads it on every reply, so a change works from the next reply.
  - `hinglish`: Hindi mixed with common English words, like normal office talk.
  - `hi`: pure spoken Hindi.
  - `en`: English, with no translation and no tokens.
  - `hinglish` and `hi` need a Hindi voice (for Piper, a Hindi model file).
- `translate`: `true` translates the reply when `language` is `hi` or `hinglish`.
  - It uses the Claude CLI with the Haiku model, so the voice starts about 5 to 10 seconds later.
  - The model is always Haiku. It cannot be changed here.
- `voice_hi`: the voice for `hi` and `hinglish`.
  - For `spd-say`: a voice name from `spd-say -L`. Leave it empty for the default voice.
  - For `piper`: the full path to a Hindi `.onnx` model file. Piper needs this value.
    - Natural Hindi voices: `hi_IN-priyamvada-medium.onnx` (female), `hi_IN-pratham-medium.onnx` (male).
    - Example: `~/.local/share/piper/voices/hi_IN-priyamvada-medium.onnx`
- `voice_en`: the voice for `en`.
  - For `spd-say`: a voice name. Leave it empty for the default voice.
  - For `piper`: the full path to an English `.onnx` model file.
    - Natural English voices: `en_US-ryan-high.onnx` (male, the clearest), `en_US-lessac-medium.onnx` (female), `en_GB-alba-medium.onnx` (female, British).
    - Example: `~/.local/share/piper/voices/en_US-ryan-high.onnx`
- `speed_hi`: the speed for `hi` and `hinglish`, from `-100` (slow) to `100` (fast). `0` is normal.
- `speed_en`: the speed for `en`. `-15` is a little slow, so English is clear.
- `sentence_pause`: the pause after each sentence, in seconds (Piper only).
- `max_chars`: the most characters to speak.
- `skip_code`: `true` skips code blocks.
- `replay_button`: `true` shows a desktop notification with **🔁 Listen again** and **⏹ Stop** buttons.
  - You can also run `speak-reply.sh --replay` or `speak-reply.sh --stop`, for example from a keyboard shortcut.
