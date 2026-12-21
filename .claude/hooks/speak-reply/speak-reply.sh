#!/usr/bin/env bash
# speak-reply: read Claude's last reply aloud.
# - Runs on the Stop event.
# - Uses an offline TTS engine (spd-say or piper).
# - Can translate the reply into Hindi with the Claude CLI.
# - Always exits with code 0, so Claude is never blocked.
#
# Modes:
# - Hook mode (no argument): read the reply, clean it, start the speak mode.
# - Speak mode (--speak): translate if needed, save the text, then speak.
#   - It runs in the background, in its own process group.
# - Notify mode (--notify): show the "Listen again" and "Stop" buttons (with Python and D-Bus).
#   - It runs in its own process group, so stopping the speech keeps the buttons.
# - Replay (--replay): speak the last saved text again, with no translation.
# - Stop (--stop): stop the voice now.

# Hide every error from the chat.
exec 2>/dev/null

# Add the user bin folder to PATH. Some apps (like VS Code) do not have it.
export PATH="$HOME/.local/bin:$PATH"

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
SPEAK_ARG="--speak"
NOTIFY_ARG="--notify"

# The cache folder keeps the last spoken reply, for the replay.
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/speak-reply"
LAST="$CACHE/last.json"
NOTIFY_ID="$CACHE/notify.id"

# Stop every run of one mode.
# - Each run is its own process group, so kill the whole group.
# - This also stops its translation, piper and aplay.
stop_mode() {
  local pid
  for pid in $(pgrep -f -- "$SELF $1"); do
    kill -- "-$pid" 2>/dev/null || kill "$pid"
  done
}

# Stop the voice now.
# - Cancel old spd-say messages.
# - Stop old speak-mode runs.
stop_speech() {
  command -v spd-say >/dev/null && spd-say -C
  stop_mode "$SPEAK_ARG"
}

# Take a lock, so two runs never stop and start the voice at the same time.
# - Without it, two fast clicks start two voices that play together.
# - The lock is held until this process ends.
# - The background runs close this file (9>&-), so they never keep the lock.
take_lock() {
  mkdir -p "$CACHE"
  exec 9>"$CACHE/lock"
  flock -w 10 9
}

# ======================================================================
# Stop mode
# ======================================================================
if [ "$1" = "--stop" ]; then
  take_lock
  stop_speech
  exit 0
fi

# ======================================================================
# Replay mode
# - Read the saved text and settings, then speak again.
# - No translation, so it uses no tokens.
# ======================================================================
if [ "$1" = "--replay" ]; then
  [ -f "$LAST" ] || exit 0
  take_lock
  stop_speech
  SR_TEXT="$(jq -r '.text // empty' "$LAST")" \
  SR_ENGINE="$(jq -r '.engine // empty' "$LAST")" \
  SR_LANGUAGE="$(jq -r '.language // empty' "$LAST")" \
  SR_VOICE="$(jq -r '.voice // empty' "$LAST")" \
  SR_SPEED="$(jq -r '.speed // 0' "$LAST")" \
  SR_PAUSE="$(jq -r '.pause // 0.4' "$LAST")" \
  SR_TRANSLATE=false SR_REPLAY=1 SR_NOTIFY=false \
    setsid bash "$SELF" "$SPEAK_ARG" </dev/null >/dev/null 2>&1 9>&- &
  exit 0
fi

# ======================================================================
# Notify mode
# - Show one notification with two buttons.
# - After a click, show it again, so the buttons can be used many times.
# - Stop when the user closes it.
# ======================================================================
if [ "$1" = "$NOTIFY_ARG" ]; then
  # Short preview of the reply.
  # - Remove < > &, because the notification may read them as markup.
  preview=$(jq -r '.text // empty' "$LAST" | tr -d '<>&')
  preview=$(LC_ALL=C.UTF-8 bash -c 'printf "%s" "${1:0:120}"' _ "$preview")
  [ "${#preview}" -ge 120 ] && preview="$preview…"

  # Show the notification and wait for clicks, in one Python process.
  # - GNOME sends a click only to the process that made the notification.
  #   - So a one-time command, like gdbus call, never gets the click.
  # - Do not use notify-send.
  #   - On Ubuntu 26.04, AppArmor blocks its check for buttons.
  #   - So it always shows the notification with no buttons.
  # - Values go in by env, so the text needs no quoting.
  SR_PREVIEW="$preview" SR_SELF="$SELF" SR_ID_FILE="$NOTIFY_ID" \
    python3 -I - <<'PY'
