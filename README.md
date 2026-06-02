# Cracked or Wack 💼

A competitive, gamified resume ranking platform built for the **Chicago Booth MBA cohort**. Students upload their professional credentials and face off in anonymous head-to-head voting matchups. Every vote shifts Elo ratings, generating a live leaderboard of the cohort's most "cracked" candidates.

Built as a capstone project for the Full-Stack App & AI Development course at Chicago Booth.

---

## Features

- **AI-Powered Profile Generation** — Upload a resume PDF and GPT-4.1 automatically extracts name, work history, education, flex stat, and grindset quote
- **Elo Rating System** — Chess-style Elo algorithm (K=32) recalculates after every vote; upsets against higher-ranked opponents yield larger swings
- **Head-to-Head Voting** — Animated matchup cards with real-time Elo gain/loss floats, trash-can loser animation, flame winner animation, and blind mode (hide identities to judge credentials only)
- **Company Logos** — Automated domain lookup at profile creation; logos served through a Rails proxy with coloured-initial fallbacks
- **Achievement Badges** — Auto-awarded: 🥊 First Blood, 🔥 On a Tear, 👑 King Slayer, 💀 Upset Special, 🏆 Top Dog
- **Leaderboard** — Filterable by program (MBA / MiM / MiF / PhD) with weekly Elo movement indicators
- **Profile Claim** — Bulk-uploaded profiles can be claimed by the subject after signing up
- **Anonymous Roast Board** — Per-profile comment section for anonymous one-liners, admin-moderated
- **Admin Panel** — Manage profiles, reset Elo ratings, toggle claimable status, promote/demote admins
- **Shareable Profile Cards** — Open Graph meta tags for rich previews on Slack, iMessage, and LinkedIn
- **Bulk Upload** — Drop multiple PDFs at once; AI creates a full profile for each

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Ruby on Rails 8.1 |
| Database | PostgreSQL 16 |
| Frontend | Hotwire / Turbo, vanilla JS |
| File Storage | ActiveStorage (local disk) |
| AI | OpenAI GPT-4.1-mini via prepend.me proxy |
| Logo API | icon.horse (proxied through Rails) |
| Domain Lookup | Clearbit Autocomplete API |
| Runtime | Ruby 3.4 |

---

## Local Setup

### Prerequisites

- Ruby 3.4+
- PostgreSQL (or use the bundled private cluster setup below)

### 1. Install dependencies

```bash
bundle install
```

### 2. Configure environment

Copy the example and fill in your keys:

```bash
cp .env.example .env
```

`.env` variables:

```
OPENAI_API_KEY=your_prepend_me_token
OPENAI_API_BASE=https://prepend.me/api.openai.com/v1/
```

### 3. Start PostgreSQL (Codespaces / no system Postgres)

The repo uses a private PostgreSQL cluster stored in `tmp/pgdata`:

```bash
/usr/lib/postgresql/16/bin/pg_ctl \
  -D tmp/pgdata \
  -l tmp/pgdata/logfile \
  -o "-p 5433 -k tmp/pgrun" \
  start
```

If `tmp/pgdata` doesn't exist yet, initialise it first:

```bash
mkdir -p tmp/pgdata tmp/pgrun
/usr/lib/postgresql/16/bin/initdb -D tmp/pgdata --username=codespace --auth=trust
```

### 4. Create and migrate the database

```bash
bin/rails db:create db:migrate
```

### 5. Start the server

```bash
bin/rails server
```

Visit [http://localhost:3000](http://localhost:3000).

---

## Backfill tasks

After initial setup, run these once to populate derived data:

```bash
# Fetch company domains for existing work experience entries
bin/rails portfolios:backfill_domains

# Rebuild Elo history from existing matchups
bin/rails portfolios:backfill_elo_snapshots
```

---

## Admin access

Grant admin rights via the Rails console:

```bash
bin/rails runner "User.find_by(email: 'you@example.com').update!(admin: true)"
```

Then visit `/admin`.

---

## Project structure highlights

```
app/
  controllers/
    admin/          — Admin panel (dashboard, portfolios, users)
    matchups_controller.rb
    portfolios_controller.rb
    roasts_controller.rb
    logos_controller.rb   — Proxies company logos from icon.horse
  models/
    portfolio.rb    — Elo, achievements, win streak, weekly change
    matchup.rb      — Vote record + after_create Elo recalculation
    elo_snapshot.rb — Historical Elo for sparkline charts
    roast.rb        — Anonymous profile comments
  services/
    elo_calculator.rb      — K=32 Elo calculation
    ai_resume_parser.rb    — GPT-4.1 resume extraction
    domain_lookup_service.rb — Clearbit company → domain
  helpers/
    application_helper.rb  — Elo sparkline SVG, company avatars
lib/
  tasks/
    backfill_domains.rake
    backfill_elo_snapshots.rake
```

---

## License

MIT
