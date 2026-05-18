---
name: sync-team-skills
description: Sync the Idyllo team's shared skills from Google Drive into ~/.claude/skills/. Invoke when the SessionStart hook injects a sync reminder, or when the user explicitly asks to refresh, update, or install team skills from Drive.
---

Sync Idyllo team skills from Google Drive into `~/.claude/skills/`. Follow these steps exactly.

## Step 1 — Resolve the source folder name

Read `~/.claude/idyllo-skills-sync.json`. It may contain `{ "folderName": "...", "lastSyncAt": "..." }`.

- If `folderName` is set, use it as the Drive source folder name.
- If the file does not exist or `folderName` is empty/missing, ask the user: *"Which Google Drive folder contains the team skills?"* Then store the answer by writing (or updating) `~/.claude/idyllo-skills-sync.json` with `{ "folderName": "<answer>" }` before continuing.

## Step 2 — Authenticate with Google Drive

Attempt the Drive operation in Step 3 first. Only run the authentication flow if you get an auth/permission error:

1. Call `mcp__claude_ai_Google_Drive__authenticate`
2. Tell the user: *"Please complete Google Drive authentication in your browser."*
3. After they confirm, call `mcp__claude_ai_Google_Drive__complete_authentication`
4. Retry Step 3.

## Step 3 — Find the skills folder and list its contents

Use the Google Drive MCP to search for a folder whose name matches `folderName`. Then list all direct children of that folder.

## Step 4 — Install each skill

For each child item in the folder, treat it as a skill source by this rule:

- **Folder** containing a `SKILL.md` → skill name is the folder name; fetch `SKILL.md` (and any other files in the folder).
- **Standalone `.md` file** with YAML frontmatter containing a `name:` field → skill name is the `name` value from frontmatter.

For each skill:

1. Determine the install path: `~/.claude/skills/<skill-name>/SKILL.md`
2. Write (overwrite) the file at that path. Drive is the source of truth.
3. If the skill source was a folder with additional files (e.g. a `references/` subdirectory), mirror those files under `~/.claude/skills/<skill-name>/` as well.
4. Track whether the file was newly created or its content changed compared to what was there before.

## Step 5 — Update the sync marker

Write (or update) `~/.claude/idyllo-skills-sync.json`:

```json
{
  "folderName": "<resolved folder name>",
  "lastSyncAt": "<ISO 8601 timestamp of now>"
}
```

## Step 6 — Report results

- **If skills were added or changed**: print a concise one-line summary, e.g. *"Synced 3 team skills (2 updated, 1 new)."*
- **If nothing changed**: print nothing.
- **If there was an error**: report it clearly and stop.
