# M2B (My Second Brain)

## Overview

- Privacy-first PWA for personal knowledge management; AI capture + classification.
- Two repos:
  - **M2B** (this repo): public PWA, hosted on GitHub Pages.
  - **M2B-Data** (private): personal markdown (shopping lists, todos, projects, notes).
- Client-side only. Reads/writes private data via GitHub API, personal access token in browser localStorage.

## Dev commands

```bash
cd docs
python3 -m http.server 8000
# Visit http://localhost:8000
```

No build, tests or compilation. Pure HTML/CSS/JavaScript served from `docs`.

GitHub Actions capture script deps:
```bash
# Install dependencies for capture processing script
cd .github/scripts
pnpm install
```

## Architecture

### Two repos
- PWA code: public `M2B`. User data: private `M2B-Data`.
- GitHub Actions workflow in M2B processes captures, writes to M2B-Data.
- PWA uses GitHub token (browser localStorage) to read/write M2B-Data.

### Local-first sync (fewer GitHub API calls, snappier)
1. **LocalStorageManager** ([docs/js/LocalStorageManager.js](docs/js/LocalStorageManager.js)): IndexedDB wrapper, stores files locally, dirty tracking.
2. **SyncManager** ([docs/js/SyncManager.js](docs/js/SyncManager.js)): sync IndexedDB <-> GitHub, conflict detection.
3. **Viewer** ([docs/js/viewer.js](docs/js/viewer.js)): renders views (Tasks, Projects, Notes, Shopping) from local storage.
4. **GitHubAPI** (in [docs/js/app.js](docs/js/app.js)): GitHub API CRUD wrapper.

### Data flow

**On Edit:**
```
User Edit → Update AppState → LocalStorageManager.saveFile() → Mark Dirty → Update UI
```

**On Sync:**
```
Sync Button → SyncManager.syncAll() → Push Dirty Files to GitHub → Update Metadata → Clear Dirty Flags
```

**On Initial Load:**
```
App Start → Check LocalStorageManager → If empty, load from GitHub → Store in IndexedDB → Render
```

### File structure
```
docs/
├── index.html           # PWA entry point (all views in one file)
├── manifest.json        # PWA manifest
├── service-worker.js    # Offline support
├── css/styles.css       # All styling
└── js/
    ├── app.js           # Main app logic, GitHubAPI, UI, AppState
    ├── viewer.js        # Shared accordion viewer for list-based views
    ├── LocalStorageManager.js   # IndexedDB wrapper
    └── SyncManager.js   # Sync orchestration

.github/
├── workflows/
│   ├── process-capture.yml    # AI classification workflow
│   └── pages.yml              # GitHub Pages deployment
└── scripts/
    ├── process-capture.js     # Claude API integration for capture classification
    └── package.json
```

## Key components

### AppState (app.js): global state
- `token`: GitHub personal access token
- `repo`: data repo (default `chrisbarkerza/M2B-Data`)
- `issuesRepo`: issues repo (default `chrisbarkerza/M2B`)
- `isOnline`: connectivity
- `currentView`: active view name
- `data`: cached view data
- `syncStatus`: dirty count, conflicts, last sync time

### Viewer (viewer.js): shared accordion renderer for Tasks, Projects, Notes, Shopping
- `load(viewName)`: from local storage (GitHub on first load)
- `parseCheckboxItems(markdown)`: markdown checkboxes -> items
- `render(viewName)`: accordion UI
- `updateSourceFile(path, content, message, toastMessage)`: save to local storage, mark dirty

### LocalStorageManager (LocalStorageManager.js): IndexedDB schema
```javascript
{
  path: "md/ToDo/Work.md",
  content: "- [ ] Task 1\n...",
  lastModified: 1736729400000,
  isDirty: true,
  githubSHA: "abc123...",
  lastSynced: 1736729000000,
  syncStatus: "dirty" | "synced" | "conflict"
}
```
- `saveFile(path, content, markDirty)`: save to IndexedDB
- `getFile(path)`: read from IndexedDB
- `getDirtyFiles()`: files needing sync
- `markClean(path, githubSHA)`: clear dirty flag after successful sync

### SyncManager (SyncManager.js)
- `syncAll()`: main entry
- `syncDirtyFiles()`: push dirty files to GitHub
- `loadAllFromGitHub(viewName)`: initial load
- Conflict = local `githubSHA` != current GitHub SHA.
- Manual resolution: user picks "Keep Local" or "Use Remote".

## Capture flow

Three inputs, all end as GitHub Issues with `capture` label:
1. **GitHub Issue**: user creates it.
2. **PWA Capture**: PWA creates it via GitHub API.
3. **Claude Code Skill**: CLI creates it.

Labelled `capture` ->
1. Workflow triggers ([.github/workflows/process-capture.yml](.github/workflows/process-capture.yml)).
2. Claude API classifies: Shopping, Todo, Project or Note.
3. Script appends to matching markdown file in M2B-Data.
4. Workflow comments result on issue, closes it.

## Must-follow patterns

- **Edits go to local storage first.** Never write to GitHub API during user interaction. Always:
  ```javascript
  await LocalStorageManager.saveFile(path, content, true); // markDirty=true
  UI.showToast('Saved locally', 'success');
  UI.updateSyncBadge();
  ```
- **Sync badge** ([docs/index.html](docs/index.html) `#syncBadge`) = count of files with unsaved changes. Update after any edit.
- **Conflicts: manual.** Local `githubSHA` != GitHub current SHA: mark conflict, show modal for user. Never auto-merge.
- **Service worker** ([service-worker.js](docs/service-worker.js)): cache-first for static assets, network-first for API calls.

## GitHub secrets (workflow needs)

- `ANTHROPIC_API_KEY`: Claude API key, AI classification
- `DATA_REPO_TOKEN`: GitHub PAT, `repo` scope, M2B-Data access

## Conventions + verification

- JS + CSS: four-space indent. Classes PascalCase, functions/methods camelCase, constants UPPER_SNAKE_CASE where appropriate. Module filenames under `docs/js/`: PascalCase.
- Modules small, focused. UI edits route through local storage first.
- No automated test suite. Authorised app verification: serve `docs/` locally, manually exercise capture, edit, sync flows. Browser automation: follow global Chrome DevTools MCP rule.
- Commits: short, descriptive, action-oriented; lowercase common here. PRs: change summary, local verification steps, screenshots for UI changes; link related issues when applicable.
- Never commit GitHub tokens. PWA keeps its PAT in browser localStorage.
- `sh/start.sh`, `sh/sync.sh`: local helper scripts. PWA metadata + offline caching: `docs/manifest.json`, `docs/service-worker.js`.

## Notes

- Whole PWA UI in single [index.html](docs/index.html).
- No framework: vanilla JavaScript, manual DOM manipulation.
- All state in global `AppState`.
- Views (Tasks, Projects, Notes, Shopping, Ideas, People) share accordion rendering via `Viewer`.
- GitHub token in browser localStorage; app client-side only.
- IndexedDB ~50MB+ vs localStorage ~5MB.
- Fully offline once cached; syncs when connection returns.
