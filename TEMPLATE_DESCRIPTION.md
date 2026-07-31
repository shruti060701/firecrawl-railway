## Template Titles

**Railway Title:** `Firecrawl` (plain name only, this field controls the URL slug)
**Railway Description:** `Firecrawl [Jul '26] (Web Scraping & Crawling API for LLMs) Self Host`
**Spreadsheet Title:** `Firecrawl (Open-Source Web Scraping & Data Extraction API for AI)`
**GitHub Description:** `Firecrawl: open-source web scraping and crawling API that turns websites into LLM-ready markdown. Deploy on Railway with one click.`

---

![Firecrawl scrape result showing clean markdown extracted from a webpage](https://res.cloudinary.com/dt8h4kuxe/image/upload/v1746791300/firecrawl-banner.png "Hosting Firecrawl on Railway")

# Deploy and Host Self-Hosted Firecrawl (Open-Source Web Scraping API) on Railway

Firecrawl is the open-source API that turns any website into clean markdown, HTML, or structured JSON, built specifically for feeding LLMs real web content. Scrape single pages, crawl entire sites, or extract structured data, with JavaScript rendering handled automatically.

## About Hosting Firecrawl Open-Source Software on Railway (Self-Hosted Firecrawl Template)

Self-hosting Firecrawl means your scraping infrastructure and extracted content stay on infrastructure you control, not passed through a third party that sees every site you scrape. Railway provisions the complete real Firecrawl stack, wired together automatically.

## Why Deploy Firecrawl, the Reliable Self-Hosted Alternative on Railway (Railway Free Trial)

Firecrawl Cloud's Standard plan runs about $83/month for 100,000 credits, with credits that don't roll over. Structured extraction is billed separately on top, often pushing a Standard-plus-extraction setup to $172-188/month minimum. Self-hosted Firecrawl on Railway costs a flat infrastructure fee regardless of scrape volume. Railway's $5 free trial covers your first month.

### Railway vs Other Hosting Providers and VPS for Firecrawl Self Hosting

| Provider          | What You Get with Railway           | What You Get with the Other Provider     |
| ----------------- | ------------------------------------ | ----------------------------------------- |
| **DigitalOcean**  | Auto-provisioned volumes, zero server maintenance | Raw droplets you patch, secure, and back up yourself |
| **AWS**           | Simple usage-based billing, no ECS/RDS maze | Manual container orchestration, security groups, surprise egress fees |
| **Hetzner**       | One-click deploy, instant rollback | Cheap hardware but you own the OS, backups, and TLS |

## Common Use Cases for Hosted Firecrawl

- **RAG pipelines needing real web content**: Feed an LLM's context window clean, current markdown instead of stale training data.
- **AI agents that browse the web**: Give an agent a reliable way to read a webpage's real content, JavaScript-rendered pages included.
- **Competitive monitoring**: Crawl competitor sites on a schedule and extract structured pricing or feature data.
- **Content aggregation**: Pull articles, listings, or documentation from multiple sources into a consistent markdown format.
- **Research and data collection**: Extract structured data from many pages without hand-writing a scraper per site.

![Firecrawl crawl job showing multiple pages processed into structured data](https://res.cloudinary.com/dt8h4kuxe/image/upload/v1746791301/firecrawl-features.png "Firecrawl crawl and extraction results")

## Dependencies for Firecrawl Docker Hosted on Railway

Firecrawl needs Redis for its job queue and rate limiting, RabbitMQ as its message broker (a hard dependency in Firecrawl's current architecture), a dedicated Postgres database for the job queue backend, and a separate Playwright service for rendering JavaScript-heavy pages.

### Deployment Dependencies for Managed Firecrawl Service (Web Scraping API)

This template provisions all five real services Firecrawl's own current official docker-compose specifies, wired together over Railway's private network. Nothing is simplified away compared to Firecrawl's own reference architecture.

### Implementation Details for Firecrawl (Using Firecrawl Official Docker Images)

The template deploys `ghcr.io/firecrawl/firecrawl:2.11.164` for the API (Firecrawl's own official image, not a third-party rebuild) and Firecrawl's official Playwright image pinned by digest (it publishes no numbered version tags upstream). The Postgres queue backend is built from source instead of pulling the published `nuq-postgres` image, confirmed via a real deploy crash that the published image was stale relative to Firecrawl's own current schema, building from source keeps it in sync with the pinned API version the same way Firecrawl's own docker-compose does by default. The most popular existing Railway Firecrawl template uses unofficial images and omits RabbitMQ entirely, despite the API container hard-depending on it, the most likely explanation for that template's real-world 75% deploy success rate.

## Environment Variables Reference for Firecrawl on Railway

| Variable | Description | Value |
|----------|-------------|-------|
| `REDIS_URL` | Redis connection string for the job queue and cache. | `redis://${{Redis.REDIS_URL}}` |
| `REDIS_RATE_LIMIT_URL` | Redis connection used specifically for rate limiting. | Same as `REDIS_URL` |
| `NUQ_RABBITMQ_URL` | RabbitMQ connection string, a hard dependency for the API to start. | `amqp://${{rabbitmq.RAILWAY_PRIVATE_DOMAIN}}:5672` |
| `PLAYWRIGHT_MICROSERVICE_URL` | Internal URL of the Playwright rendering service. | `http://${{playwright.RAILWAY_PRIVATE_DOMAIN}}:3000/scrape` |
| `POSTGRES_HOST` / `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | Connection details for the dedicated nuq-postgres queue backend. | See composer checklist |
| `USE_DB_AUTHENTICATION` | Whether Supabase-based API auth is enabled. Firecrawl's own docs confirm this isn't currently possible for self-hosted instances. | `false` |
| `BULL_AUTH_KEY` | Secures the Bull queue admin dashboard. Auto-generated per deploy, Firecrawl's own docs explicitly warn against leaving this at its documented default. | `${{secret(32)}}` |
| `PORT` | Port Railway routes external traffic to on the API service. | `3002` |

## How Does Firecrawl Compare Against Other Web Scraping Platforms

### Firecrawl vs Apify
* **Pricing:** Firecrawl self-hosted has no per-credit fee; Firecrawl Cloud's Standard plan already runs ~$83/month before extraction costs, and Apify follows a similar usage-metered model.
* **LLM-focused output:** Firecrawl is purpose-built for clean markdown for LLMs; Apify is a broader scraping platform not optimized for that format.

### Firecrawl vs a Custom Scraper Stack
* **Time to working scraper:** Firecrawl handles JS rendering, rate limiting, and queueing out of the box; a custom stack means building all of that yourself.
* **Maintenance:** Firecrawl's team maintains compatibility with modern anti-bot patterns; a custom scraper needs ongoing upkeep as sites change.

### Firecrawl vs ScrapingBee
* **Self-hosting:** Firecrawl can run entirely on your own infrastructure; ScrapingBee is API-only with no self-hosted option.
* **Data control:** Self-hosted Firecrawl means scraped content never leaves infrastructure you control.

## How to Use Firecrawl (the Open-Source Web Scraping API)?

Deploy the template, copy your `BULL_AUTH_KEY`, and send a scrape request to your domain's `/v1/scrape` endpoint with a target URL to get clean markdown back.

## How to Self Host Firecrawl on Other VPS Services (Firecrawl Self Hosting Guide)

### Clone the Repository
Clone `github.com/firecrawl/firecrawl`.

### Install Dependencies
Docker, plus Redis, RabbitMQ, and a Postgres database, Firecrawl's docker-compose provisions all of these.

### Configure Environment Variables
Set `REDIS_URL`, `NUQ_RABBITMQ_URL`, `PLAYWRIGHT_MICROSERVICE_URL`, and the `POSTGRES_*` variables before starting the containers.

### Start the Firecrawl Application
Run `docker compose build && docker compose up`, or run each service's container individually with matching environment variables.

## Official Pricing of Firecrawl (Firecrawl Pricing)

Firecrawl's core is AGPLv3 licensed and free to self-host, with no credit or request limits. Firecrawl Cloud is a separate managed option starting at $16/month for the Hobby plan.

## Firecrawl Cloud vs Self Hosted Comparison (Pricing, Features, Costs, and More)

Firecrawl Cloud handles infrastructure and Fire-engine's advanced anti-bot features for a credit-based fee. Self-hosting on Railway gives you the same open-source scraping engine at a flat cost, without Fire-engine's advanced IP-block and robot-detection handling, unavailable to self-hosted instances.

### Monthly Cost of Self Hosting Firecrawl on Railway

Typical cost: $15-30/month for all five services together, scaling up with scraping volume and concurrent Playwright pages.

### System Requirements for Hosting Firecrawl on a VPS

Minimum: 2 shared vCPU, 4GB RAM total across services. The Playwright service benefits most from extra CPU and memory, browser rendering is the heaviest part of the stack.

## Frequently Asked Questions (FAQs)

### What is Firecrawl self hosted?
An open-source API that turns websites into clean markdown or structured data for LLMs, deployed on infrastructure you control instead of Firecrawl Cloud.

### How much does Firecrawl self hosting cost on Railway?
Typically $15-30/month total for all five services combined, with no per-credit or per-request fees.

### Is Firecrawl free to use?
Yes, the core is AGPLv3 open source and free to self-host indefinitely. Firecrawl Cloud is a separate paid option starting at $16/month.

### Does this template require API authentication?
No, and it can't right now. Firecrawl's own official docs confirm self-hosted instances can't currently configure the Supabase-based auth mode. Put it behind your own auth layer if that matters for your deployment.

### Why does this template have 5 services when other Firecrawl templates have fewer?
Because Firecrawl's current architecture actually requires them. The API container hard-depends on RabbitMQ specifically, missing it is the most likely reason a widely-used alternative Firecrawl template only achieves a 75% deploy success rate.

### Where can I download Firecrawl?
Source code is at `github.com/firecrawl/firecrawl`, with Docker images published to `ghcr.io/firecrawl/*`. This template pulls specific verified versions automatically.
