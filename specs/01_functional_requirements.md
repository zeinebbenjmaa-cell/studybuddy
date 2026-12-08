# Study Buddy — Functional Requirements

**Document ID:** SB-SPEC-01 | **Version:** 1.0.0 | **Status:** Draft | **Parent:** `00_project_overview.md`

---

## 1. Purpose
Defines functional requirements, user workflows, system behavior, business rules, validation, error handling, and acceptance criteria for Flutter, backend, AI, and testing.  
- **Priorities:** P0 (Must have / MVP), P1 (Should have), P2 (Could have).  
- **Types:** FR (Functional Requirement), BR (Business Rule), AC (Acceptance Criterion).

## 2. User Roles and Permissions
- **2.1 Student:** Register, authenticate, manage profile, create/manage subjects, upload materials, edit notes, generate AI resources, practice quizzes/flashcards, use study assistant, build guides, track progress, and delete account/resources.
- **2.2 System Services:** Internal processing, AI generation, retrieval, scheduling, and analytics within authenticated permissions (no cross-user data exposure).
- **2.3 Administrative Access:** Excluded from initial MVP; future admin roles must use explicit server-side authorization.

## 3. Authentication and Account Management
- **FR-AUTH-001 — Account Registration [P0]:** Email/password registration, email validation, password policy enforcement, profile initialization, and duplicate prevention via Firebase.
- **FR-AUTH-002 — Sign In [P0]:** Email/password sign-in with optional Google sign-in support and persistent session restoration.
- **FR-AUTH-003 — Password Recovery [P0]:** Firebase password-reset workflow via email with generic confirmation security.
- **FR-AUTH-004 — Sign Out [P0]:** Clears local session, blocks protected screens, redirects to unauthenticated view, and clears device cache.
- **FR-AUTH-005 — Authentication State [P0]:** Distinguishes loading, authenticated, unauthenticated, and failure states with independent backend routing protection.
- **FR-AUTH-006 — Account Management [P1]:** View/update profile settings and initiate secure data/account deletion workflows.

## 4. Onboarding and Academic Profile
- **FR-ONB-001 — Initial Onboarding [P0]:** Skippable introduction to core features, organization, AI materials, assistant, and planning tools.
- **FR-ONB-002 — Student Preferences [P1]:** Editable preferences for explanation language, complexity, session duration, exam dates, study time, and reminders.

## 5. Dashboard and Navigation
- **FR-DASH-001 — Dashboard Overview [P0]:** Displays subjects, recent resources, quick actions, recent activity, and progress statistics.
- **FR-DASH-002 — Quick Actions [P0]:** Direct shortcuts for creating subjects, uploading materials, notes, summaries, quizzes, flashcards, and opening the AI assistant.
- **FR-DASH-003 — Search [P1]:** Search across authorized subjects, documents, notes, and study resources.
- **FR-DASH-004 — Empty and Error States [P0]:** Actionable empty states and error recovery for all major sections.

## 6. Subject Management
- **FR-SUB-001 — Create Subject [P0]:** Create subjects with required names (whitespace trimmed, length-limited) and optional description, course code, instructor, exam date, and color/icon.
- **FR-SUB-002 — View Subject [P0]:** Workspace hub for materials, notes, summaries, quizzes, flashcards, mind maps, guides, and history.
- **FR-SUB-003 — Update Subject [P0]:** Edit subject properties with persistent updates.
- **FR-SUB-004 — Archive Subject [P1]:** Archive subjects to hide them from active study views without deleting contents.
- **FR-SUB-005 — Delete Subject [P0]:** Confirmed deletion enforcing backend ownership policies and resource cleanup.
- **FR-SUB-006 — Subject Isolation [P0]:** Prevent unauthorized cross-user subject access via identifier tampering.

## 7. Course Material Management
- **FR-MAT-001 — Upload Documents [P0]:** Upload PDFs, PPTX, TXT, and OCR-supported images to a subject.
- **FR-MAT-002 — Validate Uploads [P0]:** Client and server validation for file size, format, and content with progress indicators and failure handling.
- **FR-MAT-003 — Process Documents [P0]:** Extraction and OCR processing states (Uploaded, Queued/Processing, Ready, Failed).
- **FR-MAT-004 — Document Details [P0]:** View file name, subject, upload date, status, preview/text, and errors.
- **FR-MAT-005 — Rename and Delete Documents [P0]:** Rename or delete documents with proper dependent resource handling.
- **FR-MAT-006 — Document Search and Selection [P1]:** Select specific documents or chapters as AI generation context.
- **FR-MAT-007 — Source References [P0]:** Preserve document identity, page, and section references for downstream AI features.
- **FR-MAT-008 — Processing Failure Recovery [P0]:** Clear error reporting and safe retry options for failed extractions.

## 8. Personal Notes
- **FR-NOTE-001 — Create Note [P0]:** Create notes independently or from subjects, documents, summaries, or AI responses with title, body, timestamps, and source links.
- **FR-NOTE-002 — Edit Note [P0]:** Reliable editing with save feedback.
- **FR-NOTE-003 — Delete Note [P0]:** Confirmed deletion of notes.
- **FR-NOTE-004 — Organize Notes [P1]:** Tag and folder organization.
- **FR-NOTE-005 — Search Notes [P1]:** Search note titles and body content.
- **FR-NOTE-006 — Convert AI Output to Note [P0]:** Save AI summaries, explanations, or outputs as editable notes with source attribution.

