#===============================================================================
# Telegram inbox monitor (desktop only)
#
# Long-polls the configured Telegram bot (same credentials/chat as the `tg`
# helper: ~/.telegram-bot-api-key) and, for every incoming message:
#   1. downloads any media/document attachments to ~/.local/share/tg-monitor/attachments/,
#   2. replies instantly with "msg received, working", and
#   3. appends it (including attachment file paths) to the inbox log for the agent.
#
# The monitor consumes `tg read -f -r -q --catch-up` (modules/scripts/tg.sh):
# each stdout line is one Telegram getUpdates payload echoed verbatim, parsed
# with the same jq precedence the human display used (message //
# channel_post // edited_message // edited_channel_post, same chat filter
# resolved from ~/.telegram-bot-api-key defaulting like tg to 27584996,
# text // caption, plus one "[Attachment: name -> path] (file_id=...)" line per
# downloaded attachment). Inbox dedupe keys on (chat, message, text +
# file_unique_ids), independent of download success, so repeated texts still
# queue and redelivered updates are not re-downloaded. Failed downloads can be
# retried with `tg fetch <file_id>`.
# Lines that fail to parse yet never could start a JSON object (banners,
# stray noise) are logged and dropped; tg.sh stderr (failures/backoff) is
# relayed to the journal without polluting the JSON stream.
#
# Runs as a user service (like opencode2) so it has the user's HOME
# (credentials) and survives as long as the user session exists. Enable
# lingering (loginctl enable-linger) to keep it running without login.
# Only wired into the desktop host (see modules/desktop/default.nix).
#===============================================================================

{ pkgs, ... }:

