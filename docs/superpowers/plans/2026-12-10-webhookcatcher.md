# WebhookCatcher Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (inline) or superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a real-time webhook inspector (Webhook.site style) with Rails 8, Sidekiq, Hotwire, PostgreSQL jsonb, rack-attack, RSpec, and Docker.

**Architecture:** Classic Rails monolith. Public `POST /hooks/:token` returns 202 and enqueues `ProcessWebhookJob`; `Webhooks::PersistRequest` saves jsonb and broadcasts Turbo Streams; inspector UI uses Turbo Frames + Stimulus.

**Tech Stack:** Ruby 3.3.10, Rails 8.1, PostgreSQL, Redis, Sidekiq, Hotwire/Stimulus/Tailwind, rack-attack, RSpec, Docker Compose.

## Global Constraints

- Retention: no TTL
- Non-JSON body → `{ "_raw": "<text>" }` in jsonb
- No authentication; token = `SecureRandom.uuid` (seed uses fixed `demo-webhook-catcher`)
- rack-attack: 60 req/min per IP, 120 req/min per token on `/hooks/*`
- Spec: `docs/superpowers/specs/2026-12-10-webhookcatcher-design.md`

## File Map

| Path | Responsibility |
|---|---|
| `app/models/endpoint.rb` | Tokenized endpoint |
| `app/models/webhook_request.rb` | Captured webhook |
| `app/services/webhooks/persist_request.rb` | Persist + broadcast |
| `app/services/webhooks/body_normalizer.rb` | JSON / `_raw` |
| `app/jobs/process_webhook_job.rb` | Sidekiq job |
| `app/controllers/hooks_controller.rb` | Public ingest → 202 |
| `app/controllers/endpoints_controller.rb` | Create + inspector |
| `app/controllers/webhook_requests_controller.rb` | Turbo Frame details |
| `app/controllers/home_controller.rb` | Landing |
| `config/initializers/rack_attack.rb` | Rate limits |
| `config/initializers/sidekiq.rb` | Redis config |
| `Dockerfile` / `docker-compose.yml` | Full stack |
| `README.md` | Mermaid + runbook |

---

### Task 1: Rails scaffold + gems

- [ ] Generate Rails 8 app in repo root (preserve `docs/`), PostgreSQL, Tailwind, skip default Test::Unit
- [ ] Add gems: `sidekiq`, `redis`, `rack-attack`, `rspec-rails`, `factory_bot_rails`
- [ ] Configure Sidekiq as Active Job queue adapter; mount Sidekiq::Web in development
- [ ] Commit scaffold

### Task 2: Domain models + migrations

- [ ] Create `endpoints` and `webhook_requests` with indexes (token unique, endpoint_id+created_at, GIN on body)
- [ ] Model validations + `BodyNormalizer`
- [ ] RSpec model specs
- [ ] Commit

### Task 3: Ingest path (controller + job + service)

- [ ] Routes for hooks / endpoints / requests
- [ ] `HooksController` → 202 + enqueue
- [ ] `ProcessWebhookJob` + `Webhooks::PersistRequest` (broadcast)
- [ ] rack-attack initializer
- [ ] Request + job specs
- [ ] Commit

### Task 4: Hotwire inspector UI

- [ ] Home + generate endpoint
- [ ] Inspector with Turbo Stream subscription, list, Turbo Frame details
- [ ] Stimulus `clipboard` + `json_viewer`
- [ ] Tailwind layout (clean portfolio look)
- [ ] Commit

### Task 5: Seeds, Docker, README, verification

- [ ] `db/seeds.rb` with demo token + 5 payloads
- [ ] Dockerfile + docker-compose (web, sidekiq, db, redis)
- [ ] README EN with Mermaid + curl
- [ ] Run RSpec + smoke check
- [ ] Commit

## Execution

User requested full implementation immediately → **Inline Execution** in this session.
}