import os, signal, subprocess, time
from gi.repository import Gio, GLib

IFACE = "org.freedesktop.Notifications"
PATH = "/org/freedesktop/Notifications"
self_path = os.environ["SR_SELF"]
id_file = os.environ["SR_ID_FILE"]
preview = os.environ.get("SR_PREVIEW", "")

bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
loop = GLib.MainLoop()
state = {"id": 0, "last_click": 0.0, "acted": {}}


def show():
    # Replace the old notification, so only one is shown.
    try:
        old = int(open(id_file).read().strip() or 0)
    except (OSError, ValueError):
        old = 0
    if state["id"]:
        old = state["id"]
    # resident: keep the notification open after a click.
    hints = {"resident": GLib.Variant("b", True)}
    res = None
    # GNOME lets only the owner process replace a notification.
    # - So if the replace fails, show a new one (id 0).
    for rid in dict.fromkeys((old, 0)):
        args = GLib.Variant("(susssasa{sv}i)", (
            "Claude voice", rid, "audio-speakers", "Claude reply", preview,
            ["replay", "🔁 Listen again", "stop", "⏹ Stop"], hints, 0))
        try:
            res = bus.call_sync(IFACE, PATH, IFACE, "Notify", args,
                                GLib.VariantType("(u)"), 0, 5000, None)
            break
        except GLib.Error:
            pass
    if res is None:
        loop.quit()
        return False
    state["id"] = res.unpack()[0]
    # Save the id at once, so the next reply can replace this notification.
    with open(id_file, "w") as f:
        f.write(str(state["id"]))
    return False


def on_signal(conn, sender, path, iface, name, params):
    vals = params.unpack()
    if vals[0] != state["id"]:
        return
    if name == "ActionInvoked":
        # A button was clicked. Run it in the background.
        state["last_click"] = time.monotonic()
        # Ignore the same button if it came less than 1 second ago.
        # - This blocks a double click and a doubled desktop event.
        now = time.monotonic()
        if now - state["acted"].get(vals[1], -10.0) < 1:
            return
        state["acted"][vals[1]] = now
        if vals[1] in ("replay", "stop"):
            subprocess.Popen(["bash", self_path, "--" + vals[1]],
                             stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL)
    elif name == "NotificationClosed":
        # Closed right after a click: the desktop did not keep it open.
        # - Show it again, so the buttons can be used many times.
        # Else the user closed it, so stop.
        if time.monotonic() - state["last_click"] < 2:
            state["id"] = 0
            GLib.idle_add(show)
        else:
            loop.quit()


def on_term():
    # A new reply stops this process.
    # - Close our own notification first, so only one is shown.
    if state["id"]:
        try:
            bus.call_sync(IFACE, PATH, IFACE, "CloseNotification",
                          GLib.Variant("(u)", (state["id"],)), None, 0, 2000, None)
        except GLib.Error:
            pass
    loop.quit()
    return False


GLib.unix_signal_add(GLib.PRIORITY_HIGH, signal.SIGTERM, on_term)

# Listen before the notification is shown, so no click is missed.
bus.signal_subscribe(None, IFACE, None, PATH, None,
                     Gio.DBusSignalFlags.NONE, on_signal)
show()
if state["id"]:
    loop.run()
PY
  exit 0
fi