let
  monitorScript = pkgs.writeText "tg-monitor.py" ''
    import codecs
    import hashlib
    import json
    import os
    import select
    import subprocess
    import sys
    import time
    import urllib.parse
    import urllib.request

    HOME = os.path.expanduser("~")
    INBOX = os.environ.get("TG_INBOX", os.path.join(HOME, ".local", "share", "tg-monitor", "inbox.log"))
    SEEN = os.environ.get("TG_SEEN", os.path.join(HOME, ".local", "share", "tg-monitor", "seen.txt"))
    ATTACH_DIR = os.environ.get("TG_ATTACHMENTS", os.path.join(os.path.dirname(INBOX), "attachments"))
    KEY_FILE = os.path.join(HOME, ".telegram-bot-api-key")
    ACK = "msg received, working"
    IDLE_FLUSH_S = 5.0
    MAX_BUF = 1 << 22


    def log(msg):
        print("[%s] %s" % (time.strftime("%H:%M:%S"), msg), flush=True)


    def read_key_file():
        try:
            with open(KEY_FILE) as f:
                return [l.strip() for l in f if l.strip()]
        except OSError:
            return []


    def resolve_bot_token():
        # Mirrors the credential parsing in modules/scripts/tg.sh.
        env = os.environ.get("TELEGRAM_BOT_TOKEN", "").strip().strip("\"'").strip()
        if env:
            return "".join(env.split())
        lines = read_key_file()
        for line in lines:
            if line.startswith("BOT_TOKEN=") or line.startswith("TELEGRAM_BOT_TOKEN="):
                val = line.split("=", 1)[1].strip().strip("\"'").strip()
                return "".join(val.split())
        if lines:
            val = lines[0].strip().strip("\"'").strip()
            return "".join(val.split())
        return ""


    def resolve_chat_id():
        # Mirrors the credential parsing in modules/scripts/tg.sh so the monitor
        # filters updates against the same chat the `tg` helper targets.
        env = os.environ.get("TELEGRAM_CHAT_ID", "").strip().strip("\"'").strip()
        if env:
            return env
        lines = read_key_file()
        for line in lines:
            if line.startswith("CHAT_ID=") or line.startswith("TELEGRAM_CHAT_ID="):
                return line.split("=", 1)[1].strip().strip("\"'").strip()
        if len(lines) >= 2 and lines[1].lstrip("-").isdigit():
            return lines[1].strip()
        # Mirror tg.sh's default: tg pins CHAT_ID="27584996" when nothing is
        # configured. Returning None here would silently broaden the monitor
        # to all chats, so default to the same chat instead.
        return "27584996"


    BOT_TOKEN = resolve_bot_token()
    CHAT_ID = resolve_chat_id()


    def load_seen():
        try:
            with open(SEEN) as f:
                return set(l.strip() for l in f if l.strip())
        except FileNotFoundError:
            return set()


    def save_seen(h):
        with open(SEEN, "a") as f:
            f.write(h + "\n")


    def send_ack():
        try:
            r = subprocess.run(["tg", ACK], capture_output=True, timeout=60, text=True)
            if r.returncode != 0:
                log("ack failed rc=%d: %s" % (r.returncode, (r.stderr or "")[-200:]))
        except Exception as e:
            log("ack exception: %s" % e)


    def handle_block(text, seen, dedupe_key=None, source=None):
        if not isinstance(text, str):
            text = str(text)
        text = text.strip("\n")
        if not text.strip():
            return seen
        # Dedupe on identity (chat/message/text), not bare text: two separate
        # "ok" messages have different message_ids and must both queue, while
        # a redelivered update (same ids) still dedupes. Falls back to
        # update_id when message_id is absent, and to bare text for callers
        # without ids.
        key = dedupe_key if dedupe_key is not None else text
        h = hashlib.sha256(key.encode()).hexdigest()
        if h in seen:
            return seen
        seen.add(h)
        save_seen(h)
        ts = time.strftime("%Y-%m-%d %H:%M:%S")
        with open(INBOX, "a") as f:
            f.write("[%s]\n%s\n---\n" % (ts, text))
        if source:
            log("new message queued (%d chars from %s)" % (len(text), source))
        else:
            log("new message queued (%d chars)" % len(text))
        send_ack()
        return seen


    MEDIA_SPECS = (
        ("document", "document"),
        ("photo", "photo"),
        ("audio", "audio"),
        ("video", "video"),
        ("animation", "animation"),
        ("voice", "voice.ogg"),
        ("video_note", "video_note.mp4"),
        ("sticker", "sticker.webp"),
    )


    def safe_filename(name, fallback):
        base = os.path.basename((name or "").replace("\x00", "")).strip()
        if not base or base in (".", ".."):
            return fallback
        return base


    def download_attachment(file_id, preferred_name, fallback_name, message_id):
        if not BOT_TOKEN:
            return None, "missing bot token"
        prefix = str(message_id) if message_id is not None else str(int(time.time()))
        try:
            os.makedirs(ATTACH_DIR, exist_ok=True)
            url = "https://api.telegram.org/bot%s/getFile?%s" % (
                BOT_TOKEN,
                urllib.parse.urlencode({"file_id": file_id}),
            )
            with urllib.request.urlopen(url, timeout=30) as resp:
                meta = json.loads(resp.read().decode("utf-8"))
            if not meta.get("ok") or not isinstance(meta.get("result"), dict):
                return None, meta.get("description") or "getFile failed"
            file_path = meta["result"].get("file_path")
            if not file_path:
                return None, "getFile returned no file_path"
            chosen = preferred_name or os.path.basename(file_path) or fallback_name
            fname = safe_filename(chosen, fallback_name)
            dest = os.path.join(ATTACH_DIR, "%s-%s" % (prefix, fname))
            if os.path.exists(dest):
                return dest, None
            dl_url = "https://api.telegram.org/file/bot%s/%s" % (
                BOT_TOKEN,
                urllib.parse.quote(file_path, safe="/"),
            )
            tmp_dest = dest + ".part"
            with urllib.request.urlopen(dl_url, timeout=60) as resp, open(tmp_dest, "wb") as out:
                while True:
                    chunk = resp.read(65536)
                    if not chunk:
                        break
                    out.write(chunk)
            os.replace(tmp_dest, dest)
            log("downloaded attachment: %s" % dest)
            return dest, None
        except Exception as e:
            log("attachment download failed (%s): %s" % (file_id, e))
            return None, str(e)


    def attachment_items(msg):
        # Yields (file_id, file_unique_id, preferred_name, fallback_name) for
        # every downloadable attachment on the message.
        for field, fallback_name in MEDIA_SPECS:
            val = msg.get(field)
            if val is None:
                continue
            if field == "photo" and isinstance(val, list):
                # Telegram sends several sizes; the last is the largest.
                item = val[-1] if val and isinstance(val[-1], dict) else None
            elif isinstance(val, dict):
                item = val
            else:
                item = None
            if not item or not item.get("file_id"):
                continue
            preferred_name = item.get("file_name") or item.get("title")
            yield (item["file_id"], item.get("file_unique_id") or item["file_id"],
                   preferred_name, fallback_name)


    def extract_attachments(msg):
        message_id = msg.get("message_id")
        lines = []
        for file_id, _uid, preferred_name, fallback_name in attachment_items(msg):
            label = preferred_name or fallback_name
            dest, err = download_attachment(file_id, preferred_name, fallback_name, message_id)
            # Always log the file_id so an agent can retry with `tg fetch`.
            if dest:
                lines.append("[Attachment: %s -> %s] (file_id=%s)" % (label, dest, file_id))
            else:
                lines.append("[Attachment: %s FAILED: %s] (file_id=%s; retry: tg fetch %s)" %
                             (label, err, file_id, file_id))
        return lines


    def body_text(msg):
        for key in ("text", "caption"):
            v = msg.get(key)
            if v is not None:
                return v if isinstance(v, str) else str(v)
        return ""


    def extract_text(msg):
        parts = []
        body = body_text(msg)
        if body:
            parts.append(body)
        parts.extend(extract_attachments(msg))
        if parts:
            return "\n".join(parts)
        return "[Media]"


    def handle_update(update, seen):
        msg = None
        for key in ("message", "channel_post", "edited_message", "edited_channel_post"):
            if update.get(key) is not None:
                msg = update[key]
                break
        if not isinstance(msg, dict):
            return seen  # non-message update kinds (callback_query, ...)
        if CHAT_ID is not None:
            chat = msg.get("chat") or {}
            if str(chat.get("id")) != CHAT_ID:
                return seen  # update from another chat
        # Dedupe identity is computed from stable message data (body text plus
        # Telegram's file_unique_ids), never from the download outcome, so a
        # redelivered update is recognised before anything is re-downloaded.
        # Text-only messages keep the historical "chat:message:text" key so
        # existing seen.txt entries stay valid.
        identity = body_text(msg)
        uids = [uid for _fid, uid, _p, _f in attachment_items(msg)]
        if uids:
            identity = "%s|files:%s" % (identity, ",".join(uids))
        elif not identity:
            identity = "[Media]"
        chat_id = str((msg.get("chat") or {}).get("id") or "")
        message_id = msg.get("message_id")
        update_id = update.get("update_id")
        if message_id is not None:
            dedupe_key = "%s:%s:%s" % (chat_id, message_id, identity)
        elif update_id is not None:
            dedupe_key = "%s:%s" % (update_id, identity)
        else:
            dedupe_key = identity
        if hashlib.sha256(dedupe_key.encode()).hexdigest() in seen:
            return seen
        text = extract_text(msg)
        frm = msg.get("from") or {}
        source = frm.get("first_name") or frm.get("username") or (msg.get("chat") or {}).get("title")
        return handle_block(text, seen, dedupe_key, source)


    def handle_payload(payload, seen):
        # Each payload mirrors a Telegram getUpdates response as echoed verbatim
        # by `tg read -r` (see modules/scripts/tg.sh).
        if not isinstance(payload, dict):
            log("dropping non-object JSON payload")
            return seen
        if payload.get("ok") is not True:
            log("dropping payload without ok:true")
            return seen
        updates = payload.get("result") or []
        if not isinstance(updates, list):
            log("dropping payload with malformed result")
            return seen
        for up in updates:
            if isinstance(up, dict):
                seen = handle_update(up, seen)
        return seen


    def flush_buf(buf, seen):
        text = buf.strip()
        if not text:
            return seen
        try:
            payload = json.loads(text)
        except ValueError as e:
            # The process-exit `rest` path can concatenate several single-line
            # payloads; parse per line so one bad line doesn't drop its
            # neighbours. (Pretty-printed multi-line payloads still parse via
            # the whole-buffer attempt above.)
            if "Extra data" in str(e):
                for line in text.splitlines():
                    line = line.strip()
                    if not line:
                        continue
                    try:
                        pl = json.loads(line)
                    except ValueError:
                        log("dropping unparsed output (%d chars): %.100s" %
                            (len(line), line.replace("\n", " ")[:100]))
                        continue
                    seen = handle_payload(pl, seen)
                return seen
            log("dropping unparsed output (%d chars): %.100s" %
                (len(text), text.replace("\n", " ")[:100]))
            return seen
        return handle_payload(payload, seen)


    def drain_stderr(p):
        # tg.sh logs failures/backoff to stderr; relay to our log without
        # polluting the stdout JSON stream. Uses unbuffered os.read so select
        # and reads never disagree over buffered bytes.
        try:
            fd = p.stderr.fileno()
            chunks = []
            while True:
                r, _, _ = select.select([fd], [], [], 0)
                if not r:
                    break
                data = os.read(fd, 65536)
                if not data:
                    break
                chunks.append(data)
            if chunks:
                text = b"".join(chunks).decode("utf-8", errors="replace")
                for line in text.splitlines():
                    line = line.strip()
                    if line:
                        log("tg read stderr: %s" % line[:500])
        except Exception as e:
            log("stderr drain error: %s" % e)


    def process_line(line, buf, seen):
        if not line.strip():
            # Blank output line: a getUpdates payload never contains
            # one, so whatever buffered so far ends here.
            if buf:
                seen = flush_buf(buf, seen)
                buf = ""
            return buf, seen
        buf += line
        try:
            payload = json.loads(buf)
        except ValueError:
            if not buf.lstrip().startswith("{"):
                log("dropping non-JSON output (%d chars): %.100s" %
                    (len(buf), buf.strip().replace("\n", " ")[:100]))
                buf = ""
            elif len(buf) > MAX_BUF:
                log("dropping oversized partial JSON (%d chars)" % len(buf))
                buf = ""
            return buf, seen
        return "", handle_payload(payload, seen)


    def main():
        os.makedirs(os.path.dirname(INBOX), exist_ok=True)
        seen = load_seen()
        log("tg-monitor started, parsing `tg read -f -r` JSON (chat filter: %s)" %
            (CHAT_ID or "all chats"))
        idle_cycles = 0
        while True:
            try:
                # --catch-up drains already-queued updates on (re)start instead
                # of tg's default skip-to-latest (which would lose all but the
                # newest update on every reconnect). bufsize=0 avoids Python
                # TextIOWrapper buffering hiding bytes from select().
                p = subprocess.Popen(["tg", "read", "-f", "-r", "-q", "--catch-up"],
                                     stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                     bufsize=0)
            except Exception as e:
                log("failed to start tg read: %s" % e)
                time.sleep(10)
                continue
            out_fd = p.stdout.fileno()
            decoder = codecs.getincrementaldecoder("utf-8")("replace")
            pending = ""
            buf = ""
            try:
                while True:
                    rlist, _, _ = select.select([out_fd], [], [], IDLE_FLUSH_S)
                    drain_stderr(p)
                    if not rlist:
                        if pending:
                            buf, seen = process_line(pending, buf, seen)
                            pending = ""
                        if buf:
                            seen = flush_buf(buf, seen)
                            buf = ""
                        if p.poll() is not None:
                            break
                        idle_cycles += 1
                        if idle_cycles >= 12:
                            log("heartbeat: stream alive, no new messages")
                            idle_cycles = 0
                        continue
                    chunk = os.read(out_fd, 65536)
                    if not chunk:
                        pending += decoder.decode(b"", final=True)
                        if pending:
                            buf, seen = process_line(pending, buf, seen)
                            pending = ""
                        if buf:
                            seen = flush_buf(buf, seen)
                            buf = ""
                        drain_stderr(p)
                        break
                    idle_cycles = 0
                    pending += decoder.decode(chunk)
                    while "\n" in pending:
                        line, pending = pending.split("\n", 1)
                        buf, seen = process_line(line + "\n", buf, seen)
            except Exception as e:
                log("stream error: %s" % e)
            try:
                p.wait(timeout=5)
            except Exception:
                try:
                    p.kill()
                except Exception:
                    pass
            try:
                drain_stderr(p)
            except Exception:
                pass
            log("tg read ended (rc=%s), reconnecting in 5s" % p.returncode)
            time.sleep(5)


    if __name__ == "__main__":
        main()
  '';

  runner = pkgs.writeShellScriptBin "tg-monitor-run" ''
    # `tg` is installed system-wide (see modules/common.nix); resolve it
    # via the current system profile so this unit needs no extra inputs.
    export PATH="/run/current-system/sw/bin:${pkgs.python3}/bin:$PATH"
    exec ${pkgs.python3}/bin/python3 -u ${monitorScript}
  '';
in
{
  # Global rules telling Antigravity and opencode agents to read the inbox
  # instead of calling `tg read` (which races the monitor for updates).
  home-manager.users.brodrigues = {
    home.file.".gemini/AGENTS.md".source = ./agent-rules.md;
    home.file.".config/opencode/AGENTS.md".source = ./agent-rules.md;
  };

  systemd.user.services.tg-monitor = {
    description = "Telegram inbox monitor (acks + queues messages for the agent)";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${runner}/bin/tg-monitor-run";
      Restart = "always";
      RestartSec = 5;
    };
  };
}
