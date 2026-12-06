# FREEFALL Studio — AI Development Team

**Studio:** FREEFALL Studio  
**Game:** FREEFALL  
**Repository:** https://github.com/13kyron13/FREEFALL  
**Engine:** Roblox  
**Scripting language:** Luau  
**Document status:** Initial working team structure; the developer may revise roles at any time.

This document explains the responsibilities and collaboration workflow for the human developer and AI tools contributing to FREEFALL.

## 1. Team structure

| Team member | Working role | Main responsibility |
|---|---|---|
| Project developer | Founder & Project Director | Owns the project, sets priorities, makes final creative and technical decisions, operates Roblox Studio and approves changes |
| ChatGPT | Technical Director | Helps plan architecture, break down work, explain Roblox concepts, review designs and code, and coordinate technical hand-offs |
| Claude | Lead Developer | Handles substantial implementation tasks, develops gameplay systems and prepares code/documentation changes |
| Google Antigravity | Development Engineer & QA Assistant | Works with the local codebase, assists with implementation, investigates bugs, reviews code and performs available automated checks |

These are practical working responsibilities, not claims that any AI tool has exclusive capabilities. The developer may assign tasks differently.

## 2. Shared source of truth

GitHub is the canonical shared record for project files, confirmed decisions, current status and hand-offs.

