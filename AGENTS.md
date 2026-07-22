# Library Manager — AGENTS.md

A Flask-based web app that automatically organizes audiobook libraries using multi-source metadata lookups (Google Books, OpenLibrary, Audnexus, etc.) + AI verification (Gemini, OpenRouter, Ollama, OpenAI-compatible). Written in Python 3.9+.

## Project

- **Stack:** Python 3.11+, Flask, SQLite, Jinja2 templates, ONNX Runtime (voice embeddings), Ruff linter
- **Entry point:** `app.py` — run `python app.py` to start on port 5757
- **Package:** `library_manager/` is the main Python package
- **Docker:** `Dockerfile` + `docker-compose.yml` — builds to `ghcr.io/deucebucket/library-manager`
- **Config:** JSON files (`config.json`, `secrets.json`) auto-created at first run; `config.example.json` for reference
- **DB:** SQLite at `DATA_DIR/library.db`

## Commands

| Action | Command |
|--------|---------|
| Run | `python app.py` (serves on `0.0.0.0:5757`) |
| Test (integration) | `./test-env/run-integration-tests.sh` |
| Individual tests | `python test-env/test-ai-providers.py` (unittest-based) |
| Lint | `ruff check .` (configured by `ruff.toml`) |
| Docker build | `docker build -t library-manager .` |
| Docker compose | `docker compose up -d` |

## Architecture

| Layer | Path | Role |
|-------|------|------|
| **Web UI** | `app.py` | Flask app — routes, templates (`templates/`), static assets (`static/`), session management |
| **Config** | `library_manager/config.py` | Auto-detects data dir (Docker / local), loads JSON config + secrets |
| **Database** | `library_manager/database.py` | SQLite schema, CRUD, migrations (via ALTER TABLE IF NOT EXISTS pattern) |
| **Pipeline** | `library_manager/pipeline/` | Multi-layer identification pipeline: `orchestrator.py` runs layers in order (`layer_api`, `layer_ai_queue`, `layer_audio_id`, `layer_audio_credits`, `layer_content`, `custom_layer`); `base_layer.py` defines `ProcessingLayer` ABC; `registry.py` plugins |
| **Providers** | `library_manager/providers/` | Metadata sources (Google Books, OpenLibrary, Audnexus, Hardcover, ISBN) + AI providers (Gemini, OpenRouter, Ollama, OpenAI-compatible, SearXNG, Rate Limiter) |
| **Models** | `library_manager/models/book_profile.py` | `BookProfile` dataclass — the canonical book metadata shape |
| **Utils** | `library_manager/utils/` | `path_safety.py` (library boundary validation), `audio.py` (media tags), `naming.py` (filename formatting), `voice_embedding.py` (speaker vectors), `validation.py` |
| **Plugins** | `library_manager/plugin_loader.py`, `plugins.py` | Drop-in Python plugin system; `hints.py` for series/hint-based detection; `hooks.py` for post-processing hooks |
| **Worker** | `library_manager/worker.py` | Background queue worker — processes books, runs pipeline |
| **Audio tag** | `audio_tagging.py` | Direct audio file tag embedding via Mutagen |
| **P2P Cache** | `p2p_cache.py` | Decentralized book lookup cache (Gun.db) — optional |

### Pipeline Layers (in order)

1. **layer_info** — Fast info-only check / skip
2. **layer_api** — Metadata provider API lookups (Google Books, OpenLibrary, etc.)
3. **layer_ai_queue** — AI-assisted metadata verification (Gemini/OpenRouter/Ollama)
4. **layer_audio_id** — Audio fingerprint matching (AcousticID / Chromaprint)
5. **layer_audio_credits** — Voice-embedding-based narrator identification
6. **layer_content** — Content-based analysis fallback
7. **custom_layer** — User-configured custom API metadata sources

## Conventions

- **Logging:** `logger = logging.getLogger(__name__)` per module; no `print()`
- **Code style:** Ruff with `select = ["E", "F", "W"]`; ignores E501 (line length), E402 (import ordering), F401, E722, F841, E711, E712 — see `ruff.toml`
- **Path safety:** Every file operation crossing a library boundary MUST go through `library_manager/utils/path_safety.py`
- **DB migrations:** Use `ALTER TABLE ADD COLUMN` wrapped in try/except `pass` to handle existing columns gracefully
- **Testing:** `unittest`-based tests in `test-env/`; test files start with `test-`; use `Mock`/`patch` from `unittest.mock`
- **Branch strategy:** `main` = stable releases; `develop` = active dev; PRs target `develop`
- **Changelog:** Every PR updates `CHANGELOG.md` with a `### issue/PR-number` heading per change
- **Plugin imports:** Drop-in Python files go in `plugins/` directory; registered via `PluginRegistry` in `pipeline/registry.py`

## Notes

— Quick-add space for future conventions or context.
