# Study Buddy — Data Model & Security Specification

**Document ID:** SB-SPEC-04 | **Version:** 1.0.0 | **Status:** Draft | **Parents:** `00_project_overview.md`, `01_functional_requirements.md`, `02_technical_architecture.md`, `03_ai_and_learning_engine.md`

---

## 1. Purpose
This document defines the Cloud Firestore data schema, entity relationships, ownership rules, Firebase Storage layout, and security/privacy architecture for Study Buddy. It ensures strict data isolation between users and secure access across the Flutter frontend and trusted Cloud Run backend.

---

## 2. Cloud Firestore Data Model

All private user resources are organized hierarchically or indexed by `userId` and `subjectId` to enforce strict ownership boundaries.

### 2.1 Core Collections Schema

```text
users/{userId}
├── profile: { email, createdAt, preferences }
│
├── subjects/{subjectId}
│   ├── name, description, courseCode, examDate, color, createdAt
│   │
│   ├── materials/{materialId}
│   │   ├── fileName, fileUrl, fileType, fileSize, status, extractedTextRef, createdAt
│   │   │
│   │   └── chunks/{chunkId} (Optional subcollection for vector metadata)
│   │       └── text, pageNumber, chunkIndex
│   │
│   ├── notes/{noteId}
│   │   ├── title, body, sourceReference, tags, updatedAt, createdAt
│   │   │
│   │   ├── summaries/{summaryId}
│   │   │   ├── content, depth, sourceReferences, createdAt
│   │   │
│   │   ├── quizzes/{quizId}
│   │   │   ├── title, questions:[{question, options, correctAnswer, explanation}], createdAt
│   │   │   │
│   │   │   └── attempts/{attemptId}
│   │   │       ├── answers, score, correctCount, incorrectCount, completedAt
│   │   │
│   │   ├── flashcardDecks/{deckId}
│   │   │   ├── title, cardCount, createdAt
│   │   │   │
│   │   │   └── cards/{cardId}
│   │   │       ├── front, back, interval, easeFactor, dueDate, reviewCount, lastReviewedAt
│   │   │
│   │   ├── mindMaps/{mapId}
│   │   │   ├── title, nodes, edges, createdAt
│   │   │
│   │   └── studyGuides/{guideId}
│   │       ├── objectives, concepts, formulas, checklist, schedule, createdAt
│   
└── assistantConversations/{conversationId}
    ├── title, subjectId, createdAt
    │
    └── messages/{messageId}
        ├── sender ("user" | "assistant"), content, citations:[{documentId, page}], createdAt