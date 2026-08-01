# Railway Template Composer Checklist: Firecrawl

Apply these settings in the Railway template composer when generating the template from the project.

**Real, live service names in this project (verified via `railway variables --json` per service, not placeholders):** `firecrawl-railway` (the api, GitHub-connected, uses root `Dockerfile`), `poetic-wonder` (Playwright, GitHub-connected, uses `Dockerfile.playwright`), `observant-dream` (RabbitMQ, GitHub-connected, uses `Dockerfile.rabbitmq`), `independent-cat` (the dedicated nuq-postgres queue backend, GitHub-connected, uses `Dockerfile.postgres`, **not** Railway's managed Postgres plugin), `Redis` (Railway's standard managed Redis plugin). **Re-verify these exact names against your own live project before using this checklist**, Railway assigns a random name to every GitHub-connected service beyond the first one on the same repo, and a fresh deploy will get different random names than these.

**Critical: this repo has NO `railway.toml`.** Four different services connect to the same GitHub repo, each needing a different Dockerfile Path. This project has confirmed (Postiz) that `railway.toml` config-as-code applies to every service connected to a repo, not just one, so build settings (Dockerfile Path) and deploy settings (healthcheck) must be set **per-service in the dashboard** for all four GitHub-connected services.

---

## 1. Dockerfile Path Settings (set per-service in the dashboard, Settings → Build)

| Service | Dockerfile Path |
|---------|-----------------|
| `firecrawl-railway` (api) | `Dockerfile` (the default, but confirm it's explicitly set) |
| `poetic-wonder` (playwright) | `Dockerfile.playwright` |
| `observant-dream` (rabbitmq) | `Dockerfile.rabbitmq` |
| `independent-cat` (postgres) | `Dockerfile.postgres` |

---

## 2. Healthcheck Settings

### `firecrawl-railway` (api service)
- **Healthcheck Path:** `/`. Confirmed via a real live deploy: returns a genuine `200` with body `{"message":"Firecrawl API","documentation_url":"https://docs.firecrawl.dev"}`, not a Railway fallback. Verified repeatedly across multiple redeploys during testing, not a one-time check.
- **Healthcheck Timeout:** `120` seconds. This service depends on RabbitMQ and Postgres being healthy first, give it real time before assuming failure.

### `poetic-wonder`, `observant-dream`, `independent-cat`
- **No healthcheck.** None of these serve a meaningful HTTP endpoint for Railway's healthcheck mechanism to probe (RabbitMQ's management HTTP API exists but isn't exposed here, matching how this project has always skipped healthchecks for non-HTTP-primary internal services like Postgres and Umami's valkey). Rely on `restartPolicyType = "always"` instead.

### `Redis`
- No public port exposed, no healthcheck needed (internal service only)

---

## 3. Variable Descriptions (Add to EVERY variable)

### `firecrawl-railway` (api) Variables

| Variable | Value | Mark Optional? | Description |
|----------|-------|-----------------|-------------|
| `HOST` | `0.0.0.0` | No | Binds the server to all network interfaces so Railway's edge can route to it. |
| `PORT` | `3002` | No | Port Railway routes external traffic to. Must be an explicit Railway variable, this project has confirmed the hard way on multiple prior templates that a Dockerfile-only default alone doesn't reliably get picked up by Railway's edge routing. |
| `REDIS_URL` | `${{Redis.REDIS_URL}}` | No | Redis connection string for the job queue and cache. Confirmed live: resolves to `redis://default:<password>@redis.railway.internal:6379`. |
| `REDIS_RATE_LIMIT_URL` | `${{Redis.REDIS_URL}}` | No | Same Redis instance, used specifically for rate limiting. |
| `NUQ_RABBITMQ_URL` | `amqp://${{observant-dream.RAILWAY_PRIVATE_DOMAIN}}:5672` | No | RabbitMQ connection string. Confirmed live: resolves to `amqp://observant-dream.railway.internal:5672`. **Critical, confirmed via Firecrawl's own docker-compose: the API container hard-depends on this being reachable to start at all.** |
| `PLAYWRIGHT_MICROSERVICE_URL` | `http://${{poetic-wonder.RAILWAY_PRIVATE_DOMAIN}}:3000/scrape` | No | Internal URL of the Playwright rendering service. Confirmed live: resolves to `http://poetic-wonder.railway.internal:3000/scrape`. |
| `POSTGRES_HOST` | `${{independent-cat.RAILWAY_PRIVATE_DOMAIN}}` | No | Internal hostname for the dedicated nuq-postgres queue backend. Confirmed live: resolves to `independent-cat.railway.internal`. |
| `POSTGRES_PORT` | `5432` | No | Port the dedicated Postgres listens on. |
| `POSTGRES_USER` | `firecrawl` | **Yes** | Username for the dedicated Postgres. Must match the postgres service's own `POSTGRES_USER` exactly, confirmed matching live on both services. |
| `POSTGRES_PASSWORD` | `${{secret(32)}}` (this is the one service where it generates the real value, `independent-cat` references it, see below) | No | Password for the dedicated Postgres. |
| `POSTGRES_DB` | `postgres` | **Yes** | Database name. **Must be exactly `postgres`, confirmed via a real deploy crash: `pg_cron` is hardcoded to only work in a database literally named `postgres`** (`cron.database_name = 'postgres'` baked into the image), using any other name silently aborts the entire nuq schema init script, not just the pg_cron extension. Must match the postgres service's own `POSTGRES_DB` exactly. |
| `USE_DB_AUTHENTICATION` | `false` | **Yes** | Whether Supabase-based API authentication is enabled. **Confirmed via Firecrawl's own official docs that this is currently not configurable for self-hosted instances at all**, do not imply it can be turned on. |
| `BULL_AUTH_KEY` | Literal generated value, **not** `${{secret(32)}}`, see note below | No | Secures the Bull queue admin dashboard at `/admin/<key>/queues`. Confirmed live and working via a real request returning `200`. Firecrawl's own docs explicitly warn against leaving this at its documented default (`CHANGEME`) on any publicly-reachable deployment. |

