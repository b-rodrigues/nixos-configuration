# Global agent rules

<!-- Managed by nixos-configuration (modules/desktop/agent-rules.md), linked to
     ~/.gemini/AGENTS.md (Antigravity) and ~/.config/opencode/AGENTS.md (opencode).
     Edit the repo file, not the symlink. -->

## Telegram: messages and files from the user

The `tg-monitor` systemd user service is the **only** reader of the Telegram bot.
It acknowledges each message, downloads attachments, and appends everything to
an inbox file.

- **Never run `tg read`** (any form, especially `tg read -f`), and never stop,
  mask, or restart `tg-monitor`. Telegram allows a single update consumer:
  `tg read` will show nothing (the monitor already consumed the updates) or
  break the monitor with 409 conflicts.
- **Read messages from** `~/.local/share/tg-monitor/inbox.log`. Entries are
  appended in order, each as `[YYYY-MM-DD HH:MM:SS]`, the message body, then
  `---`. Use `tail -n 40` to see recent ones; to wait for a new message, poll the
  file (or `tail -n 0 -F`) instead of calling Telegram.
- **Attachments** are already downloaded. The entry contains a line like
  `[Attachment: name.zip -> /home/brodrigues/.local/share/tg-monitor/attachments/391-name.zip] (file_id=...)`.
  Use that path directly. When the user says "get the file I sent", take the
  most recent attachment line in the inbox.
- **If an attachment line says `FAILED`**, retry with `tg fetch <file_id>`
  (`-q` prints only the saved path; `-o DIR` chooses where). Telegram bots
  cannot download files larger than 20 MB; if that is the error, tell the user
  to send it another way.
- Sending is fine: use `tg "message"`, `tg -f FILE`, `tg -p IMAGE`.
- If the inbox has not changed after a message the user says they sent, check
  `systemctl --user status tg-monitor` and report the problem to the user
  rather than working around it.
