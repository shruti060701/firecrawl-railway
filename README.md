# Firecrawl: Open-Source Web Scraping & Crawling API for LLMs

Deploy Firecrawl, the open-source API that turns any website into clean, LLM-ready markdown or structured data, on Railway with one click.

## Deploy on Railway

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.app/new/template)

## Features

- **Scrape, crawl, and extract**: Single-page scraping, full-site crawling, and structured data extraction from unstructured pages.
- **JavaScript rendering built in**: A dedicated Playwright service handles JS-heavy sites automatically, not an afterthought.
- **Clean output for LLMs**: Returns markdown, HTML, or structured JSON, ready to feed straight into an LLM context window.
- **Official Firecrawl code, not a third-party rebuild**: The API and Playwright services run Firecrawl's own official `ghcr.io/firecrawl/*` images. The Postgres queue backend is built from Firecrawl's own source (a published image existed but was found to be stale relative to the pinned API version during testing, building from source avoids that drift).
- **The full real architecture, not a partial one**: API, Playwright, Redis, RabbitMQ, and a dedicated Postgres queue backend, matching what Firecrawl's own current docker-compose actually requires.

## How to Use

1. Click the Deploy on Railway button above.
2. Railway automatically provisions all five services (API, Playwright, Redis, RabbitMQ, Postgres) wired together over the private network.
3. Wait for the healthcheck to pass, this stack has real startup dependencies (the API needs RabbitMQ and Postgres healthy first), give it a minute or two longer than a single-service template.
4. Copy your `BULL_AUTH_KEY` value from the API service's Variables tab.
5. Send a scrape request to your Railway domain's `/v1/scrape` endpoint with a target URL, and confirm you get real markdown back.

## Notes

- **No API authentication is possible right now, confirmed directly in Firecrawl's own official docs.** Self-hosted Firecrawl's DB-authentication mode requires Supabase, which Firecrawl's own documentation states is "not possible to configure in self-hosted instances" as of this writing. Anyone with your domain can call the API. This is an inherent, current limitation of self-hosted Firecrawl itself, not something this template can fix, put it behind your own auth layer or firewall if that matters for your use case.
- **Secure the queue admin UI.** `BULL_AUTH_KEY` gates the Bull queue dashboard at `/admin/<key>/queues`. This template auto-generates a real value, Firecrawl's own docs explicitly warn against leaving this at its documented default on any publicly-reachable deployment.
- **Why this template has more services than some others you'll find**: the most popular existing Railway Firecrawl template uses unofficial rebuilt images and skips RabbitMQ, which Firecrawl's current API container hard-depends on. That combination is the most likely explanation for its real-world 75% deploy success rate. This template uses official images and the complete real architecture instead.
- **Data persistence**: Postgres (the queue backend) has a Railway volume. Redis and RabbitMQ don't, matching Firecrawl's own official configuration, losing in-flight queue state on a restart is an accepted tradeoff upstream, not a bug in this template.

## Self-Hosting on Other Platforms

Clone the repository:
```bash
git clone https://github.com/firecrawl/firecrawl
cd firecrawl
cp .env.example .env
docker compose build
docker compose up
```

## License

Firecrawl's core is released under the AGPLv3 open-source license, free to self-host. Firecrawl also offers a managed Cloud tier starting at $16/month for the Hobby plan.

## Support

- **GitHub**: https://github.com/firecrawl/firecrawl
- **Docs**: https://docs.firecrawl.dev
- **Discord**: https://discord.gg/firecrawl
- **Issues**: https://github.com/firecrawl/firecrawl/issues
