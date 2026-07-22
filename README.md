# BetterAsk

**AI prompt autocorrect for ChatGPT, Claude, Perplexity, and Gemini.**

[![CI](https://github.com/unevil-warden/betterask/actions/workflows/ci.yml/badge.svg)](https://github.com/unevil-warden/betterask/actions/workflows/ci.yml)

BetterAsk is a Chrome extension that detects vague prompts before you send them, suggests clearer versions, learns from your editing patterns, and audits AI responses after they arrive.

## Why It Matters

Vague prompts create avoidable follow-up messages, inconsistent output, and wasted time. BetterAsk adds a lightweight quality check directly inside the AI tools people already use—without requiring a BetterAsk account or backend.

## Engineering Highlights

- Manifest V3 extension built with React, TypeScript, and Vite
- Cross-site content-script integration for four independently changing AI products
- Shadow DOM UI isolation to avoid host-page style conflicts
- Local-first persistence with export, import, and complete deletion controls
- Optional OpenAI-compatible API mode with no BetterAsk server in the data path
- End-to-end Chromium smoke test covering extension registration, UI pages, content injection, and prompt replacement

---

## Quick Start

```bash
cd betterask
npm install
npm run build
```

Then in Chrome:
1. Go to `chrome://extensions`
2. Enable Developer Mode (top right)
3. Click "Load Unpacked"
4. Select the `betterask/dist/` folder

---

## How It Works

1. You type a rough prompt in ChatGPT, Claude, Perplexity, or Gemini
2. BetterAsk detects if it's vague or missing key context
3. A green **✨ fix ask** pill appears near the input
4. Click it — BetterAsk shows the original, an improved version, and why it helps
5. Click **Use Better Ask** to replace your text
6. BetterAsk saves the event locally for your dashboard

## Architecture

```mermaid
flowchart LR
  A["AI site prompt box"] --> B["Content detector"]
  B --> C["Local heuristics"]
  C --> D["Isolated suggestion UI"]
  C -. "optional" .-> E["User-configured LLM API"]
  D --> F["Prompt replacement"]
  D --> G["Chrome local storage"]
  G --> H["Rules and usage dashboard"]
```

The content layer detects supported editors and mounts an isolated interface. Shared modules score and improve prompts, apply saved rules, audit responses, and persist data locally. API enhancement is optional and uses only the endpoint configured by the user.

---

## Features (Phase 1)

| Feature | Status |
|---------|--------|
| Prompt detection (vague/weak) | ✅ |
| Local heuristic improvement (no API needed) | ✅ |
| API-enhanced improvement (OpenAI-compatible) | ✅ |
| Floating "fix ask" pill | ✅ |
| Suggestion card with edit | ✅ |
| Accept / Edit / Reject / Save Rule | ✅ |
| Local prompt event storage | ✅ |
| Saved rules (manual) | ✅ |
| Rules applied to suggestions | ✅ |
| Usage dashboard | ✅ |
| Response audit (local heuristic) | ✅ |
| Response audit (API-powered) | ✅ |
| Pattern learning (rule suggestions) | ✅ |
| Settings page | ✅ |
| Export / Import memory | ✅ |
| Delete all memory | ✅ |

---

## Supported Sites

- chatgpt.com
- claude.ai
- perplexity.ai
- gemini.google.com

---

## Privacy

- **No backend.** All data stays in `chrome.storage.local` by default.
- **No analytics.** No third-party tracking.
- **API keys** are stored locally and never sent to BetterAsk servers.
- **API mode** is opt-in. When enabled, prompts are sent to your configured endpoint only.
- Use **Export Memory** (Settings → Privacy) to download your data as JSON.
- Use **Delete All Memory** to wipe all stored events and rules.

---

## Known Limitations

- **DOM selectors break.** AI sites update their HTML regularly. Selectors are isolated in `src/content/detector.ts` and `src/content/dom.ts` so they're easy to update when that happens.
- **Token/time savings are estimates.** The dashboard uses `characters / 4` to approximate tokens and `1.5 minutes per avoided follow-up` as a configurable default. These are rough proxies, not measurements.
- **Response auditing is not a guarantee of truth.** The local audit uses heuristics. The API audit uses an LLM. Both can be wrong.
- **A second model can still be wrong.** Second opinion mode reduces hallucination risk but does not eliminate it.
- **Contenteditable replacement.** `document.execCommand` is deprecated but still works in most browsers. ProseMirror/Quill editors may need site-specific handling if the fallback breaks.
- **Shadow DOM pointer-events.** The floating UI uses a shadow root for CSS isolation. If clicks don't register on some sites, it may need tuning in `src/content/index.tsx`.

---

## Project Structure

```
src/
  background/     — Service worker (background.js)
  content/        — Injected into AI sites
    detector.ts   — DOM detection (update selectors here when sites change)
    dom.ts        — Site-specific helpers
    floating-ui   — The "✨ fix ask" pill and suggestion card
    response-audit-ui — Post-response overlay
  popup/          — Extension popup
  options/        — Settings page
  dashboard/      — Local analytics dashboard
  shared/         — All business logic
    heuristics.ts — Local pattern-matching (works without API)
    improve.ts    — Orchestrates heuristic + API improvement
    api.ts        — OpenAI-compatible API calls
    learning.ts   — Pattern detection for rule suggestions
    responseAudit — Local + API response scoring
    reports.ts    — Aggregates events into UsageReport
    storage.ts    — chrome.storage.local wrapper
    types.ts      — All TypeScript types
```

---

## Development

```bash
npm run dev       # watch mode (rebuilds on change)
npm run build     # production build
npm run type-check  # TypeScript checks without building
npm run test:smoke # Chromium end-to-end smoke test (run after build)
```

After `npm run dev` or `npm run build`, reload the extension in `chrome://extensions` to pick up changes.

## Validation

Pull requests and pushes to `main` run TypeScript checks, a production build, and the Chromium extension smoke test through GitHub Actions.

## Deploy the Landing Page

The included `Dockerfile` serves the landing page and extension download on Railway or any Docker-compatible host. The container listens on the platform-provided `PORT` and exposes `/health` for health checks.

---

## Build Phases

- **Phase 1 (this):** Local MVP — heuristics, rules, dashboard, no backend
- **Phase 2:** API-enhanced rewriting + response audit improvements
- **Phase 3:** Team features, optional backend, shared rules
- **Phase 4:** Enterprise — SSO, RBAC, audit logs, SOC2 path
