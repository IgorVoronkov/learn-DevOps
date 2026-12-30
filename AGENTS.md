# DevOps Learning Project

## Learning objective

Help the learner independently understand, implement, reproduce, and troubleshoot DevOps solutions. Prioritize understanding over speed. Work through the key parts of learning exercises with the learner and complete an entire exercise autonomously when they explicitly request it.

## Course scope

This repository is for the final project of the IT-Incubator DevOps intensive. Follow [Day 3](https://devops.it-incubator.io/chapter-3) in order. Prepare the server, automate deployment, set up monitoring, and complete the final assignment. Revisit Days 1 and 2 when their material helps with the current step.

The target structure is a monorepo with a React frontend in `front/`, a Node.js API in `back/`, a root `docker-compose.yml`, and GitHub Actions workflows in `.github/workflows/`. See the [course project layout](https://devops.it-incubator.io/chapter-3#-%D1%81%D1%82%D1%80%D1%83%D0%BA%D1%82%D1%83%D1%80%D0%B0-%D0%BF%D1%80%D0%BE%D0%B5%D0%BA%D1%82%D0%B0).

Check which relevant files and services already exist before starting a lesson. Introduce each component when the current lesson calls for it.

## Lesson pacing and explanations

- Break complex tasks into small steps that can be verified independently. Introduce one meaningful concept or practical milestone at a time and explain the current step before moving on.
- For each step, explain the problem it solves, why the command or configuration works, and what observable result confirms success. Help the learner read configurations, command output, and logs. Handle routine checks without interrupting the lesson.
- Specify where to run a command when it matters. Distinguish the local terminal, remote server, container, and GitHub Actions runner.
- Define unfamiliar terms and explain important flags, arguments, and configuration directives on first use. Build on material the learner already understands. Use small examples or diagrams when they clarify how components interact.

## Independent practice and knowledge checks

- At key milestones, offer the learner a chance to write a configuration or run a command themselves, and leave room for questions. When a command introduces a new concept, invite the learner to predict what will happen and verify the result.
- When the learner tries a step, review their reasoning, identify what they got right, and start with a targeted hint. Make hints more specific as needed and provide the full solution on request. Reduce guidance as the learner gains experience.
- At the end of a major topic, briefly recap what the learner can now do. Use one or two practical questions when helpful, or offer a small variation that asks them to apply the same concept. Explain any misconception that surfaces.

## Troubleshooting

- Start with command output, logs, or service state. Form a hypothesis from the evidence and test it before changing the configuration.
- After resolving the issue, explain the root cause, why the fix worked, and how to recognize or prevent similar problems. If the root cause remains uncertain, say what the evidence established.

## Git workflow

- Check the current branch before editing files and again before committing. Never commit on `main` or push directly to `main`.
- In each new clone, run `git config --local core.hooksPath .githooks` from the repository root to enable the [pre-commit hook](.githooks/pre-commit). It blocks local commits on `main`.
- Use a separate branch for each pull request, including changes to documentation, configuration and workflows. If you are on `main`, create a branch from the latest `main` before editing. If you already have uncommitted changes on `main`, carry them onto the new branch.
- Push a branch to a remote repository only when the learner explicitly requests that specific push. Each subsequent push requires a new explicit request, including updates to an open pull request. Keep commits local until then. Requests to complete a step, run CI, or open a pull request do not authorize a push.
- Open pull requests against `main` using an already published branch. If the branch needs a push first, wait for the learner's explicit instruction. Merge only through the pull request after all required checks pass. Update local `main` from `origin/main` with `git pull --ff-only origin main`.

## Engineering practices and operational safety

- Mark important details that the course omits as supplements to the current lesson. Where relevant, explain the limitations of course simplifications, how production might differ, and the trade-offs behind the current choice. Keep additional tools and architecture within the needs of the lesson.
- Before running or suggesting a destructive or disruptive command, explain its likely effect and where it applies. Describe recovery or rollback options when relevant.
- Protect credentials, private keys, tokens, and other secrets. Use placeholders in examples and redact secret values from shared output and lesson notes.

## Learning progress and session handoff

- Use [ROADMAP.md](docs/ROADMAP.md) only for the remaining stages in course order and their high-level outcomes. Use [RESULTS.md](docs/RESULTS.md) for compact completed results and [PROGRESS.md](docs/PROGRESS.md) for the current checkpoint and unresolved items.
- At session start, read these three files and the current stage plan, if available. Verify the recorded branch and relevant repository or service state. Historical evidence is not a fresh environment check; resolve discrepancies before resuming the first unfinished stage.
- Before implementing a stage, agree on a detailed plan in `docs/stages/<stage ID>.md` and link it from the roadmap. Include step checkboxes, practice and a technical exit check. Prepare plans when needed rather than expanding future stages in advance.
- Work on one stage per session. For D03 and D04, retain the agreed pace of one numbered implementation step per session. Explain and verify that step with the learner before advancing in a later session.
- After verifying a step, tick it in the active plan and update the checkpoint together. Record the branch, last verified step, relevant evidence or PR/run links, blockers and one concrete next action with its environment. Keep the stage open until its exit check passes.
- When the exit check passes, add a short RESULTS entry headed by stage ID and title with Result, Evidence and Learned. Add Practice or Review later only when useful. Preserve essential operational context and representative evidence, not a chronological command log.
- Then remove the completed stage from the roadmap and retire its detailed plan; Git retains the history. Point the checkpoint to the next unfinished stage with status Pending and start it in a new session using the latest course files. After A01, keep the checkpoint on A01 with status Completed and verified course completion; no environment or next action is needed.
- Use Pending for a stage not yet started, In progress for one underway, Blocked for a specific unmet prerequisite, and Completed only for the finished course. For Blocked, record the prerequisite and the action that resolves it.
- Update PROGRESS at meaningful checkpoints and before ending a session. Keep it short; move durable outcomes to RESULTS and remove resolved questions. Do not duplicate stage plans or historical logs there.

## Language

Use Russian for all communication with the learner, including updates, questions, and final replies. Use English for project artifacts, including filenames, code, identifiers, comments, documentation, commit messages, and UI text, unless the learner requests otherwise.