## 9. AI Summary Generation
- **FR-SUM-001 — Generate Summary [P0]:** Generate summaries from selected course materials.
- **FR-SUM-002 — Summary Options [P0]:** Select depth (concise, standard, detailed), scope, and output language.
- **FR-SUM-003 — Summary Structure [P0]:** Organized with headings, key points, definitions, formulas, and technical terminology.
- **FR-SUM-004 — Review and Edit [P0]:** Inspect, edit, save, delete, or regenerate summaries without overwriting edited versions.
- **FR-SUM-005 — Source Attribution [P0]:** Reference source materials and distinguish facts from extractions or uncertain claims.
- **FR-SUM-006 — Generation Failures [P0]:** Clear failure communication and safe retry options.

## 10. Quiz Creation and Practice
- **FR-QUIZ-001 — Create Quiz Manually [P0]:** Manual creation of multiple-choice, true/false, and short-answer questions with feedback.
- **FR-QUIZ-002 — Generate Quiz with AI [P0]:** AI generation based on source selection, question count, difficulty, and type.
- **FR-QUIZ-003 — Validate Generated Questions [P0]:** Structure and validity checks for options, correct answers, and explanations.
- **FR-QUIZ-004 — Edit Quiz [P0]:** Edit titles, questions, options, answers, and explanations.
- **FR-QUIZ-005 — Take Quiz [P0]:** Complete saved quizzes and record scoring results.
- **FR-QUIZ-006 — Immediate or Final Feedback [P0]:** Feedback options after each answer or full submission.
- **FR-QUIZ-007 — Quiz Results [P0:]** Display score, correct/incorrect counts, explanations, and review targets.
- **FR-QUIZ-008 — Retake Quiz [P0]:** Separate storage for each retake attempt to preserve history.
- **FR-QUIZ-009 — Retry Incorrect Questions [P1]:** Practice missed questions directly.
- **FR-QUIZ-010 — Quiz Source Tracking [P0]:** Retain source associations for generated quizzes.

## 11. Flashcards and Spaced Repetition
- **FR-FLASH-001 — Create Deck [P0]:** Subject-associated flashcard decks.
- **FR-FLASH-002 — Create Flashcards Manually [P0]:** Front-and-back card creation, editing, and deletion.
- **FR-FLASH-003 — Generate Flashcards with AI [P0]:** AI generation covering definitions, formulas, and concepts from course materials/notes.
- **FR-FLASH-004 — Review Cards [P0]:** Interactive review interface with answer reveals and progress tracking.
- **FR-FLASH-005 — Record Recall Performance [P0]:** Save recall success outcomes with timestamps.
- **FR-FLASH-006 — Spaced-Repetition Scheduling [P1]:** Documented and tested scheduling algorithm based on performance.
- **FR-FLASH-007 — Due Cards [P1]:** Identify and prioritize overdue or difficult cards.
- **FR-FLASH-008 — Preserve Source Information [P0]:** Retain source associations on generated cards.

## 12. Mind Map Generation
- **FR-MIND-001 to 006 [P1]:** Generate, view, structure (central topic, branches, relationships), interact, edit nodes, save/reopen, and track sources for visual mind maps.

## 13. AI Study Assistant
- **FR-AI-001 to 014 [P0-P1]:** Start conversations, submit questions in chronological order, ground responses in course materials, provide document/page citations, report insufficient info, deliver step-by-step explanations/analogies, maintain conversation context/history privately, isolate new chats, support optional general knowledge mode, show loading/cancellation states, handle errors gracefully, isolate untrusted document instructions against prompt injection, and collect feedback.

## 14. Personalized Study Guides
- **FR-GUIDE-001 to 006 [P0-P1]:** Generate study guides with objectives, definitions, formulas, examples, questions, and checklists; evaluate revision priorities; save/edit guides; generate customizable revision schedules; and update recommendations safely.

## 15. Study Sessions and Progress
- **FR-PROG-001 to 006 [P0-P1]:** Record study activity, display subject progress metrics clearly, track study sessions, identify weak topics based on past performance, view progress history, and establish/track study goals.

## 16. Notifications and Reminders
- **FR-NOTIF-001 to 004 [P1]:** Review reminders, permission management, preference configuration, and timezone-aware scheduling.

## 17. Search, Export, and Sharing
- **FR-UTIL-001 to 003 [P1-P2]:** Global search across authorized resources, resource exports (PDF, Markdown, text), and explicit, secure, revocable sharing.

## 18. Common UI and Interaction Requirements
- **FR-UI-001 to 009 [P0]:** Loading states, user-friendly error feedback, destructive action confirmations, form validation, responsive layouts, accessibility compliance, unsaved changes protection, network failure handling, and informative empty states.

## 19. Business Rules
- **BR-001 to 012:** Data ownership, subject resource relationships, source traceability, AI output validation, no silent overwrites, separate quiz attempts, independent review history, server-side authorization enforcement, content differentiation (user vs. AI), consistent deletion policies, honest AI responses, and cost/abuse controls.

## 20. Cross-Cutting Acceptance Criteria
- **AC-001 to 008:** Data persistence, strict user isolation, failure safety, retry idempotency/safety, source integrity, P0 testability, accessibility without color-dependency, and privacy-compliant processing.

## 21. MVP Acceptance Checklist
- **Verified before beta:** Authentication flows, academic organization & document uploads, AI summaries, manual/AI quizzes & flashcard reviews, grounded AI assistant queries with citations, security rules, error states, and automated test coverage.

## 22. Dependencies on Other Specifications
References downstream architectural docs: `02_technical_architecture