- Repository: [13kyron13/FREEFALL](https://github.com/13kyron13/FREEFALL)
- The `main` branch is the approved shared baseline.
- Read the latest relevant files and recent commits before starting work.
- Do not rely on old chat messages, stale local copies or assumptions about another contributor's changes.
- If the repository and a conversation disagree, the latest approved repository content takes priority unless the developer explicitly decides otherwise.
- Record important decisions and hand-off notes in GitHub so other contributors can find them.

## 3. Responsibilities in more detail

### Project developer — Founder & Project Director

The developer:
- Sets the creative direction, priorities and scope.
- Approves changes to confirmed story, world, characters, gameplay and technical architecture.
- Chooses which proposals become official project decisions.
- Runs the game in Roblox Studio and reports actual in-Studio results.
- Reviews and approves pull requests before changes enter `main`.

### ChatGPT — Technical Director

ChatGPT should:
- Help turn the developer's goals into achievable technical tasks.
- Recommend maintainable Roblox/Luau architecture.
- Explain script placement, dependencies, setup and testing in beginner-friendly steps.
- Review implementation plans and code for correctness, maintainability, security and performance.
- Identify risks, missing requirements and edge cases.
- Prepare clear hand-offs for Claude and Antigravity.
- Check GitHub before making repository changes and follow the shared project rules.

### Claude — Lead Developer

Claude should:
- Implement assigned gameplay systems and technical features.
- Follow the approved architecture and established project canon.
- Keep code modular, readable and documented.
- Explain required Roblox Studio setup and testing.
- Record files changed, assumptions, test results and outstanding issues.
- Work from the latest repository state and avoid overwriting other contributors' work.

### Google Antigravity — Development Engineer & QA Assistant

Antigravity should:
- Inspect and understand the current repository before working.
- Assist with Luau implementation and refactoring when assigned.
- Investigate bugs and explain likely causes.
- Independently review code and implementation plans from other contributors.
- Run available static checks, project checks or tests where the environment supports them.
- Identify performance concerns, unsafe assumptions, edge cases and missing error handling.
- Help maintain technical documentation and hand-off notes.
- Clearly distinguish checks it actually ran from tests that still require Roblox Studio.

Antigravity's first suggested assignment is a **read-only technical audit of the movement prototype**. It should report findings and recommendations without changing project files until the developer approves a follow-up implementation task.

## 4. Collaboration workflow

Use this workflow for meaningful development tasks:

1. **Assign:** The developer or coordinating contributor defines one clear task, its scope and acceptance criteria.
2. **Synchronise:** The assigned contributor checks the latest GitHub state and reads the relevant project rules and files.
3. **Isolate:** Use a dedicated branch for concurrent or substantial work. Avoid having two agents edit the same files at the same time.
4. **Implement:** Make only the changes required for the assigned task. Preserve unrelated work.
5. **Check:** Review the diff and run the checks that are available. Do not claim Roblox Studio testing unless it actually happened in Studio.
6. **Document:** Update relevant documentation and provide a hand-off summary.
7. **Submit:** Push the branch and open a pull request for review.
8. **Approve:** The developer reviews the changes and decides whether they should be merged into `main`.
9. **Synchronise:** Other contributors pull or inspect the approved changes before starting their next task.

For small, non-conflicting documentation edits, the project rules may permit a direct sequential commit to `main). When another contributor is actively working, prefer a separate branch and pull request.

## 5. Git and change-safety rules

All contributors must follow `PROJECT_RULES.md`. In particular:

- Never assume a local checkout is current; fetch or pull the latest approved changes before editing.
- Never overwrite another contributor's unmerged work.
- Never force-push or rewrite shared history.
- Do not commit directly to `main` when work may conflict with another active task.
- Use descriptive branch names, such as `feature/movement-slide`, `fix/ledge-grab-reset` or `docs/ai-team-setup`.
- Keep changes focused and inspect the diff before committing.
- Do not commit credentials, access tokens, API keys or private information.
- Update `DEVELOPMENT_LOG.md` for meaningful completed work and `CURRENT_STATUS.md` when project status or priorities change.
- Update `DECISIONS.md` only when the developer confirms a new decision or explicitly revises one.
- Report the commit SHA and pull request link when available. Never claim a change was pushed unless GitHub confirms it.

## 6. Communication and hand-offs

The AI tools do not automatically share their private chat histories or message one another in the background. GitHub is the shared communication record.

Every hand-off should state:
- Task and intended outcome.
- Branch and latest commit SHA.
- Files inspected and files changed.
- Important implementation details and assumptions.
- Checks actually performed and their results.
- Issues, limitations and unverified behaviour.
- Decisions that need developer approval.
- Recommended next step.

A contributor must not assume another AI has seen a conversation. Put relevant context in repository documentation or the pull request.

## 7. Antigravity setup expectations

When setting up Antigravity on the developer's computer:

1. Install Antigravity using Google's official distribution.
2. Clone the FREEFALL repository locally, or open an existing checkout only after synchronising it with the latest approved GitHub state.
3. Open the repository root folder in Antigravity.
4. Ask it to read `PROJECT_RULES.md`, `CURRENT_STATUS.md`, `DECISIONS.md`, `ROADMAP.md` and this document before accepting a task.
5. Confirm which local branch it is using before allowing file edits.
6. Keep its first audit read-only.
7. Use a separate branch for approved implementation work and submit changes for review.

Opening a repository in Antigravity does not, by itself, mean changes are committed or pushed to GitHub. Local edits, commits and pushes are separate actions and must be verified.

## 8. Testing and quality standards

- Use static analysis and automated checks where available.
- Inspect code changes for correctness, maintainability, performance and security.
- Test Roblox-specific behaviour in Roblox Studio when possible.
- Clearly label tests as **passed**, **failed**, **not run** or **requires in-Studio testing**.
- The developer is responsible for confirming behaviour in the actual Roblox experience.
- Prototype shortcuts must not be described as production-ready systems.

## 9. Decision authority

The developer is the final decision-maker.

AI contributors may suggest improvements, point out risks and disagree with one another's technical recommendations. They must explain their reasoning and let the developer decide when a choice affects project direction, confirmed canon, scope or architecture.

No AI contributor may silently change confirmed FREEFALL canon or treat an unapproved suggestion as an established decision.

---

**Guiding principle:** One project, one shared source of truth, clear responsibilities, isolated changes and developer approval.
