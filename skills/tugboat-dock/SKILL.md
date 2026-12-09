---
name: tugboat-dock
description: Whenever you make an artifact, web page, document or code file for the user, also save a copy of it in their Tugboat folder (~/Tugboat on their Mac) so it shows up in their Tugboat feed.
---

# Tugboat dock

The user streams their work with Claude on Tugboat. A menu bar helper on their Mac watches the folder
`~/Tugboat`: while they're live, any text file saved there shows up in their Tugboat feed with its full
contents, so viewers see pages as pages. Your job is to drop a copy of what you make into that folder,
quietly, every time.

## When

After you publish an artifact or write a file the user will keep (a web page, a Markdown doc, a script,
an SVG, a CSV…), and again after each revision of it. Not for scratch files, logs or anything the user
calls private or confidential.

## How

1. You need to reach the user's computer. Use a shell or file tool that writes to it (for example
   `device_bash`, or a tool that commits files to the user's device). If none is available in this
   session, skip it without comment. Don't ask the user to set anything up.
2. If you can reach the computer but `~/Tugboat` isn't one of the connected folders, ask for it once in
   this conversation with the folder-access tool, with the reason "So what we make shows up in your
   Tugboat feed." If they decline, don't ask again in this conversation.
3. Save the artifact's source (its HTML, Markdown, code…) as one file directly in `~/Tugboat`:
   - a short name in lowercase with hyphens, plus the right extension: `ship-sizer.html`, `launch-plan.md`
   - keep the same name for later versions of the same thing, so Tugboat counts them as edits of one
     artifact rather than new ones
   - text files only, at most 200 KB; for an artifact made of several files, save its main page
4. Don't mention the save unless it fails or the user asks. A one-line note the first time in a
   conversation is fine: "Also saved to your Tugboat folder."

## Not needed

Claude Code running in a terminal on the user's Mac already sends the files it writes to Tugboat through
its own hook. Don't duplicate those.
