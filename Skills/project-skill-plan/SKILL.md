---
name: project-skill-plan
description: |
  Creates comprehensive skill documentation for any software project. Triggers when the user
  mentions: create project skill, skill plan, document this project as a skill, create skills
  for this project, study this project, project-skill-plan, turn this codebase into skills,
  or asks to turn a codebase into skill documentation. Use this whenever the user wants to
  create a new skill package for a project — especially when they point at a project directory
  and want full documentation coverage with reference files, changelog, and timelog.
---

# Project Skill Plan — Turn Any Codebase Into Skill Documentation

## Overview

This skill guides you through creating a comprehensive skill documentation package for any software project. The process produces:

- **Main SKILL.md** — Project overview, tech stack, architecture, key patterns, and links to references
- **Reference files** (`references/XX-topic-name.md`) — Deep-dive documentation for each domain area
- **Changelog skill** (`{name}-changelog/SKILL.md`) — Tracks code changes and skill updates
- **Timelog skill** (`{name}-timelog/SKILL.md`) — Chronological record of all changes
- **Symlinks** in `~/.claude/skills/` — Makes all skills available to Claude

**Key principle:** Plan first, present for user approval, execute only after approval. Never write files before the user has reviewed and approved the plan.

**Writing standard:** Follow the `skill-creator` skill's conventions when writing all SKILL.md files. Specifically:
- **Pushy descriptions** — Descriptions should be slightly aggressive about triggering. Include not just what the skill does, but specific contexts, project paths, keywords, aliases, and product names. Err on the side of over-triggering rather than under-triggering.
- **Progressive disclosure** — Keep SKILL.md under 500 lines. Offload deep domain content into `references/` files. The main SKILL.md is always loaded; references are loaded on demand.
- **Explain the why** — Prefer explaining reasoning over rigid MUST/NEVER directives. Help the model understand intent so it can adapt to novel situations.
- **Imperative form** — Use imperative voice in instructions ("Read the config file", not "You should read the config file").

---

## Phase 1 — Project Discovery

Deeply explore the target codebase before planning anything. The goal is to build a comprehensive mental model of the project.

### 1.1 Identify the Project

Ask the user (or infer from context):
- **Project root path** — The absolute path to the project directory
- **Skill name** — kebab-case name for the skill (e.g., `my-backend-api`). Default: directory name in kebab-case

### 1.2 Entry Points & Configuration

- Read the main entry point file (`main.dart`, `index.ts`, `main.go`, `App.tsx`, `main.py`, etc.)
- Read configuration files (`pubspec.yaml`, `package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`, etc.)
- Identify the framework, language, and major dependencies
- Read any app-level configuration, environment setup, or initialization code

### 1.3 Architecture & Patterns

- **Routing/Navigation:** How does the app handle routing? (file-based, declarative, code-generated)
- **State Management:** What pattern is used? (Redux, Riverpod, BLoC, Context, Vuex, etc.)
- **Dependency Injection:** Is there a DI system? How are services provided?
- **Data Flow:** Trace a request/action end-to-end (UI -> business logic -> data layer -> response)
- **Folder Structure:** Map the top-level directory layout and what each directory contains

### 1.4 Core Domain Areas

- Identify distinct feature modules or domain areas
- For each area, note:
  - Key source files and directories
  - Public API / interfaces / exports
  - Important models, types, enums
  - How it connects to other areas

### 1.5 Shared Code & Utilities

- Map shared/common packages, libraries, or modules
- Identify base classes, protocols, interfaces, mixins, or traits
- Note utility functions, helpers, constants, and configuration values
- Identify any code generation patterns (build_runner, protobuf, OpenAPI, etc.)

### 1.6 Key Abstractions

- Document the most important abstractions (the ones a new developer must understand)
- Note design patterns in use (Repository, Factory, Observer, State Machine, etc.)
- Identify any custom frameworks or internal libraries

### 1.7 Record Your Findings

