# Project State — KnowledgeAssistant

_Last updated: 2027-01-01_

Reference/demo system showcasing a full .NET + Azure + agentic stack on Azure Container Apps, deployed via GitHub Actions. Public repo, strict $0 cost (scale-to-zero, free tiers only). Eventual scope: Angular SPA, ASP.NET API, Service Bus, Functions, MongoDB, Key Vault, and an AI agent demonstrating RAG + agentic patterns — plus Claude Code skills/hooks/MCP showcase.

## Where we are
**Phase 0 — deploy loop.** Proving the build + CI/CD path on a minimal slice before adding components. App runs locally via Aspire; not yet deployed to Azure.

## Done
- **Bite 1:** .NET 10 solution (`.slnx`), Aspire AppHost + ServiceDefaults + API (`/health`, `/version`), integration tests (2/2). Builds clean.
- **Bite 2 (infra):** API `Dockerfile`; Terraform (`infra/terraform`: RG + Container Apps env + app + Log Analytics + App Insights; public GHCR image, no ACR); GitHub Actions deploy workflow (OIDC, no secrets); `scripts/bootstrap.ps1`.
- Repo: github.com/jefferysterner/KnowledgeAssistant (public). ADO dropped for this project (still planned for a separate future private system).

## In progress
- **PR #2** (`simplify-bootstrap`): merged the two bootstrap scripts into one `scripts/bootstrap.ps1`. Awaiting merge.
- User testing the app locally via Aspire from the main checkout.

## Next actions
1. Merge PR #2.
2. Run `scripts/bootstrap.ps1` (owner, one-time) → state storage + `sp-ka-github` OIDC identity. **Needs explicit user go (creates an identity).**
3. Set repo vars: `AZURE_CLIENT_ID` / `AZURE_TENANT_ID` / `AZURE_SUBSCRIPTION_ID`.
4. Push to `main` → deploy. One-time: set GHCR `ka-api` package to **Public** so Azure pulls it anonymously.

## Open follow-ups
- **YamlDotNet 18.1.0** transitive advisory (GHSA-r5w3-c3gf-w53h) via Aspire AppHost — pin to a patched version.

## Key facts
- Region **eastus**; resource names use code **`ka`**. (Azure subscription/tenant IDs are in `scripts/bootstrap.ps1`.)
- Deploy auth: GitHub OIDC → `sp-ka-github` (subscription-scope Contributor + Storage Blob Data Contributor on state). No stored secrets.
- Workflow prefs: short 2-word feature branch names (no prefixes), terse commits/PRs, Terraform for IaC, confirm Azure names before creating.
- `STATE.md` is gitignored via `.git/info/exclude` (kept local, not in the public repo); each checkout's copy is maintained by the SessionStart/PreCompact hooks in `~/.claude/settings.json`.
