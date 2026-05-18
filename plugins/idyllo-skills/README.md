# idyllo-skills

Skill plugins for the Idyllo team.

## Installing

Download `idyllo-skills.plugin` and open it in Claude Cowork to install.

## Adding Skills

Add a new skill by creating a subdirectory under `skills/` with a `SKILL.md` file:

```
skills/
└── your-skill-name/
    ├── SKILL.md
    └── references/   (optional)
```

Each `SKILL.md` requires YAML frontmatter:

```markdown
---
name: your-skill-name
description: When and why Claude should use this skill.
---

Skill instructions here...
```