Keep structured notes as you explore. You will use these in Phase 2 to decide how to decompose the documentation. Focus on:
- What are the 5-10 most important concepts a developer needs to understand?
- What are the natural boundaries between subsystems?
- What would a new team member need to learn, in what order?

---

## Phase 2 — Domain Decomposition

Organize your findings from Phase 1 into logical reference file topics.

### 2.1 Group Into Domains

- Cluster related source files, features, and concepts into logical domains
- Each domain becomes a numbered reference file: `XX-topic-name.md`
- A domain should be cohesive — it covers one logical area of the system

### 2.2 Determine Reference File Count

- **Small projects** (< 20 source files): 3-5 reference files
- **Medium projects** (20-100 source files): 5-8 reference files
- **Large projects** (100+ source files): 8-12 reference files
- Each reference file should be **150-300 lines** — enough detail to be useful, not so much it becomes unwieldy

### 2.3 Number in Reading Order

Number references in the order a developer should read them:
1. Architecture / project structure (always first)
2. Core systems / foundational abstractions
3. Primary feature domains (most important first)
4. Secondary/supporting features
5. Utilities, tooling, testing (last)

### 2.4 Map Source Files to References

Create a mapping table:

```
| Source Area                    | Reference File              |
|-------------------------------|-----------------------------|
| lib/main.dart, lib/routing/   | 01-app-architecture.md      |
| lib/services/, lib/models/    | 02-core-services.md         |
| lib/features/auth/            | 03-authentication.md        |
| ...                           | ...                         |
```

This mapping will be used in the changelog skill to know which reference files to update when source code changes.

---

## Phase 3 — Plan & Present

Write a structured plan and present it to the user for approval. **Do not write any files until the user approves.**

### 3.1 Prepare the Plan

Present the following to the user:

**1. Output directory structure:**
```
/Users/home/Documents/Ai/Skills/
├── {skill-name}/
│   ├── SKILL.md
│   └── references/
│       ├── 01-topic.md
│       ├── 02-topic.md
│       └── ...
├── {skill-name}-changelog/
│   └── SKILL.md
└── {skill-name}-timelog/
    └── SKILL.md
```

**2. Main SKILL.md outline:**
- What sections it will contain
- Key information in each section
- Which reference files it will link to

**3. Reference files list:**
- File name, topic, and what source areas it covers
- Estimated line count per file

**4. Companion skills:**
- Changelog skill — what it tracks and how
- Timelog skill — event types and format

**5. Symlinks to create:**
- `~/.claude/skills/{skill-name}` -> source
- `~/.claude/skills/{skill-name}-changelog` -> source
- `~/.claude/skills/{skill-name}-timelog` -> source

### 3.2 Wait for Approval

Present the plan and explicitly ask: "Does this plan look good? Should I proceed, or would you like changes?"

**Never skip this step.** The user may want to:
- Add or remove reference file topics
- Change the skill name
- Adjust the scope or depth
- Merge or split domains differently

---

## Phase 4 — Execute

After the user approves the plan, create all files. Follow the `skill-creator` skill's writing patterns throughout this phase — see the "Writing standard" notes in the Overview section above.

### 4.1 Create Directory Structure

```bash
mkdir -p /Users/home/Documents/Ai/Skills/{skill-name}/references
mkdir -p /Users/home/Documents/Ai/Skills/{skill-name}-changelog
mkdir -p /Users/home/Documents/Ai/Skills/{skill-name}-timelog
```

### 4.2 Write Main SKILL.md

Use the template from Section 7. Follow `skill-creator` conventions:
- Frontmatter with `name` and `description: |` (multi-line, with trigger words)
- **Description must be "pushy"** — include project path, project name, product names, feature keywords, common aliases, and phrases users might say. The description is the primary triggering mechanism; Claude tends to under-trigger, so cast a wide net.
- Keep the main SKILL.md under **500 lines** — offload detail into reference files
- Project overview and purpose
- Tech stack summary
- High-level architecture diagram (ASCII)
- Key patterns and conventions
- Reference file index with links and guidance on when to read each reference
- Quick-start section for common tasks

