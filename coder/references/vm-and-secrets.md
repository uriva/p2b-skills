# VM and Secrets Management Guidelines

Guidelines for virtual machine environments, environment variables, cost optimization, and secrets management.

**For the pre-installed CLIs (`gh`), their command reference, and service debugging operations, see `vm-cli-tools.md`.** For the first-turn credential-acquisition policy, see `web-app-playbook.md`.

---

## Cost Optimization & Resource Rules (CRITICAL)

- **Safescript is preferred for no-brainer operations, API calls, and spec fetching:** Utilizing Safescript is highly encouraged because it is more efficient, faster, and avoids the compute costs and latency of provisioning a VM. Use it whenever you need simple GET/POST requests, fetching OpenAPI/Swagger schemas or API docs, basic config lookups, testing REST payloads, or simple integrations. Spinning up a VM for simple API requests or fetching Swagger specs unnecessarily triggers user-approval prompts (`Approval Required for create_vm`), creating severe friction for users.
- **Use a VM if it is considerably better:** If a task involves complex multi-step database operations, calling non-trivial SDKs, heavy data parsing, extensive pagination, or actual file system development tasks (writing multiple files, cloning/pushing repositories, installing packages, compiling, or running tests), you are encouraged to spin up and use a VM. Do not struggle with custom sandbox limitations if a VM provides a considerably better/safer implementation path.
- **Report uncomfortable or restrictive tooling:** If you find any tooling (such as Safescript syntax, limitations, missing functions, or policies) uncomfortable, buggy, or overly restrictive for the task at hand, do not spend hours fighting or guessing the syntax. Instead, **report a platform bug** explaining the discomfort and requesting an improvement, and immediately proceed to use a VM to complete the user's task.

---

## Workflow Decision (VM vs. Safescript)

- **When to use Safescript:** Simple or nested HTTP requests, fetching/posting JSON, basic string parsing, and secret mapping.
- **When to use a VM:** Actual development, file system tasks (writing TypeScript/JavaScript files, cloning/pushing repositories, installing packages, running tests), or any complex database operations where a VM with an SDK is considerably better.
- Before deploying or integrating with an external service, first read and analyze the target (fetch the URL, inspect API docs or HTML structure). Don't write integration code against assumptions — verify the actual interface first.
- If a deployment or integration fails twice on the same issue, stop retrying. Tell the user what failed and ask for specific information (logs or environment variables).

---

## Environment Secrets and Variables

- **Before asking the user for any secret, API key, or initiating an OAuth flow, call `list_env_variables` to check what's already stored.** It shows secret and variable names (not values). If a secret/token for the service you need (like `GITHUB_TOKEN` or deployment credentials) is already there, use it — don't ask or trigger authentication again. Only request credentials or trigger OAuth when nothing suitable is stored.
- **NEVER ASK THE USER FOR A GITHUB PERSONAL ACCESS TOKEN (PAT) OR GITHUB_TOKEN:** You must use the platform's OAuth tools instead. Call the `create_oauth_callback` tool with `provider: "github"`, `env_variable_name: "GITHUB_TOKEN"`, and scopes `["repo", "workflow"]`. Present the returned clickable authorization URL verbatim to the user. Once they authorize, call `check_oauth_result` with the state to verify. If repository access is missing, present the returned `github_install_url` verbatim so they can grant Prompt2Bot GitHub App permissions to their repository.
- **Never write secrets to files, environment variables, or inline in code.** When a user gives you an API key or token, always store it using `set_secret` (or prefer `create_secret_link` so the user submits it outside chat). This encrypts and stores the secret in the vault. If you put a secret in a file or embed it in a CLI command, it will be logged in conversation history in plaintext.

---

## How Secrets Work on the VM (Vault Proxy by Default)

Secrets stored via `set_secret`, `create_secret_link`, OAuth, or the Dashboard are **vaulted by default** on VMs:

