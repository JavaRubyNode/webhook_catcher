# WebhookCatcher — Design Spec

**Date:** 2026-12-10  
**Status:** Approved for planning  
**Stack:** Ruby 3.3.10 · Rails 8.1.3 · PostgreSQL · Redis · Sidekiq · Hotwire · Stimulus · Tailwind CSS · rack-attack · RSpec · Docker

## 1. Product Summary

WebhookCatcher is a public portfolio project: a real-time webhook inspector (Webhook.site style). Users generate a unique tokenized URL with no login, send webhooks to it, and inspect headers/body live in the browser via Hotwire.

### Decisions locked

| Topic | Choice |
|---|---|
| Retention | **No TTL** — endpoints and requests persist until manually removed (none required in MVP) |
| Non-JSON bodies | **Normalize** — valid JSON stored as-is in `jsonb`; otherwise `{ "_raw": "<text>" }` |
| Architecture style | **Classic Rails monolith** with service objects / jobs; folder clarity without engines |
| Auth | None — possession of the endpoint token grants access to the inspector URL |

## 2. Architecture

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

**Why Sidekiq on ingest:** keep the public endpoint fast and resilient under burst traffic; persist asynchronously; isolate DB write latency from the sender’s timeout.

**Why Turbo Streams (not polling/SPA):** sub-second UI updates with server-rendered HTML, no custom WebSocket protocol, minimal JS surface, excellent for a Hotwire portfolio demo.

## 3. Data Model

### `endpoints`

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| token | string | `SecureRandom.uuid`, unique, indexed |
| created_at / updated_at | datetime | |

### `webhook_requests`

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| endpoint_id | bigint FK | indexed |
| http_method | string | GET/POST/PUT/PATCH/DELETE/… |
| headers | jsonb | filtered request headers |
| body | jsonb | parsed JSON or `{ "_raw": "..." }` |
| content_type | string | nullable |
| source_ip | string | nullable |
| created_at / updated_at | datetime | |

**Indexes**

- unique index on `endpoints.token`
- index on `webhook_requests (endpoint_id, created_at DESC)`
- GIN index on `webhook_requests.body`

**Associations:** `Endpoint has_many :webhook_requests, dependent: :destroy`

## 4. Routes & Controllers

| Method | Path | Controller#action | Purpose |
|---|---|---|---|
| GET | `/` | `HomeController#index` | Landing + CTA |
| POST | `/endpoints` | `EndpointsController#create` | Create endpoint, redirect to inspector |
| GET | `/e/:token` | `EndpointsController#show` | Inspector UI |
| GET | `/e/:token/requests/:id` | `WebhookRequestsController#show` | Turbo Frame details |
| MATCH | `/hooks/:token` | `HooksController#create` | Public ingest (POST/PUT/PATCH/DELETE; GET allowed for ping) |

CSRF: skipped for `HooksController` (external senders).

## 5. Ingestion Flow

1. `rack-attack` throttles `/hooks/*`: **60 req/min per IP** and **120 req/min per token**.
2. `HooksController` finds `Endpoint` by token → `404` if missing.
3. Capture: raw body, content-type, HTTP method, remote IP, selected headers (exclude `Cookie` / hop-by-hop noise where practical).
4. Enqueue `ProcessWebhookJob` with serializable payload.
5. Respond **`202 Accepted`** immediately with a small JSON body (`status`, optional `jid`).

### `ProcessWebhookJob`

Calls `Webhooks::PersistRequest.call(...)`.

### `Webhooks::PersistRequest`

1. Normalize body → Hash suitable for `jsonb`.
2. Create `WebhookRequest`.
3. Broadcast Turbo Stream to stream name `endpoint_<token>`:
   - `turbo_stream.prepend "webhook_requests", partial: ...`
4. Structured log: truncated token, duration, request id.

## 6. Real-time UI (Hotwire)

### Inspector layout (`/e/:token`)

- Header: hook URL + Stimulus clipboard copy
- Left: list `#webhook_requests` (Turbo Stream target)
- Right: `<turbo-frame id="request_details">` loads on list item click

### Stimulus controllers

- `clipboard_controller` — copy hook URL / JSON
- `json_viewer_controller` — pretty-print, expand/collapse nodes

### ActionCable / Turbo

Subscribe the inspector page to the endpoint-specific Turbo Stream. New rows prepend without full page reload. Optional subtle highlight CSS on new items.

## 7. Security

- `rack-attack` on ingest path; `429` + `Retry-After`
- No authentication (portfolio MVP); token entropy via SecureRandom UUID
- Sidekiq Web UI only in development by default; production gated by env credentials if enabled
- Do not store Rails session cookies as “webhook headers” from the inspector browser (ingest is a separate URL)

## 8. Seeds

`db/seeds.rb`:

- One known example endpoint (fixed token for docs/curl, e.g. `demo-webhook-catcher`)
- Five simulated `WebhookRequest`s: Stripe, GitHub, Shopify, Slack, custom/non-JSON `_raw` sample

## 9. Testing (RSpec)

- **Model:** body normalization; validations; associations
- **Request:** ingest returns 202 and enqueues job; unknown token 404; rack-attack behavior smoke-tested if feasible
- **Job:** persists record; triggers broadcast (stub/assert stream name)
- **System / request:** home creates endpoint; show frame returns details HTML

## 10. Infrastructure

Docker Compose services: `web`, `sidekiq`, `db` (PostgreSQL), `redis`.

- `Dockerfile` based on Ruby 3.3
- Entrypoint: wait for DB → `db:prepare` → start process
- README (EN or bilingual): Mermaid architecture, rationale (Sidekiq + Turbo Streams), `docker compose up`, curl examples against `/hooks/:token`

## 11. Out of Scope (MVP)

- User accounts / multi-tenancy
- Automatic TTL / retention jobs
- Payload replay / forwarding
- Search/filter UI beyond chronological list
- Horizontal multi-region deployment

## 12. Success Criteria

1. `docker compose up` boots app + postgres + redis + sidekiq.
2. Generating an endpoint from home yields a working inspector URL.
3. `curl -X POST` to `/hooks/:token` returns 202; row appears live without reload.
4. Clicking a row loads headers + formatted JSON in the side panel via Turbo Frame.
5. Seeds provide immediate demo data; RSpec suite covers models, request, and job paths.