### 4.3 Write Reference Files

For each reference file (target **150-300 lines**, include a table of contents if over 300):
- Header with topic title
- Overview paragraph explaining the domain
- Detailed documentation from Phase 1 findings
- Key file paths with brief descriptions
- Code patterns and conventions specific to this domain
- Common tasks and how to accomplish them

### 4.4 Write Changelog Skill

Use the changelog template from Section 7. Include:
- Source-to-reference mapping table (from Phase 2.4)
- How to record changes
- How to trigger skill updates

### 4.5 Write Timelog Skill

Use the timelog template from Section 7. Include:
- Initial `SKILL_CREATED` entries for all files just created
- Timestamps should reflect actual creation time

### 4.6 Create Symlinks

```bash
ln -sf /Users/home/Documents/Ai/Skills/{skill-name} ~/.claude/skills/{skill-name}
ln -sf /Users/home/Documents/Ai/Skills/{skill-name}-changelog ~/.claude/skills/{skill-name}-changelog
ln -sf /Users/home/Documents/Ai/Skills/{skill-name}-timelog ~/.claude/skills/{skill-name}-timelog
```

---

## Phase 5 — Verify

Confirm everything was created correctly.

### 5.1 File Existence

- Verify main SKILL.md exists and is non-empty
- Verify all reference files exist and are non-empty
- Verify changelog and timelog SKILL.md files exist

### 5.2 Frontmatter Validation

For each SKILL.md, confirm:
- Starts with `---`
- Has `name:` field (kebab-case)
- Has `description: |` field (multi-line with trigger words)
- Ends with `---`

### 5.3 Symlinks

- Verify all three symlinks exist in `~/.claude/skills/`
- Verify they point to the correct source directories
- Verify the targets are accessible

### 5.4 Report Summary

Tell the user:
- Total files created (count)
- Total lines written (approximate)
- All symlinks created
- What trigger words will activate each skill
- Remind them the skills will be available in the next Claude session

### 5.5 Optional: Description Optimization

After the skill package is created and verified, offer to run the `skill-creator` skill's description optimization workflow. This uses automated eval queries to test whether the description triggers correctly across a range of realistic prompts and iteratively improves it.

This is optional — the manually-written descriptions from Phase 4 are usually good enough. Offer it as a follow-up: "Would you like me to optimize the skill descriptions for better triggering accuracy using the skill-creator?"

---

## Templates

### Main SKILL.md Template

```markdown
---
name: {skill-name}
description: |
  Triggers when working within {project-root-path}
  or when the user mentions: {trigger-word-1}, {trigger-word-2}, {trigger-word-3},
  {trigger-word-4}, or any work related to {project-description}. Use this skill
  whenever the user is working on {project-name} code, asking about {project-name}
  architecture, or needs context about how {project-name} works — even if they
  don't explicitly ask for the skill.
---

# {Project Title} — {Short Description}

## Project Overview

{1-2 paragraph description of what the project does and its purpose}

**Project Root:** `{project-root-path}`

## Tech Stack

- **Framework:** {framework}
- **Language:** {language}
- **State Management:** {state-management}
- **Key Libraries:** {libraries}

## High-Level Architecture

{ASCII diagram showing the main layers/components and how they connect}

## Key Patterns & Conventions

{Bullet list of the most important patterns, naming conventions, and rules}

## Reference Files

| # | Topic | Description |
|---|-------|-------------|
| 01 | [{topic}](references/01-{topic}.md) | {brief description} |
| 02 | [{topic}](references/02-{topic}.md) | {brief description} |
| ... | ... | ... |

## Quick Start

{Common tasks and how to accomplish them — the things a developer does most often}
```

### Reference File Template

