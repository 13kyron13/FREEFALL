# FREEFALL — Shared Project Rules

These rules apply to the developer, ChatGPT, Claude and any other contributor. They are mandatory whenever working on this repository.

## 1. GitHub is the source of truth

- Before **every** project change, read the latest relevant files from the GitHub `main` branch.
- Check the repository state and recent commits before editing. Never rely only on an old chat message, memory, local copy or downloaded document.
- If the repository has changed since the last review, incorporate those changes before proceeding.
- If a file does not exist, confirm that before creating it.
- Do not assume another AI has synchronised its work unless the changes are visible in GitHub.

## 2. Every change must be synchronised

- After making a project change, commit/push the updated file(s) to GitHub.
- Use a clear, descriptive commit message explaining the change.
- Update `DEVELOPMENT_LOG.md` for meaningful changes.
- Update `CURRENT_STATUS.md` whenever the current state, canon, priorities or implementation status changes.
- Update `DECISIONS.md` when a new decision is confirmed or an existing decision is explicitly revised.
- Do not tell the developer a change was uploaded, committed or saved until GitHub confirms success.
- If the GitHub connection cannot write, say so clearly and provide the proposed change without pretending it was synced.

## 3. Protect other contributors' work

- Never overwrite a file based on a stale copy.
- Make focused edits; preserve unrelated content and formatting.
- Before updating an existing file, fetch its latest contents and current blob SHA.
- If ChatGPT, Claude or the developer has made a conflicting change, stop and reconcile the conflict rather than choosing one silently.
- Do not force-push or rewrite shared history.
- For substantial or risky changes, use a separate branch and pull request when practical. For small sequential documentation edits, commits to `main` are acceptable after checking the latest state.

## 4. Canon and design integrity

- Treat confirmed decisions in `DECISIONS.md` and `CURRENT_STATUS.md` as canon.
- Do not silently rename characters, change the city layout, alter the story, remove abilities or redesign core systems.
- Suggestions are not canon until the developer approves them.
- Clearly label proposals, prototypes, placeholders and confirmed features.
- If two project documents disagree, flag the inconsistency and resolve it with the developer; do not invent an answer.

## 5. Code quality and Roblox safety

- Explain where each script belongs in Roblox Studio and whether it is a Script, LocalScript or ModuleScript.
- Prefer modular, readable Luau code with clear names and comments where useful.
- Explain assumptions, dependencies, setup steps and how to test each change.
- Do not claim code has been tested in Roblox Studio unless it has actually been run there.
- Avoid destructive setup or cleanup code. Only modify or delete instances clearly owned by the relevant system.
- Keep server authority and validation in mind for gameplay-critical actions, even if an early single-player prototype uses simpler client-side logic.
- Keep prototype shortcuts clearly labelled so they are not mistaken for production-ready systems.

## 6. Scope and beginner-friendly guidance

- FREEFALL is a solo project. Recommend achievable steps and avoid unnecessary complexity.
- Prioritise a fun, polished movement prototype over building the entire open world early.
- Do not add features merely because they sound impressive. Explain the development cost and gameplay value.
- Give the developer clear, ordered instructions and explain unfamiliar concepts.
- Prefer free tools and workflows where practical. Never require a paid API or subscription without clearly explaining the cost and asking first.

## 7. Secrets and privacy

- Never commit passwords, access tokens, API keys, private credentials or personal information.
- Use local environment variables or the relevant platform's secure secret storage for credentials.
- Do not request that the developer paste private tokens into chat or project files.

## 8. Required change summary

After each meaningful change, report:
1. What changed.
2. Why it changed.
3. Which files changed.
4. How it was tested, or explicitly state that it was not tested.
5. The GitHub commit link or SHA, if the commit succeeded.
6. Any follow-up work or known limitations.

## 9. AI hand-off notes

When handing work from one AI to another, include:
- The files read and changed.
- The commit SHA or branch used.
- Decisions made versus suggestions still awaiting approval.
- Outstanding issues, tests and next steps.

**Never rely on the other AI seeing this chat. Put important project information in GitHub.**