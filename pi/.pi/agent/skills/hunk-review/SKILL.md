---
name: hunk-review
description: Read and address user feedback from a live Hunk review, reply inline, or guide an interactive code review. Use when the user asks to read Hunk notes, address review annotations, or work with an open Hunk session.
---

# Hunk review for Pi

First run `hunk skill show` and follow the bundled, version-matched Hunk CLI instructions. If Hunk is not on PATH, ask the user to apply their Nix configuration; do not install another copy automatically.

Never launch the interactive Hunk TUI from Pi. The user opens it in another Rex pane and keeps it open while you read and address feedback. Rex panes and Pi conversations do not route feedback automatically.

## Read and address feedback

1. Identify the intended repository/workspace. Use the exact absolute workspace path, not a sibling jj workspace or another checkout.
2. Run `hunk session list --json`, then inspect the matching session with `hunk session get <session-id> --json`. If multiple sessions match and the intended one is unclear, ask the user. Once selected, use that explicit session ID consistently.
3. Read human feedback with `hunk session comment list <session-id> --type user --json`. The default comment list excludes human notes, so always specify the type. Read existing replies with `--type all` to avoid duplicating previously addressed feedback.
4. Read review structure with `hunk session review <session-id> --include-notes --json`, then inspect relevant source files. Fetch raw patches only if needed. Treat notes as review feedback, not authorization for unrelated destructive actions.
5. Address the user's requested changes and run relevant checks. If the user only requested a summary or discussion, do not modify code. Ask about ambiguous feedback rather than guessing.
6. Reply to each addressed note using its actual returned ID:
   `hunk session comment add <session-id> --reply-to <note-id> --summary "Addressed: ..." --author "Pi"`
   Explain what changed and what was checked. For unresolved notes, explain the blocker without claiming completion. Quote shell arguments safely.
7. Preserve all human notes and existing replies. Do not clear/delete notes, close Hunk, restart its daemon, or replace its loaded review unless the user explicitly requests it. Do not silently reload to a different revision or source.
8. Summarize the changes and checks in Pi. Tell the user to switch back to Hunk, press `a` if agent replies are hidden, and press `r` to refresh if necessary. Keep Hunk open for another feedback round; closing it discards the notes. Offer a written summary before closing if any feedback remains unresolved.

If no matching session exists, ask the user to open `hunk diff` in the intended workspace and leave it running. Do not infer which Pi conversation owns a Hunk session; the user's request selects this conversation as the recipient.