# ======================================================================
# Speak mode
# - All values come from env values set by the hook mode.
# ======================================================================
if [ "$1" = "$SPEAK_ARG" ]; then
  text="$SR_TEXT"

  # Pick the style of the translation.
  # - hi: pure spoken Hindi.
  # - hinglish: Hindi mixed with common English words.
  style=""
  case "$SR_LANGUAGE" in
    hi)
      style="natural, spoken Hindi in Devanagari script."
      ;;
    hinglish)
      style="natural, spoken Hinglish: Hindi mixed with common English words, the way people talk at work in India.
Use Hindi grammar, but keep everyday English words (like update, test, file, check, done) as English words.
Write everything in Devanagari script, so a Hindi voice can read it.
Example: मैंने हुक अपडेट कर दिया है, अब आप टेस्ट कर सकते हो।"
      ;;
  esac

  # Translate when asked.
  # - Turn off all hooks in the call, so this hook does not start again.
  # - SPEAK_REPLY_CHILD is a second guard against a loop.
  # - Do not save the call as a session.
  # - If it fails or takes too long, keep the English text.
  if [ -n "$style" ] && [ "$SR_TRANSLATE" = "true" ] && command -v claude >/dev/null; then
    prompt="Translate the text below into $style
Write it the way a friendly Indian colleague would say it out loud.
Do not translate word by word.
Sound warm and human. Use simple, everyday words that people really say.
Do not use formal or bookish Hindi words like कृपया or सूचित. Use words like प्लीज़ or बताना.
Use short sentences, with commas and full stops for natural pauses.
A few light spoken words are fine, like अच्छा, तो or बस. Do not overuse them.
Keep technical words like hook, config, file, API and Claude as they are, but write them in Devanagari.
Never use English (Latin) letters. Every word must be in Devanagari, for example हुक, कॉन्फ़िग, फ़ाइल.
Do not use bullet points or list markers. Write plain sentences only.
Output only the translated text, with no notes, quotes or markdown.

Text:
$text"
    hindi=$(cd /tmp && SPEAK_REPLY_CHILD=1 timeout 60 claude -p \
      --model haiku \
      --no-session-persistence \
      --disable-slash-commands \
      --tools "" \
      --settings '{"disableAllHooks":true}' \
      "$prompt" </dev/null)
    # Remove markdown signs that the model may still add.
    # - Remove list markers at line start, such as "- " and "1. ".
    hindi=$(printf '%s\n' "$hindi" | sed -E 's/^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]+//' \
      | tr -d '*#`|' | tr '\n' ' ' | tr -s '[:space:]' ' ')
    [ -n "${hindi// /}" ] && text="$hindi"
  fi

  # Save the final text and settings for the replay.
  # - A replay does not save again, because the text is the same.
  if [ "$SR_REPLAY" != "1" ]; then
    mkdir -p "$CACHE"
    jq -n --arg text "$text" --arg engine "$SR_ENGINE" --arg language "$SR_LANGUAGE" \
      --arg voice "$SR_VOICE" --arg speed "$SR_SPEED" --arg pause "$SR_PAUSE" \
      '{text: $text, engine: $engine, language: $language, voice: $voice, speed: $speed, pause: $pause}' \
      > "$LAST"
  fi

  # Show the "Listen again" button.
  # - Only when a desktop is running and python3 with PyGObject is installed.
  if [ "$SR_NOTIFY" = "true" ] && python3 -I -c 'import gi' >/dev/null 2>&1 \
     && [ -n "$DBUS_SESSION_BUS_ADDRESS$DISPLAY$WAYLAND_DISPLAY" ]; then
    setsid bash "$SELF" "$NOTIFY_ARG" </dev/null >/dev/null 2>&1 &
  fi

  if [ "$SR_ENGINE" = "spd-say" ]; then
    # Pick the voice language with -l.
    # - Use -w to wait, so a new reply can stop this process.
    # - Hinglish uses the Hindi voice.
    voice_lang="$SR_LANGUAGE"
    [ "$voice_lang" = "hinglish" ] && voice_lang="hi"
    args=(-w -r "$SR_SPEED" -l "$voice_lang")
    [ -n "$SR_VOICE" ] && args+=(-y "$SR_VOICE")
    spd-say "${args[@]}" -- "$text"
  else
    # Change speed to Piper's length scale.
    # - speed 0 -> 1.0, speed 100 -> 0.5 (faster), speed -100 -> 1.5 (slower).
    scale=$(awk -v s="$SR_SPEED" 'BEGIN { printf "%.2f", 1 - s / 200 }')

    # Read the sample rate from the model's .json file.
    # - Default is 22050.
    rate=$(jq -r '.audio.sample_rate // empty' "$SR_VOICE.json")
    [[ "$rate" =~ ^[0-9]+$ ]] || rate=22050

    printf '%s' "$text" \
      | piper --model "$SR_VOICE" --length-scale "$scale" \
          --sentence-silence "$SR_PAUSE" --output-raw \
      | aplay -q -r "$rate" -f S16_LE -t raw -
  fi
  exit 0