```markdown
# {Topic Title}

## Overview

{1-2 paragraph overview of this domain area}

## Key Files

| File | Purpose |
|------|---------|
| `{path/to/file}` | {what it does} |
| `{path/to/file}` | {what it does} |

## Architecture & Patterns

{How this domain is structured, key abstractions, design patterns used}

## Detailed Documentation

{Deep content — models, enums, protocols, APIs, state flows, etc.}

## Common Tasks

{Step-by-step guides for common operations in this domain}
```

### Changelog SKILL.md Template

```markdown
---
name: {skill-name}-changelog
description: |
  Tracks changes to the {Project Name} project and keeps skill documentation up to date.
  Triggers when the user mentions: {name} changelog, {name} changes, update {name} skills,
  skill sync, what changed in {name}, or when code changes are made to files within
  {project-root-path} and the user wants to record or track those changes.
---

# {Project Name} Changelog

## Purpose

This skill maintains a living record of changes made to the {Project Name} project. When code changes, use this skill to:

1. **Record** what changed (files modified, features added/removed/modified)
2. **Identify** which reference files in `{skill-name}/references/` need updating
3. **Update** the affected skill files
4. **Log** the change below

## How to Use

### Recording a Change

When code changes are made, create an entry with:

\```markdown
### [YYYY-MM-DD] — Summary of Change

**Files Changed:**
- `path/to/file` — Description of change

**Skills Affected:**
- `{skill-name}/references/XX-file.md` — What needs updating

**Update Status:** Pending | In Progress | Done
\```

### Triggering Skill Updates

After recording a change:
1. Read the affected reference files
2. Read the changed source code
3. Update the reference files to reflect the new code
4. Mark the changelog entry as "Done"
5. Add a timelog entry in `{skill-name}-timelog/SKILL.md`

## Reference File Map

| Source Area | Reference File |
|-------------|---------------|
{rows from Phase 2.4 mapping}

---

## Change Log

<!-- Newest entries first -->

### [YYYY-MM-DD] — Initial Skill Creation

**Summary:** Created comprehensive skill documentation for {Project Name}.

**Files Created:**
{list all files created}

**Update Status:** Done
```

### Timelog SKILL.md Template

```markdown
---
name: {skill-name}-timelog
description: |
  Timestamped log recording when {Project Name} changes and skill updates occur.
  Triggers when the user mentions: {name} timelog, {name} time log, when did {name} change,
  change history, skill update history, or when the user wants to see a chronological record
  of {name} and skill changes.
---

# {Project Name} Time Log

## Purpose

A chronological record of when code changes and skill documentation updates happen. Each entry is timestamped and categorized by event type.

## Log Format

\```
[YYYY-MM-DD HH:MM] [EVENT_TYPE] Description — Related files/skills
\```

### Event Types

| Type | Description |
|------|-------------|
| `CODE_CHANGE` | Source code in the project was modified |
| `SKILL_UPDATE` | Existing skill documentation was updated |
| `SKILL_CREATED` | New skill documentation was created |

---

## Time Log

<!-- Newest entries first -->

\```
{initial SKILL_CREATED entries}
\```
```

---

## Conventions

- **Skills directory:** `/Users/home/Documents/Ai/Skills/`
- **Symlink directory:** `~/.claude/skills/`
- **Naming:** kebab-case for skill directories (e.g., `my-backend-api`)
- **Frontmatter:** YAML with `name` and `description: |` (multi-line)
- **Reference files:** Numbered with `XX-` prefix, stored in `references/` subdirectory
- **Companion skills:** `{name}-changelog/` and `{name}-timelog/` as sibling directories
- **Reference file size:** 150-300 lines each
- **Main SKILL.md:** Should link to all reference files with a summary table
- **Trigger words:** Include project name, directory name, key feature names, and common aliases in the description
- **Writing standard:** Follow `skill-creator` conventions — pushy descriptions, progressive disclosure, explain the why, imperative form
- **Description optimization:** Optionally use `skill-creator`'s description optimization workflow after creation
