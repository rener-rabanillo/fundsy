---
paths:
  - "lib/features/insights/**"
  - "lib/core/constants/api_constants.dart"
  - "lib/**/remote/**"
  - "lib/**/*remote*"
  - "lib/core/network/**"
---

# AI & networking rules

- **The backend is `../fundsy-api`**: auth, `/user` (with access logs and sessions), CRUD, sync, the receipt AI (`POST /ai/receipts/interpret`), chat (`POST /ai/chat`) and risk analysis (`POST /ai/risk-analysis`, `GET /ai/risk-analysis/latest`) exist (contracts in its `CLAUDE.md`, `api.md`, `sync.md`). Don't invent endpoints it doesn't have (forecasts): ask, or stub behind the repository interface with `TODO(api):`.
- All AI features (receipt reading, spending forecasts, risk alerts, budget suggestions, insights chat) call **our backend**, which proxies the LLM (DeepSeek, server-side only). The app must never call an LLM provider directly or contain provider API keys.
- Networking uses `dio`, centralized in `ApiClient` (`core/network/api_client.dart`: base URL from `api_constants.dart`, auth + single-flight refresh + debug logging interceptors, returns the envelope's `data`, throws `ApiException`). Auth tokens go in `flutter_secure_storage` (`SecureTokenStore`), never `shared_preferences`. Map `ApiException` to `AppException`s with `ApiErrorMapper` in the data layer.
- Remote access goes through `XRemoteDatasource` in `data/datasources/`, which returns DTOs/models. The repository decides between local and remote. Domain and presentation never import `dio`.
- **Offline-first.** Local SQLite stays the source of truth. Writes go local first and enqueue a `sync_outbox` row (`operation_type`, `entity_type`, `payload`, `base_version`). Conflicts use the `version` columns and are settled by newest edit wins (`SyncStore`). Changes to the sync protocol need the user's approval.
- **Privacy.** Financial data is sensitive. Send the backend only the fields an AI feature needs, and never log amounts, account names or tokens in release builds (`debugPrint` only behind `kDebugMode`).
- AI output is advisory. Never auto-create, edit or delete transactions, budgets or goals from an AI response without explicit user confirmation in the UI.
- The current Insights chat (`insights_chat_tab.dart`) and forecasting charts use mocked responses and are part of the legacy prototype.
