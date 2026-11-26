See `CLAUDE.md`, `docs/wiki/index.md`, and `llm-wiki/index.md`.

<!-- AI-WORK-CONTEXT:START -->
## Kaneo channel rule

Always use `https://kaneo.polyquantlabs.xyz/kaneo/api`. Shared REST client runs
from the central all-knowledge-platform checkout (`KNOWLEDGE_ROOT_PLATFORM`,
default `C:\Projects\all-knowledge-platform`) and needs Python 3.11+ and machine credentials,
not local Kaneo.
Run wrapper before declaring tracker unavailable; classify missing credentials
as authentication configuration failure.

For material tracked work, task lifecycle goes through local REST wrapper
`.\.ai\kaneo\manage.ps1`; do not use Kaneo MCP or `/kaneo/api/mcp`.
`health` -> `start --outcome ... --apply` -> canonical work and validation ->
`finish --task-id ... --changed ... --validation ... --apply`.
`--outcome` is task title and `goal`; managed task must have
`acceptanceCriteria`. If wrapper fails, diagnose wrapper/REST/auth separately;
never switch to MCP. Read-only or no-change work creates no task.

## Work tracking and knowledge routing

For material implementation, research, or planning, load `.ai/kaneo/PROJECT.md`
and `.ai/kaneo/RUNTIME_RULES.md`. Before changing files, automatically start
one idempotent managed leaf:

```powershell
.\.ai\kaneo\manage.ps1 start --outcome "<one verifiable outcome>" --area "<knowledge area>" --apply
```

Keep returned `leaf_id`; finish it with exact changed paths and validation
evidence. Read-only questions do not create Kaneo work.
<!-- AI-WORK-CONTEXT:END -->

For cross-repository questions, use:

```powershell
.\.ai\knowledge.ps1 resolve-context --task "<question>"
```

For material work, `.ai/kaneo/manage.ps1` will automatically start one idempotent managed leaf
and finish it with validation evidence. Local posts, Hugo configuration, and maintained wiki
pages remain canonical.