**Note on `POSTGRES_PASSWORD` and `BULL_AUTH_KEY`:** on the live test instance, both were set as literal, pre-generated values rather than `${{secret(32)}}`, because this project has repeatedly confirmed (9Router, Qdrant, pgvector) that `${{secret()}}` re-evaluates to a *different* value on every CLI read, unreliable for ad-hoc testing. For the actual published template, `${{secret(32)}}` is the right choice for `BULL_AUTH_KEY` (only used on one service) and for `firecrawl-railway`'s own `POSTGRES_PASSWORD`. **Critical: do NOT also put `${{secret(32)}}` on `independent-cat`'s `POSTGRES_PASSWORD`, that generates a second, different random value, not the same one.** Instead, reference `firecrawl-railway`'s resolved value directly with `${{firecrawl-railway.POSTGRES_PASSWORD}}`, the same cross-service reference pattern used for `DATABASE_URL` elsewhere in this project. This guarantees the two stay in sync regardless of what the generated value actually is.

### `poetic-wonder` (playwright) Variables

| Variable | Value | Mark Optional? | Description |
|----------|-------|-----------------|-------------|
| `PORT` | `3000` | No | Internal port the Playwright rendering service listens on. No public domain needed, confirmed live: this service has no `RAILWAY_PUBLIC_DOMAIN` variable at all, only `firecrawl-railway` connects to it over the private network. |

### `observant-dream` (rabbitmq) Variables

No custom variables needed, confirmed live: this service has zero application-level variables beyond Railway's own auto-injected ones. RabbitMQ's default guest/guest credentials are fine for internal-only, private-network access (not exposed publicly). If hardening further, document a real `RABBITMQ_DEFAULT_USER`/`RABBITMQ_DEFAULT_PASS` pair here and update `NUQ_RABBITMQ_URL` on `firecrawl-railway` to match.

### `independent-cat` (postgres) Variables

| Variable | Value | Mark Optional? | Description |
|----------|-------|-----------------|-------------|
| `POSTGRES_USER` | `firecrawl` | **Yes** | Must match `firecrawl-railway`'s own `POSTGRES_USER` exactly, confirmed matching live. |
| `POSTGRES_PASSWORD` | `${{firecrawl-railway.POSTGRES_PASSWORD}}` (a cross-service reference, **not** its own `${{secret(32)}}`) | No | Must match `firecrawl-railway`'s value exactly, referencing it directly guarantees this rather than generating a second independent secret. |
| `POSTGRES_DB` | `postgres` | **Yes** | **Must be exactly `postgres`**, same pg_cron constraint as above. Must match `firecrawl-railway`'s own `POSTGRES_DB` exactly, confirmed matching live. |

### `Redis` Variables (Railway's standard managed Redis plugin)

| Variable | Value | Mark Optional? | Description |
|----------|-------|-----------------|-------------|
| `REDIS_URL` | Auto-set by Railway's plugin, leave as is | No | Standard internal connection string, confirmed live and referenced directly by `firecrawl-railway`'s `REDIS_URL`/`REDIS_RATE_LIMIT_URL` above. |
| `REDIS_PUBLIC_URL` | Auto-set by Railway's plugin | No | Public/external connection string. Confirmed live this shows as incomplete (`redis://default:<password>@:`) until a TCP Proxy is added under Settings → Networking, same pattern already documented for this project's pgvector template. Not needed for this template's own internal use. |
| `REDISHOST` | `${{RAILWAY_PRIVATE_DOMAIN}}` | No | Internal hostname. |
| `REDISPORT` | `6379` | No | Port Redis listens on internally. Confirmed live, already filled in. |
| `REDISUSER` | `default` | No | Redis username. |
| `REDISPASSWORD` / `REDIS_PASSWORD` | Whatever Railway's plugin actually prefills, verify live, don't assume a specific value | No | Auto-generated password. |

---

## 4. Secrets That Must Use `${{secret()}}`

