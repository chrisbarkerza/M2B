# M2B index

This is the My Second Brain web app for capturing, classifying and finding notes, tasks and other personal records.

## Start here

- [`AGENTS.md`](AGENTS.md) Read how capture and sync work across the app and its separate data repo.
- [`README.md`](README.md) Read the app overview and local setup.
- [`docs/index.html`](docs/index.html) Find the web app entry point.

## Repository map

- [`.codex/`](.codex/) Contains project configuration for Codex.
- [`.github/`](.github/) Contains GitHub Actions, issue templates and scripts for processing captures.
  - [`ISSUE_TEMPLATE/capture.yml`](.github/ISSUE_TEMPLATE/capture.yml) Find the form for filing something to the capture inbox.
  - [`workflows/process-capture.yml`](.github/workflows/process-capture.yml) Find what triggers processing captures.
  - [`scripts/process-capture.js`](.github/scripts/process-capture.js) Find classification and writing logic for new records.
- [`agent/`](agent/) Holds the article scraper, counter and saved output.
  - [`scraper.sh`](agent/scraper.sh) Find the Daily Maverick article scraper.
- [`docs/`](docs/) Contains the web app, styles, browser code and offline support.
  - [`js/`](docs/js/) Find app state, file browsing, Markdown parsing, sync and browser storage.
    - [`AppState.js`](docs/js/AppState.js) Find the central browser state.
    - [`DataParser.js`](docs/js/DataParser.js) Find the conversion from stored Markdown to app views.
    - [`GitHubAPI.js`](docs/js/GitHubAPI.js) Find browser-side access to the companion repo.
  - [`service-worker.js`](docs/service-worker.js) Find offline caching for the web app.
- [`sh/`](sh/) Contains local start and synchronisation scripts.
