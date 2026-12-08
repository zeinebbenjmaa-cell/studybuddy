# Study Buddy — AI and Study Engine

**Document ID:** SB-SPEC-03 | **Version:** 1.0.0 | **Status:** Draft | **Parents:** `00_project_overview.md`, `01_functional_requirements.md`, `02_technical_architecture.md`

---

## 1. Purpose
This document defines the AI and study engine specification for Study Buddy. It details how the backend handles document ingestion, Retrieval-Augmented Generation (RAG), structured content generation (summaries, quizzes, flashcards, mind maps, study guides), conversational agent safety, and evidence-informed learning science algorithms (active recall and spaced repetition).

---

## 2. Document Ingestion & Vector Pipeline
The AI engine transforms raw study materials into searchable, indexable knowledge chunks.

- **Extraction:** Raw files (PDFs, PPTXs, images via OCR) are parsed into normalized plain text on the backend, preserving metadata (document ID, page/slide number, and section headings).
- **Chunking Strategy:** Text is split into semantic chunks (optimized for 300–500 tokens) aligned with paragraph, heading, or slide boundaries with a 50-token overlap to maintain context.
- **Embedding Generation:** Chunks are passed through an embedding model to generate vector representations stored in a managed vector database.
- **Filtering & Ownership:** Every vector record retains metadata linking it to the specific user ID and subject ID to enforce strict data isolation during retrieval.

---

## 3. Retrieval-Augmented Generation (RAG) Architecture
The conversational agent and content generators use RAG to ground outputs strictly in the user's uploaded materials.

1. **Query Processing:** User prompts or generation requests are vectorized or matched against indexed course documents.
2. **Similarity Search:** Cosine similarity vector search retrieves the top-$k$ most relevant document chunks for the active subject/material context.
3. **Context Construction:** Retrieved chunks are injected into structured system prompts alongside precise source references (e.g., filename and page number).
4. **Generation & Guardrails:** The LLM generates a response constrained by the provided context. If the context lacks sufficient information, the system explicitly reports limitations rather than hallucinating facts.

---

## 4. Structured Content Generation Pipelines
All AI-generated resources utilize strict JSON output schemas (validated via Pydantic on the backend) to guarantee data integrity before saving to Firestore.

### 4.1 Summaries
- **Logic:** Processes selected course materials to extract core themes, definitions, and technical formulas.
- **Depths:** Supports concise, standard, or detailed outputs organized by chapters or key topics.

### 4.2 Quizzes & Flashcards
- **Quizzes:** Generates multiple-choice, true/false, or short-answer questions. Validates that correct answers map to valid options and includes explanatory rationale.
- **Flashcards:** Generates front-and-back atomic cards targeting key definitions, formulas, and conceptual relationships with source trace mapping.

### 4.3 Mind Maps
- **Logic:** Analyzes document hierarchy to output structured node-and-edge relationships (Central Topic → Main Branches → Sub-concepts) for visual rendering.

### 4.4 Personalized Study Guides
- **Logic:** Synthesizes course materials and historical quiz/flashcard performance data to build structured revision plans containing learning objectives, formulas, common misconceptions, and prioritized review checklists.

---

## 5. AI Study Assistant (Conversational Agent)
The agent acts as an interactive tutor grounded in course materials.

- **System Prompt Design:** Enforces strict adherence to user-provided slides and notes. Instructs the agent to provide step-by-step explanations, analogies, and conceptual comparisons.
- **Source Citations:** Every factual claim derived from course materials must include inline citations referencing the source document and page number.
- **Prompt Injection Defense:** Treats all parsed text from uploaded PDFs/slides as untrusted reference data, explicitly rejecting embedded instructions attempting to override system rules or disclose private info.
- **Fallback Behavior:** When query topics fall outside uploaded materials, the agent distinguishes general knowledge mode from grounded document answers.

---

## 6. Learning Science & Spaced Repetition Engine
Study Buddy integrates educational psychology research to optimize long-term retention.

- **Active Recall:** Promotes retrieval practice by prompting users to generate answers from memory via flashcards and practice quizzes rather than passive rereading.
- **Spaced Repetition Scheduling:** Implements a simplified interval scheduling algorithm (adapting SM-2 principles) for flashcard reviews based on user recall performance ratings (`Again`, `Good`, `Easy`):
  - Successful recalls increase review intervals exponentially.
  - Missed cards reset interval counters and push them to immediate priority queues.
- **Weak Topic Identification:** Aggregates quiz error rates and flashcard failure histories to recommend targeted revision focus areas.

---

## 7. Quality Assurance and Validation
- **Schema Enforcement:** Unstructured LLM outputs are automatically rejected or retried if they fail structural validation.
- **Cost & Rate Controls:** Limits maximum token budgets per request, enforces input file size limits, and utilizes response caching where safe and permission-compliant.
- **Audit Logging:** Logs generation latency, token consumption, and failure rates to monitor performance and control API operational costs.