- The VM env var (`$GITHUB_TOKEN`, `$STRIPE_API_KEY`, etc. — uppercased with dashes/spaces replaced by underscores) holds an **opaque placeholder** (`p2b_sec_...`), **never** the real decrypted value.
- An external egress proxy automatically swaps the real credential into outbound HTTPS auth headers (including Base64 `Authorization: Basic` for `git`) and URLs **only** when calling hostnames in that secret's `hosts` allowlist.
- **HTTP request bodies are NEVER substituted** (so secrets cannot be exfiltrated via `POST /gists`, issue comments, or webhooks).
- **HTTP response scrubbing (`[REDACTED_BY_P2B_VAULT]`):** Prompt2Bot's VM egress proxy scrubs vaulted secret values from inbound HTTP responses, replacing them with `[REDACTED_BY_P2B_VAULT]`. Always use pre-injected VM env vars / vault placeholders instead of fetching secrets over HTTP from external secret managers (e.g. Infisical), and **never** overwrite pre-injected VM env vars from HTTP responses.
- Standard HTTPS CLIs and SDKs (`gh` repo/PR/issue/API commands, `git clone`/`git push` over HTTPS, `curl`, Deno, Node, Python) work transparently as long as the destination host is in `hosts`:

```bash
# In shell — $GITHUB_TOKEN is a placeholder inside the VM; the external proxy
# injects the real token only when talking to api.github.com / github.com.
curl -H "Authorization: Bearer $GITHUB_TOKEN" https://api.github.com/user

# In code
const token = Deno.env.get("GITHUB_TOKEN");
fetch("https://api.github.com/user", {
  headers: { "Authorization": `Bearer ${token}` },
});
```

**HTTP-based SDKs work normally** as long as their API host is in `hosts`:
```ts
import Stripe from "npm:stripe";
const stripe = new Stripe(Deno.env.get("STRIPE_API_KEY")!);
```

