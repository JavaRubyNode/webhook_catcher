# WebhookCatcher

Real-time webhook inspector (Webhook.site style) built with **Ruby on Rails 8**, **Hotwire**, **Sidekiq**, and **PostgreSQL `jsonb`**.

Generate a unique endpoint — no login — point any provider at it, and watch requests appear instantly in the browser.

## Architecture

```mermaid
flowchart LR
  WH[Webhook Client] -->|POST /hooks/:token| RA[rack-attack]
  RA --> API[HooksController]
  API -->|202 Accepted| WH
  API -->|enqueue| SK[Sidekiq / Redis]
  SK --> SVC[Webhooks::PersistRequest]
  SVC --> DB[(PostgreSQL jsonb)]
  SVC -->|Turbo Streams broadcast| AC[ActionCable]
  AC --> BR[Browser Inspector]
  BR -->|Turbo Frame click| DET[Request Details Panel]
```

### Why this design?

| Decision | Rationale |
|---|---|
| **Sidekiq on ingest** | The public hook must answer fast (`202`) under burst traffic. Persistence, indexing, and broadcasts stay off the request thread. |
| **Turbo Streams over polling/SPA** | Server-rendered HTML updates over ActionCable — no custom WS protocol, minimal JS, instant list updates without a React/Vue SPA. |
| **`jsonb` + `_raw` wrap** | Queryable structured payloads when JSON is valid; non-JSON bodies are stored as `{ "_raw": "..." }` without rejecting senders. |
| **rack-attack** | Protects the unauthenticated ingest URL (60/min per IP, 120/min per token). |

## Stack

- Ruby **3.3.10** · Rails **8.1**
- PostgreSQL · Redis · Sidekiq
- Hotwire (Turbo Frames/Streams + ActionCable) · Stimulus · Tailwind CSS
- rack-attack · RSpec

## Quick start (Docker)

```bash
docker compose up --build
```

Open:

- Home: http://localhost:3000
- Demo inspector (seeded): http://localhost:3000/e/demo-webhook-catcher
- Demo ingest URL: `http://localhost:3000/hooks/demo-webhook-catcher`

### Send a test webhook

```bash
curl -i -X POST http://localhost:3000/hooks/demo-webhook-catcher \
  -H 'Content-Type: application/json' \
  -d '{"event":"invoice.paid","amount":4200}'
```

Expected: `HTTP/1.1 202 Accepted` and a new row in the inspector **without reloading**.

Non-JSON body (stored as `_raw`):

```bash
curl -i -X POST http://localhost:3000/hooks/demo-webhook-catcher \
  -H 'Content-Type: text/plain' \
  -d 'hello=webhook'
```

## Local development (without Docker app image)

Requirements: PostgreSQL, Redis, Ruby 3.3.10.

```bash
cp .env.example .env   # optional
bundle install
bin/rails db:prepare db:seed
bin/dev                # or: redis-server & bundle exec sidekiq & bin/rails s
```

Sidekiq Web UI (development only): http://localhost:3000/sidekiq

## Tests

```bash
bundle exec rspec
```

SimpleCov enforces **100% line and branch coverage** on Ruby domain code (`app/models`, `controllers`, `services`, `jobs`, `helpers`, `mailers`). The suite fails locally and in CI if coverage drops.

Open the HTML report after a run:

```bash
open coverage/index.html   # or: xdg-open coverage/index.html
```

Notes:
- Stimulus controllers are covered by **system specs** (Capybara + headless Chrome), not by SimpleCov (which measures Ruby only).
- `rack-attack` is exercised via tagged request specs (429 + `Retry-After`).


## Key endpoints

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/` | Landing — generate endpoint |
| `POST` | `/endpoints` | Create tokenized endpoint |
| `GET` | `/e/:token` | Live inspector |
| `GET` | `/e/:token/requests/:id` | Turbo Frame details |
| `*` | `/hooks/:token` | Public ingest → `202` + Sidekiq |

## Project layout (domain)

```
app/models/endpoint.rb
app/models/webhook_request.rb
app/services/webhooks/body_normalizer.rb
app/services/webhooks/persist_request.rb
app/jobs/process_webhook_job.rb
app/controllers/hooks_controller.rb
```

## License

MIT — portfolio / educational project.
