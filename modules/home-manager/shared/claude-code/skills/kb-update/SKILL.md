---
name: kb-update
description: Record durable knowledge from the current session into the central knowledge base at ~/KB (topic folders with an index). Use when the KB checkpoint hook asks for it, when the user says "update the KB" or "write this down", or before ending a session that produced decisions, system state, or lessons worth keeping.
---

# Update the central knowledge base

`~/KB` is the user's cross-session, cross-project knowledge base. Write there whatever a future session, started from any directory, would need to pick up the work or avoid repeating a mistake. Per-project auto-memory stays as it is. The KB is the portable copy.

## What qualifies

Record:
- Current state of ongoing work: what is done, what is next, open decisions.
- Facts about systems that were verified, not guessed: hosts, IPs, paths, IDs, versions, layouts, who consumes what.
- Decisions and their reasons.
- Lessons and gotchas that cost time, written as "do X, not Y, because Z".
- Pointers to where things live: repos, plan files, dashboards.

Leave out:
- Secrets, credentials, tokens, private keys, or values filtered from command output.
- Anything already recorded in a repository, where the KB should link to it instead.
- Conversation narrative, transient debugging steps, and speculation.
- Personal data beyond what the user asked to keep.

If nothing since the last checkpoint qualifies, write nothing and reply with the single line `KB: nothing new.`

## Layout

```
~/KB/
  README.md            index: one line per topic folder
  <Topic>/             one folder per subject (e.g. NAS/, Kubernetes/, Nix/)
    README.md          index of the folder: one table row per file
    status.md          current state, next steps, open items (for ongoing work)
    <subject>-notes.md lessons and reference material
    scripts/           reusable, read-only helpers only (no one-off scripts)
```

Folder names are short nouns in TitleCase. File names are lowercase-kebab.

## Procedure

1. Read `~/KB/README.md` and the README of the topic folder that fits. Create a folder only when no existing topic fits.
2. Read the target file before you change it. Update in place: replace stale facts and do not append contradictions. Prefer editing an existing file over creating a new one.
3. On a status page, set `Last updated YYYY-MM-DD`. Move finished items out of "Next" and "Open" and drop history that no longer helps.
4. Keep both indexes in sync: the topic README for new or removed files, and `~/KB/README.md` for new or removed folders.
5. Verify anything you state as fact against what happened in the session. If something is unverified, mark it as unverified.
6. Report in one or two lines which files changed. Do not repeat their content in chat.

## Style

Match the existing KB: concise, technical, tables where there is real structure. No emoji. Use absolute dates, never "yesterday". Use full paths. Each file must make sense on its own, without the conversation that produced it.
