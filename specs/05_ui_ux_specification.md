# Study Buddy — UI/UX Specification

**Document ID:** SB-SPEC-05 | **Version:** 1.0.0 | **Status:** Draft | **Parents:** `00_project_overview.md`, `01_functional_requirements.md`, `02_technical_architecture.md`

---

## 1. Purpose
This document defines the UI/UX specification for the Study Buddy Flutter app. It outlines the visual hierarchy, Material 3 design system, responsive layout principles, screen structure, and interaction patterns for authentication, subjects, notes, AI study tools, and progress tracking.

---

## 2. Design System & Theming
Study Buddy uses a modern, calm, and distraction-free visual aesthetic focused on reading clarity and study flow.

- **Theme Baseline:** Material 3 with adaptive Light and Dark themes.
- **Color Palette:**
  - *Primary:* Deep Indigo `#3F51B5` (Focus & Structure)
  - *Secondary:* Teal `#009688` (Active Recall & Progress)
  - *Accent/Highlight:* Amber `#FFC107` (Key AI Insights & Definitions)
  - *Background:* Soft Off-White `#F8F9FA` (Light Mode) / `#121212` (Dark Mode)
- **Typography:**
  - *Headings:* Sans-serif (Inter/Roboto) for clear hierarchy.
  - *Body Text:* Highly legible, customizable line-height for dense academic reading.
- **Components:** Outlined Material 3 cards, rounded action buttons, and visual tag chips for subject categories.

---

## 3. Responsive Layout Strategy
Designed for Android and iOS mobile forms, with adaptive layout patterns for foldables and tablets.

- **Mobile View (Compact):** Single-column views with persistent bottom navigation bar (Dashboard, Subjects, AI Assistant, Progress).
- **Tablet/Expanded View:** Multi-column split views (e.g., subject navigation drawer alongside document/note editor).
- **Interactive Feedback:** Shimmer placeholders for loading states, inline toast alerts for non-blocking save events, and full-screen error overlays with explicit retry buttons.

---

## 4. Key Screen Hierarchy & Navigation Flow

```text
App Shell (GoRouter)
├── Auth Stack: Onboarding → Sign In / Register → Password Recovery
└── Main Workspace Navigation (BottomNav / NavigationRail)
    ├── Dashboard Tab
    │   ├── Quick Actions Bar (Upload, Summary, Quiz, Flashcards)
    │   ├── Recent Materials Carousel
    │   └── Daily Study Goal Tracker
    ├── Subjects Workspace Tab
    │   ├── Subject List Grid → Subject Workspace View
    │   │   ├── Materials Tab (PDF/PPTX Upload & OCR Processing Status)
    │   │   ├── Notes Tab (Markdown Editor & AI-Converted Notes)
    │   │   ├── AI Summaries Tab
    │   │   ├── Quizzes Tab (Quiz Setup, Execution, & Attempt Results)
    │   │   ├── Flashcard Decks Tab (Deck Review & Spaced Repetition Flip Cards)
    │   │   ├── Mind Maps Tab (Interactive Graph Viewer)
    │   │   └── Study Guide View
    ├── AI Assistant Tab
    │   ├── Conversation History List
    │   └── Active Chat Screen (Source Citations, Math Formatting, & Context Picker)
    └── Progress & Profile Tab
        ├── Learning Analytics & Weak Topic Heatmaps
        └── Preferences & Account Deletion Workflows