For the actual published template (not ad-hoc CLI testing, see the note in section 3 above):

| Variable | Template Syntax |
|----------|-----------------|
| `BULL_AUTH_KEY` | `${{secret(32)}}` |
| `POSTGRES_PASSWORD` (on `firecrawl-railway` only, `independent-cat` references it via `${{firecrawl-railway.POSTGRES_PASSWORD}}` instead) | `${{secret(32)}}` |
| `REDISPASSWORD` / `REDIS_PASSWORD` | Whatever Railway's plugin already prefilled, verify live, don't assume a length |

---

## 5. Volumes

**Required on `independent-cat` only.** Mount a Railway Volume to `/var/lib/postgresql/data` (confirmed live, already correctly mounted there). `Redis` and `observant-dream` get no volume, matching Firecrawl's own official configuration exactly, losing in-flight queue state on a restart is an accepted upstream tradeoff.

---

## 6. Known Troubleshooting

- **No public API authentication is possible right now, confirmed via Firecrawl's own official docs, not a template gap:** self-hosted instances can't currently configure the Supabase-based DB authentication mode. Document this with real urgency, same category as Windmill's default-login issue found earlier in this project, anyone with the domain can call the API.
- **`POSTGRES_USER`/`PASSWORD`/`DB` must match exactly between `firecrawl-railway` and `independent-cat`:** these are two independently-set variables on two different services, not an auto-injected reference like Railway's own Postgres plugin provides. A mismatch here is a very plausible real deploy-failure cause, verify carefully on first real deploy.
- **A one-time `ECONNREFUSED` crash after a redeploy is expected, self-healing behavior, not a bug:** since all four GitHub-connected services share one repo, any push redeploys all four simultaneously, with no guaranteed ordering. If `firecrawl-railway` starts before `independent-cat` is fully ready, the harness hard-crashes (it has no retry/backoff for this specific case) and Railway's own restart policy (`ON_FAILURE`, up to 10 retries) brings it back once Postgres is actually reachable. Confirmed this recovers correctly via a real occurrence during authoring, don't chase this as a bug if it appears once in deployment history right after a redeploy, only investigate if it recurs repeatedly or doesn't self-heal within a minute or two.
- **Real crash hit and fixed during authoring, two compounding bugs, worth understanding both:** (1) `ghcr.io/firecrawl/nuq-postgres`'s published image turned out to be stale relative to Firecrawl's own source (its init script was missing a table the pinned `firecrawl:2.11.164` requires, confirmed via `relation "nuq.queue_crawl_finished" does not exist` in real logs), fixed by building `Dockerfile.postgres` from source (`postgres:17` + `pg_cron` + a `nuq.sql` pulled directly from Firecrawl's repo) instead of pulling the possibly-outdated published image. (2) Separately, using `POSTGRES_DB=firecrawl` instead of matching upstream's real default (`postgres`) broke `pg_cron`'s hardcoded `cron.database_name = 'postgres'` requirement, which **silently aborted the entire init script**, not just the one extension statement, meaning zero tables got created at all. Both required deleting and recreating the Postgres volume to actually take effect, since `docker-entrypoint-initdb.d` scripts only run once, on a genuinely empty data directory. If re-verifying this template later, re-pull `nuq.sql` from the current `firecrawl/firecrawl` repo to stay in sync with whatever `api` version is pinned at that time.
- **The most likely cause of the 75% success rate on the existing popular Firecrawl template, confirmed via research, not guessed:** it uses unofficial third-party images (`bonkboykz/*`) and omits RabbitMQ entirely, despite the API container hard-depending on it. This template fixes both.
- **`railway.toml` deliberately does not exist in this repo:** four services share one repo with four different Dockerfiles. Set Dockerfile Path and healthcheck per-service in the dashboard, never add a `railway.toml` back without scoping it very carefully, since it would apply to all four.
- **RabbitMQ pinned to a newer major version (4.3.4) than Firecrawl's own compose example (an unversioned "3-management"):** AMQP 0-9-1 protocol compatibility is stable across RabbitMQ major versions, but if a real compatibility issue ever surfaces, falling back to a 3.x tag is the documented mitigation, update `Dockerfile.rabbitmq`.

---

## 7. Post-Deploy Steps

After the template is published, test-deploy from a fresh Railway account (incognito window) and verify:

1. No "needs configuration" prompts appear for any variable.
2. All five services come online, give the stack real time (2+ minutes), the API genuinely depends on RabbitMQ and Postgres being healthy first.
3. Copy the real `BULL_AUTH_KEY` and confirm `/admin/<key>/queues` loads.
4. Send a real scrape request to `/v1/scrape` with a plain static URL and confirm clean markdown comes back, not just a `200`.
5. Send a scrape request to a page known to require JavaScript rendering, confirming the Playwright service is genuinely wired up, not just that basic scraping works.
6. Redeploy the stack once after a successful scrape and confirm everything comes back up healthy and a scrape still works afterward, the real proof this architecture is more reliable than a partial one.
