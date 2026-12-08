# Study Buddy — Technical Architecture

**Document ID:** SB-SPEC-02 | **Version:** 1.0.0 | **Status:** Draft | **Parents:** `00_project_overview.md`, `01_functional_requirements.md`

---

## 1. Purpose
Defines the technical architecture for the Flutter application, Firebase infrastructure, trusted backend, document pipeline, AI integration, security boundaries, and deployment strategy for the initial MVP.

## 2. Architecture Decisions & Principles
- **Stack:** Flutter/Dart (Android/iOS, Material 3, Riverpod state management, GoRouter navigation), Firebase Auth/Firestore/Storage, Google Cloud Run backend (Python/FastAPI), and RAG-based AI integration.
- **Principles:** Enforce security on trusted servers, keep UI separate from business logic, validate AI output, ground answers in sources, prevent UI blocking on long tasks, maintain clear modular responsibilities, and use small provider interfaces.

## 3. System Context
- **Layers:** Flutter app ⇄ Firebase services (Auth, Firestore, Storage) & Trusted Cloud Run API. The API verifies Firebase JWT tokens via Admin SDK, enforces ownership, processes documents, manages RAG retrieval, and securely calls the AI provider.
- **Flow:** Student inputs go through Flutter to Firebase/Cloud Run, triggering extraction, indexing, retrieval, and validated AI results back to Firestore.

## 4. Flutter Application Architecture
- **Structure:** Feature-first modular structure separating presentation, state/use cases, domain models, and data access layers.
- **Packages:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `flutter_riverpod`, `go_router`, `dio`, `file_picker`, `flutter_secure_storage`, `freezed`, `json_serializable`, and test suites.
- **Routing & State:** Declarative navigation via GoRouter with authentication guards and immutable state management via Riverpod.

## 5. Firebase Infrastructure
- **Auth:** Firebase Authentication manages identity and issues JWT ID tokens.
- **Token Verification:** Backend verifies ID tokens via Admin SDK, extracts UID, and checks resource ownership. Never trust client-supplied UIDs or refresh tokens.
- **Firestore & Storage:** Structured data in Firestore; uploaded course documents stored in Firebase Storage with least-privilege security rules tested via Emulator Suite.

## 6. Trusted Backend Architecture
- **Tech Stack:** Python, FastAPI, Firebase Admin SDK, Pydantic, and Google Cloud Run.
- **Responsibilities:** Token verification, authorization, input validation, AI integration, document extraction/retrieval, rate limiting, and structured error responses (`/v1` prefix).

## 7. Document Processing Pipeline
- **Asynchronous Workflow:** Uploads to Storage trigger backend job processing (Uploaded → Queued → Processing → Ready/Failed).
- **Extraction & OCR:** Extracts text/metadata, applies OCR, normalizes content, chunks by structure (paragraphs/headings), and stores chunk-level source references (document ID, page/slide).
- **Security:** Validates file sizes/formats, prevents execution, limits parsing resources, and handles malformed files safely.

## 8. AI Architecture
- **Single Provider:** Initial release uses one provider behind an abstraction interface (text generation, structured output, embeddings).
- **Structured Output & Prompts:** Strict Pydantic schemas for quizzes, flashcards, and guides with version-controlled prompts.
- **Cost Controls:** Enforces user quotas, file size limits, timeouts, and safe caching.

## 9. Retrieval-Augmented Generation (RAG)
- **Workflow:** Question submission → permission check → chunk retrieval → ranked context filtering → grounded prompt construction → AI generation → validated citation output.
- **Vector Search:** Managed vector search supporting user/subject filtering and metadata indexing.
- **Prompt Injection Defense:** Treats uploaded document content as untrusted input that cannot override security rules.

## 10. Generation Workflows
- Manages asynchronous generation and persistence for summaries, quizzes (validation checks), flashcards (duplicate detection), and study guides with job status tracking (`queued`, `processing`, `completed`, `failed`).

## 11. Data Access and Consistency
- **Source of Truth:** Firebase Auth (identity), Firestore (metadata/notes), Firebase Storage (files), server secrets (credentials), and retrieval indexes.
- **Concurrency:** Uses transactions or conditional updates for processing status, quiz attempts, and review states.

## 12. Security Architecture
- **Boundaries:** Server-side token verification and strict ownership checks for all private resources.
- **Secrets & Transport:** Cloud Secret Manager for credentials (never in code/logs); mandatory HTTPS transport.
- **Abuse & Privacy:** Rate limits, input size restrictions, data minimization, and secure deletion workflows.

## 13. Error Handling and Observability
- Categorized error handling with user-friendly Flutter translations and safe retry actions. Cloud Run structured logging (correlation IDs) and operational monitoring (latency, error rates, AI costs).

## 14. Testing Strategy
Comprehensive testing strategy covering Flutter unit tests, widget tests, backend token/ownership verification tests, end-to-end integration tests, and security/unauthorized access checks.