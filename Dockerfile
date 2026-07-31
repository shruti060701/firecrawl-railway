FROM ghcr.io/firecrawl/firecrawl:2.11.164

# This is Firecrawl's own official image (not a third-party rebuild - the
# most popular existing Railway Firecrawl template uses unofficial images
# from a personal account and only has a 75% deploy success rate, likely
# tied to that plus a missing RabbitMQ dependency, see composer checklist).
# The api container runs the current official "harness" process, which
# handles the API server and internal workers together in one process,
# a different (newer, simpler) model than older Firecrawl versions that
# used separate worker/extract-worker containers.
ENV HOST=0.0.0.0
ENV PORT=3002

EXPOSE 3002