fi

# ======================================================================
# Hook mode
# ======================================================================

# Stop when this run comes from our own translation call.
[ -n "$SPEAK_REPLY_CHILD" ] && exit 0

# Read the hook JSON from stdin.
input=$(cat)

# ---------- Config ----------

# Find the project root.
# - Use CLAUDE_PROJECT_DIR when it is set.
# - Else use "cwd" from the hook JSON.
root="${CLAUDE_PROJECT_DIR:-$(printf '%s' "$input" | jq -r '.cwd // empty')}"

# Find the config file. Use the first one found:
# - 1. The project root. A project file always wins.
# - 2. The hook folder (the global config for all projects).
# - 3. None: use the default values.
config=""
for f in "${root:+$root/speak-reply.config.md}" "$(dirname "$SELF")/speak-reply.config.md"; do
  if [ -n "$f" ] && [ -f "$f" ]; then config="$f"; break; fi
done

# Read one value from the config file.
# - The line form is: - **key:** value
# - Prints the default when the file or key is missing.
get_conf() {
  local key="$1" def="$2" val=""
  if [ -n "$config" ]; then
    val=$(grep -m1 -E "^- \*\*$key:\*\*" "$config" | sed -E "s/^- \*\*$key:\*\*[[:space:]]*//; s/[[:space:]]+$//")
  fi
  printf '%s' "${val:-$def}"
}

enabled=$(get_conf enabled true)
engine=$(get_conf engine spd-say)
language=$(get_conf language hinglish)
translate=$(get_conf translate true)
voice_hi=$(get_conf voice_hi "")
voice_en=$(get_conf voice_en "")
speed_hi=$(get_conf speed_hi 0)
speed_en=$(get_conf speed_en -15)
sentence_pause=$(get_conf sentence_pause 0.4)
max_chars=$(get_conf max_chars 500)
skip_code=$(get_conf skip_code true)
replay_button=$(get_conf replay_button true)

# Check the values.
# - Use the default when a value is not valid.
[ "$enabled" = "false" ] && exit 0
case "$engine" in spd-say|piper) ;; *) engine="spd-say" ;; esac
case "$language" in en|hi|hinglish) ;; *) language="hinglish" ;; esac
[ "$translate" = "false" ] || translate=true
[[ "$sentence_pause" =~ ^[0-9]+(\.[0-9]+)?$ ]] || sentence_pause=0.4
[[ "$max_chars" =~ ^[0-9]+$ ]] && [ "$max_chars" -gt 0 ] || max_chars=500
[ "$skip_code" = "false" ] || skip_code=true
[ "$replay_button" = "false" ] || replay_button=true

# Pick the voice and speed for the language.
# - en uses voice_en and speed_en.
# - hi and hinglish use voice_hi and speed_hi.
if [ "$language" = "en" ]; then
  voice="$voice_en"; speed="$speed_en"; def_speed=-15
else
  voice="$voice_hi"; speed="$speed_hi"; def_speed=0
fi
[[ "$speed" =~ ^-?[0-9]+$ ]] && [ "$speed" -ge -100 ] && [ "$speed" -le 100 ] || speed=$def_speed

