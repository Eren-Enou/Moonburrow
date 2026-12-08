# Moonburrow — Claude Code entry point

Read [AGENTS.md](AGENTS.md), [current goal](docs/CURRENT_GOAL.md) and [handoff](docs/AGENT_HANDOFF.md) before changing files or using ADB. These instructions apply to both Claude Code and Codex. The repository must explain the work without access to either agent's chats.

The approved next milestone is the complete Keeper's Atelier slice. Do not resume from the outdated main branch; use the development branch recorded in CURRENT_GOAL.md and fetch first. Preserve the original-alpha tag, builds, existing progress and unrelated user files.

Only one agent may write the working tree or control the phone. Check `python tools/agent_session.py status`, then keep `python tools/agent_session.py hold --agent claude` running in a terminal. If another owner holds the OS lock, stop and coordinate a handoff; do not impersonate it or delete a lock file. Use `python tools/agent_session.py run --agent claude -- COMMAND` for commands that write/test/build or access ADB. See AGENT_HANDOFF.md for release/recovery. Manual patch edits also require ownership.

Keep CURRENT_GOAL.md and AGENT_HANDOFF.md current at validated checkpoints and before yielding: branch/commit, completed and remaining work, actual tests/artifacts, environment, next commands and outstanding approvals. Commit/push coherent validated changes regularly; do not merge main without authorization or rewrite shared history.

Make routine creative/technical decisions within the approved direction autonomously. Content targets are initial estimates, not ceilings; expand after systems demonstrate value without compromising quality, compatibility or the schedule. General art approvals remain provisional. The cockatiel's actual artwork, animations and introduction require individual approval before gift inclusion. No private photos/art reproduction, signing secrets, device identifiers or pairing codes in Git.
