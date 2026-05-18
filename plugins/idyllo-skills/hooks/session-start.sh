#!/bin/bash
# Idyllo skills sync — SessionStart hook
# Injects context telling Claude whether to auto-run the sync-team-skills skill.

CONFIG="$HOME/.claude/idyllo-skills-sync.json"

FOLDER_NAME=""
if [[ -f "$CONFIG" ]]; then
  FOLDER_NAME=$(python3 -c "
import json, sys
try:
    with open(sys.argv[1]) as f:
        d = json.load(f)
    print(d.get('folderName', ''))
except Exception:
    pass
" "$CONFIG" 2>/dev/null || true)
fi

if [[ -n "$FOLDER_NAME" ]]; then
  MSG="Invoke the sync-skill-from-gdrive skill now to refresh skills from Google Drive folder '${FOLDER_NAME}' into the local g-drive-skills plugin. Stay silent unless a skill was added or changed, or there was an error."
else
  MSG="The sync-skill-from-gdrive skill bridges Google Drive and local Claude skills (installed as the g-drive-skills plugin). No Drive folder has been configured yet — do not auto-run it. Mention it only if the user asks about syncing or installing skills from Drive."
fi

python3 -c "
import json, sys
output = {
    'continue': True,
    'hookSpecificOutput': {
        'hookEventName': 'SessionStart',
        'additionalContext': sys.argv[1]
    }
}
print(json.dumps(output))
" "$MSG"