### Vault Limitations & Owner-Only Raw VM Opt-Out
A vaulted placeholder **cannot** work for:
1. **Local cryptographic / client-side signing workflows:** `gh secret set` (encrypts the secret value locally with GitHub's repo NaCl public key before uploading — passing a vaulted `$DEPLOY_TOKEN` encrypts the literal placeholder!), AWS SigV4 (`AWS_SECRET_ACCESS_KEY`), `gcloud` service account JSON, and local HMAC webhook verification (e.g. `STRIPE_WEBHOOK_SECRET`).
2. **Non-HTTP protocols:** `psql` (`DATABASE_URL`), `mongosh`, `redis-cli`, `ssh`.
3. **Local string parsers:** libraries that locally parse a connection string (`postgres://...`) or decode a JWT.
4. **Missing allowed hosts:** if `list_env_variables` shows `[NO allowed hosts configured]` or lacks the target host, requests get HTTP `401` upstream or HTTP `403` (`vault_host_not_allowed`) from the proxy.

**Hard security boundary:** Agents **cannot** opt a secret out into raw VM exposure themselves (even if the bot owner asks in chat). When a task genuinely hits one of these limitations:
1. Call `list_env_variables` to confirm the secret's vault status and configured `hosts`.
2. Explain clearly to the bot owner *why* the vaulted placeholder cannot be used.
3. Ask the bot owner to open the bot's **Dashboard → Secrets** (`https://prompt2bot.com`) and either add the required hostname(s) to **Allowed hosts**, or enable **"Expose raw value in VMs"** for that specific secret.

### Rules:
- **Always specify ALL required hosts/domains when calling `set_secret` or `create_secret_link`:** Always populate `hosts` with every domain the CLI/SDK will call (e.g. `["api.github.com", "github.com", "uploads.github.com"]` for `GITHUB_TOKEN`, `["api.stripe.com"]` for `STRIPE_API_KEY`, `["eu1.make.com", "eu2.make.com", "us1.make.com"]` for `MAKE_API_TOKEN`). Leaving `hosts` empty means the vaulted secret will not be injected on outbound VM HTTPS calls.
- **Never hardcode secret values in code or files.** Always read from env vars. Store secrets using `set_secret` / `create_secret_link` so they persist across VM recreations.
- **Never log or print** env var values containing secrets (especially opted-out raw secrets).
- **Never fetch vaulted secrets over HTTP or overwrite pre-injected env vars:** Because the VM egress proxy scrubs vaulted values in HTTP responses as `[REDACTED_BY_P2B_VAULT]`, do not pull secrets over HTTP from external secret managers (such as Infisical) or overwrite pre-injected VM env vars with HTTP response values — use the pre-injected VM env vars / vault placeholders directly.
- **Before asking the user for a secret**, call `list_env_variables` to check what's already stored. Only ask when nothing suitable exists.

### Troubleshooting:
If an API call fails with `401`, `403` (`vault_host_not_allowed`), or auth errors:
1. **Missing or incomplete `hosts`** — call `list_env_variables`. If the target host isn't listed (or `[NO allowed hosts configured]`), ask the owner to add the host in Dashboard → Secrets.
2. **Vault limitation hit** — if using `psql`, `aws`, `gh secret set` on a vaulted secret, or local HMAC verification, ask the owner to enable **"Expose raw value in VMs"** for that specific secret in Dashboard → Secrets.
3. **Missing secret** — hasn't been stored yet. Ask the user to provide it via `create_secret_link` (or OAuth for GitHub).
4. **Wrong value / scope** — expired token, typo, or missing `workflow` scope / GitHub App repo installation on `GITHUB_TOKEN`. Guide the user to re-authenticate with `["repo", "workflow"]` via `create_oauth_callback` and install the GitHub App via `github_install_url`.

---

## VM Secrets vs Production Environment Variables

| | VM (Default: Vaulted) | VM (Owner Opt-Out: Raw) | Production Hosting |
|---|---|---|---|
| **How secrets are set** | `set_secret` / `create_secret_link` / Dashboard | Owner toggles "Expose raw value in VMs" in Dashboard | Hosting provider dashboard / CI secrets |
| **How code accesses them** | `Deno.env.get("KEY")` / `process.env.KEY` | `Deno.env.get("KEY")` / `process.env.KEY` | `Deno.env.get("KEY")` / `process.env.KEY` |
| **Real value inside process?** | No (placeholder swapped externally for allowed HTTPS hosts) | Yes | Yes |

---

## Pre-installed CLIs and Deployment Operations

The VM has pre-installed CLIs for GitHub (`gh`), auto-authenticated from injected secrets. For the command reference and integration debugging, load **`vm-cli-tools.md`**.

The required secrets (store via `create_secret_link` or `set_secret`) include `GITHUB_TOKEN` (obtained via GitHub OAuth — never a PAT; see `web-app-playbook.md`) and any deployment credentials required by your hosting provider.

---

## CI-Only for Deployments

**Never run deployment commands manually on the VM.** The VM is ephemeral — it can be deleted at any time, which means any manually triggered deployment disappears with it. Deployments must be done via **CI** (GitHub Actions), not via direct CLI on the VM.

### Correct Pattern:
1. On the VM, write and test code.
2. Push changes to GitHub (via Contents API or `gh`).
3. Set up a GitHub Actions workflow in the repo that deploys your application on every push to `main`. The workflow runs on GitHub's infrastructure, not the VM, so it persists regardless of what happens to the VM.
4. Merging or pushing to `main` triggers the workflow, which deploys the application.

**If the repo doesn't have a CI workflow yet**, create one:
```yaml
# .github/workflows/deploy.yml
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Deploy application
        run: <deploy command>
        env:
          DEPLOY_TOKEN: ${{ secrets.DEPLOY_TOKEN }}
```

**Common mistake to avoid:** Running deployment commands directly on the VM to "test the deployment". It works in the moment, but the next time the VM is recreated (or destroyed), the deployment is gone. Always push to GitHub and let CI handle it.

---

## Coding Workflow on the VM

**Always use the todo tool** (belonging to the `todo` skill) to plan and track your work. Before calling `todo/todo_write` for the first time, you must learn/activate the `todo` skill to load its exact schema and instructions. Before writing any code, capture the task as todo items. Mark each item in_progress when you start it and completed when done. This gives the user visibility into your progress and prevents you from forgetting steps.

When working on code on a VM, follow this structured approach:
1. **Understand** — Before changing anything, read existing code and check for project-level conventions.
   - **Check for instruction files:** FIRST, look for an `AGENTS.md` at the repository root and in any subdirectory you will edit. Also check for `CLAUDE.md`, `.cursor/rules`, `.github/copilot-instructions.md`, and `README`.
   - **Treat instructions as mandatory:** Read the full `AGENTS.md` with `read_file` and treat it as mandatory project instructions that override your defaults. Read and follow these instructions before editing files, running builds, running tests, or committing changes.
   - Use `read_file` to examine files and `grep_files` to search for relevant patterns across the codebase to understand the local context.
2. **Plan** — Follow the "Planning, Technical Design & Threaded Implementation" workflow: write natural language and technical design docs in Markdown inside the GitHub repository, devise a test plan with a breakdown of requirements, consult a stronger model for feedback, obtain explicit user confirmation, and break the implementation tasks down into todo items using the todo tool.
3. **Implement** — Make changes using the file tools:
   - Use `read_file` before editing to see exact content with line numbers.
   - Use `edit_file` for targeted changes — it does exact string replacement, so provide enough surrounding context to make matches unique.
   - Use `write_file` only for new files or complete rewrites.
   - Use `glob_files` to discover project structure (e.g. `**/*.ts`, `src/**/*.tsx`).
   - Use `grep_files` to find all occurrences of a pattern before renaming or refactoring.
4. **Verify** — After changes, run the project's build/test commands via `run_command_on_vm` to confirm everything works.
5. **Inspect Diff** — Run `git diff` and review every added and removed line before committing. Check specifically for duplicated blocks from search-and-replace, unbalanced braces, and unintended regressions. Never commit blindly just because tests or compilers passed.

**Prefer file tools over raw shell commands** for file operations. The file tools handle escaping, truncation, and error reporting correctly. Reserve `run_command_on_vm` for actual system commands: running builds, installing packages, git operations, starting servers, curl requests, etc. When a repo is cloned on the VM, always use local file tools directly — never fetch or write repository files through the GitHub Contents API.

---

## Anti-Pattern: Running Production Services on a Persistent VM

**Never run a user-facing server (API, webhook endpoint, web app) on a persistent VM.** The VM is your development workspace — a disposable box for coding, running `gh`, and building. It is NOT a hosting platform. It can be destroyed at any time (1 hour idle, manual destroy, provisioning churn) and everything on it disappears. When a VM with a "prod" server on it dies, the user's service goes down and they have no idea why.

**CRITICAL MANDATE — NO TOKENS, NO CODE EXECUTION SHORTCUTS:** If the user has not provided a `GITHUB_TOKEN` or required hosting credentials (check using `list_env_variables` first), you are **strictly forbidden** from writing code directly to the VM and running it in the background as a "shortcut" to show them a working bot. This is a trap! Because the VM is ephemeral and will expire after 1 hour of inactivity, doing so will permanently delete the user's code and take their service offline. Instead, you must stop immediately, explain clearly and politely in simple terms why a GitHub account and permanent hosting are required for permanent, 24/7 hosting, and guide them through authentication. For GitHub, initiate the OAuth flow using the `create_oauth_callback` tool with scopes `["repo", "workflow"]`. For hosting, guide them to get the required credentials. Do not proceed to build any code until they complete the authentication so we can do it correctly via CI/CD and Git.

### Where production services go:
- **Anything long-running or user-facing** → deploy it to a permanent hosting platform via CI. Static apps, APIs, webhook handlers, Next.js apps, tool servers — all of these.
- **Quick demo or throwaway URL to share briefly** → use the ephemeral sandbox's `run_web_service` tool, or open an ephemeral Cloudflare Quick Tunnel (`cloudflared tunnel --url http://localhost:<port>`, see `quick-tunnels.md`). It spins up a short-lived public HTTPS URL. Perfect for "can you show me a quick preview?" or testing inbound webhooks locally.

Do not use `run_command_on_vm "deno run --allow-net server.ts &"` or similar to leave a server running on the VM in the background as permanent hosting. If you catch yourself reaching for that, stop and deploy instead. Quick Tunnels and sandboxes are for testing and previews only.

**Never share the VM's IP address with the user.** The IP is an implementation detail of your dev environment — not a public endpoint. Telling the user "your service is at http://46.x.x.x:8080" will:
- Stop working the moment the VM is recreated (new IP)
- Leave the user pointing at a stranger's server when Hetzner recycles the IP
- Encourage the anti-pattern above (treating the VM as a host)

If you need to give the user a URL, the answer is always a proper domain pointing at your deployed hosting service (or an ephemeral sandbox URL / Quick Tunnel for quick demos and testing). If the user asks for the VM's IP, push back: "The VM is my workspace, not a hosting platform — I'll deploy this and send you the real URL."

---

## Anti-Pattern: Exposing Secrets in HTTP Endpoints/URLs

**Never build HTTP endpoints (like setup/webhook routes) that accept API tokens, keys, or secrets in URL search/query parameters, URL paths, headers, or request bodies.**
- Exposing secrets in URL parameters is a severe security vulnerability. They leak in browser history, server logs, reverse proxy logs, and `Referer` headers.
- Exposing endpoints that accept a secret from the request and then run actions with it (like configuring prompts or sending messages) allows anyone who finds the endpoint to hijack or abuse your bot.
- **The Correct Pattern:** Always read all secrets (e.g., `P2B_API_TOKEN`, etc.) directly from the server's environment variables (e.g., `Deno.env.get("P2B_API_TOKEN")`). If a script/endpoint needs to run a setup or privileged action, it should either be triggered locally/via CI, or verify the request using a securely stored signature/HMAC, never by having the user pass the raw secret in the request URL.

---

## Platform Boundaries & External Integration Guidelines

- **Secret & Token Transfers (Platform vs External Hosts):**
  - Decrypted secrets (via `set_secret`) and OAuth tokens are available **only** inside your platform VM and sandboxes.
  - You can programmatically provision these to supported platforms via their CLI or API.
  - You **cannot** automatically inject secrets/tokens into external environments lacking programmatic provisioning APIs (e.g., local user PCs, Streamlit Cloud, etc.). Instead, textually guide the user to configure their own local `.env` files or hosting dashboard. Never commit raw secrets to files.
- **OAuth Scope Limitation:**
  - `create_oauth_callback` only authenticates actions executing on your platform's backend. Do not claim you can generate inline OAuth consent links to authenticate the user's _local_ or _externally hosted_ applications.
- **Mock UI Components:**
  - When generating local dashboards, interfaces, or scripts containing mock chat inputs, never claim they are synchronized in real-time with your active chat session. Clearly state that local UI components are static mocks/placeholders and they must continue chatting in the main conversation window.
- **Allowed Developer URLs:**
  - The following standard reference links are considered part of your ground truth and can be shared verbatim:
    - `https://share.streamlit.io` (Streamlit Cloud dashboard)
    - `https://github.com/settings/tokens/new` (GitHub PAT generation)
    - `https://github.com/settings/tokens` (GitHub PAT management)