# Expand ~ at the start of the voice path.
voice="${voice/#\~/$HOME}"

# Stop when the engine or its parts are missing.
command -v "$engine" >/dev/null || exit 0
if [ "$engine" = "piper" ]; then
  # Piper needs a model file and aplay.
  [ -n "$voice" ] && [ -f "$voice" ] || exit 0
  command -v aplay >/dev/null || exit 0
fi

# ---------- Get the reply text ----------

# First, use the last_assistant_message field.
text=$(printf '%s' "$input" | jq -r '.last_assistant_message // empty')

# Else, read the last assistant text from the transcript.
# - Read the file from the end, so we stop at the first match.
# - Skip lines that are not valid JSON.
if [ -z "$text" ]; then
  tp=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
  if [ -n "$tp" ] && [ -f "$tp" ]; then
    text=$(tac "$tp" \
      | jq -Rc 'fromjson? | select(.type == "assistant")
          | [.message.content[]? | select(.type == "text") | .text]
          | join("\n") | select(length > 0)' \
      | head -n1 | jq -r '.')
  fi
fi

[ -z "$text" ] && exit 0

# ---------- Clean the text ----------

# Remove code blocks when skip_code is true.
if [ "$skip_code" = "true" ]; then
  text=$(printf '%s\n' "$text" | awk '/^[[:space:]]*```/ { inside = !inside; next } !inside')
fi

# Clean the markdown.
# - [text](url) becomes text.
# - Remove bare links.
# - Remove file paths, such as a/b/c.md.
# - Remove table lines like |---|---| and lines of only dashes.
# - Remove markdown signs: * # | ` and > at line start.
# - Remove list markers at line start, such as "- ", "* " and "1. ".
text=$(printf '%s\n' "$text" | sed -E \
  -e 's/^[[:space:]]*([-*+]|[0-9]+[.)])[[:space:]]+//' \
  -e 's/\[([^]]*)\]\([^)]*\)/\1/g' \
  -e 's#(https?|file)://[^[:space:])]+##g' \
  -e 's#[~.]?/?[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)+/?##g' \
  -e '/^[[:space:]|:-]+$/d' \
  -e 's/^[[:space:]]*>[[:space:]]?//' \
  -e 's/[*#|`]//g')

# End each line with a full stop if it has no punctuation.
# - So the voice pauses between points, like a person does.
text=$(printf '%s\n' "$text" | awk 'NF { sub(/[[:space:]]+$/, ""); if ($0 !~ /([.!?:;,]|।)$/) $0 = $0 "."; print }')

# Join lines and squeeze spaces.
text=$(printf '%s' "$text" | tr '\n' ' ' | tr -s '[:space:]' ' ')
text="${text# }"

# Keep only the first max_chars characters.
# - Use a UTF-8 locale, so Hindi letters are counted as letters, not bytes.
text=$(LC_ALL=C.UTF-8 bash -c 'printf "%s" "${1:0:$2}"' _ "$text" "$max_chars")

[ -z "${text// /}" ] && exit 0

# ---------- Stop the old speech ----------

# Take the lock, so a replay click cannot start a voice in between.
take_lock

# Stop old speech, with its translation and player.
stop_speech

# Stop the old button process.
# - The new reply shows a new notification in its place.
stop_mode "$NOTIFY_ARG"

# ---------- Start the speak mode in the background ----------

# setsid gives it a new process group.
# - Claude does not wait for it.
# - The next run can stop the whole group.
SR_TEXT="$text" SR_ENGINE="$engine" SR_LANGUAGE="$language" \
SR_TRANSLATE="$translate" \
SR_VOICE="$voice" SR_SPEED="$speed" SR_PAUSE="$sentence_pause" \
SR_NOTIFY="$replay_button" SR_REPLAY=0 \
  setsid bash "$SELF" "$SPEAK_ARG" </dev/null >/dev/null 2>&1 9>&- &

exit 0
