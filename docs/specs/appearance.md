# Spec — F4 Appearance (friendly theme, colors, pictures)

| Field | Value |
|---|---|
| ID | F4 |
| Status | In progress |
| Owner | Developer |
| Depends on | F1, F2 |

## 1. Goal

The app should feel friendly and welcoming to students of every age and background, and each student can make it their own: pick a color theme, light or dark mode, and add their own pictures, without changing how the app is organized.

## 2. User stories

- As a student, I see a cheerful, rounded, easy-to-read app on every screen.
- As a student, I pick my color theme from a palette (or my own color) and choose light, dark or automatic mode.
- As a student, I add a profile photo, a banner picture on my home screen, and a cover picture for each subject.
- As a student, my choices follow me when I sign in on another device.

## 3. Acceptance criteria

- [ ] **AC1** — Every screen uses the friendly design: Nunito font, rounded shapes, the chosen theme color, and subject colors on subject cards (approved mockup v3).
- [x] **AC2** — Given the Appearance screen, when I tap one of the 16 palette colors, then the whole app changes to that color at once and the choice is saved to my account.
- [ ] **AC3** — Given the Appearance screen, when I pick a custom color with the hue slider and confirm, then the app uses that color and it is saved.
- [x] **AC4** — Given the Appearance screen, when I choose Light, Dark or Auto, then the app follows that mode (Auto = the device setting) and it is saved.
- [x] **AC5** — Given I pick a profile photo, then it replaces the letter avatar on the home and profile screens. I can remove it.
- [x] **AC6** — Given I pick a home banner picture, then it is shown at the top of the home screen. I can remove it.
- [x] **AC7** — Given a subject's menu, when I pick a cover picture, then it is shown on that subject's card instead of its letter. I can remove it.
- [x] **AC8** — Pictures are shrunk before saving (photo and cover at most 400 px, banner at most 1200 × 500 px). A picture still larger than the limit after shrinking is refused with "This picture is too big. Try another one."
- [x] **AC9** — Signed out (sign-in, register, forgot password), the app uses the default theme (Sunny teal, Auto mode).
- [ ] **AC10** — Signing in on another device shows the same theme, mode and pictures.

## 4. UI

| Screen / route | Content | States |
|---|---|---|
| Sign in / Register / Forgot password | friendly header (logo bubble + greeting), rounded filled fields, main button | as F1 |
| Subjects (`/subjects`) | optional banner, "Hi {name}" + "What are we studying today?", avatar (photo or initial) → profile, subject cards tinted with the subject color, showing cover or initial; menu: Rename, Change picture, Remove picture, Delete | as F2 |
| Profile (`/profile`) | photo/initial avatar, name, email, **Appearance** row, Save, Sign out | as F1 |
| Appearance (`/profile/appearance`) | photo (Change / Remove), color palette (16 + Custom), mode (Light · Dark · Auto), home banner (Change / Remove) | error snackbar on failed save |
| Notes, editor, study hub | same structure, restyled | as F2/F3 |

Reference: the approved mockups "friendly" (v3) and "themes and pictures" in the chat with the agent.

## 5. Data

- Entity `Appearance { int colorValue; AppearanceMode mode; Uint8List? photo; Uint8List? banner }`, `AppearanceMode { light, dark, system }`.
- `Subject` gains `Uint8List? cover`.
- Firestore (added to `docs/architecture.md` § 8):
  - `users/{uid}`: `themeColor: int?`, `themeMode: string?` (`light` · `dark` · `system`), `photo: string?` (base64 JPEG), `banner: string?` (base64 JPEG)
  - `users/{uid}/subjects/{subjectId}`: `cover: string?` (base64 JPEG)
- Pictures live inside the documents (no Firebase Storage: it needs the paid Blaze plan). The size limits keep each document far below Firestore's 1 MiB limit.

## 6. Architecture slice

- domain: `features/appearance/domain/` — `Appearance`, `AppearanceMode`, `AppearanceRules` (palette, default, size limits), `AppearanceRepository`, use cases `WatchAppearance`, `SaveTheme`, `SetProfilePhoto`, `SetHomeBanner`; `features/subjects/domain/usecases/set_subject_cover.dart`
- data: `AppearanceModel`, `AppearanceRepositoryImpl` (reads/merges `users/{uid}`); `SubjectModel.cover`, `SubjectsRepository.setCover`
- presentation: `AppearanceCubit` (app-wide, follows sign-in), `AppearancePage`/`AppearanceView`, palette and custom-color widgets; restyled pages and widgets
- core: `AppTheme.build(color, brightness)` with Nunito; `core/widgets/pick_image.dart` (wraps `image_picker`), `core/widgets/chunky.dart` (raised button look), `core/widgets/picture_avatar.dart` (photo or initial), `core/widgets/friendly_header.dart`, `core/widgets/icon_bubble.dart`, `core/utils/picture_codec.dart` (base64); DI and the `/profile/appearance` route
- packages: `image_picker`; font files `assets/fonts/Nunito-*.ttf` (SIL Open Font License)

## 7. Errors and edge cases

| Situation | Expected behavior |
|---|---|
| Save fails (permission, network error) | The change shows at once; if saving fails it goes back to the previous choice and a snackbar shows the message |
| User cancels the picture picker | Nothing changes |
| Picture over the size limit | ValidationFailure "This picture is too big. Try another one." |
| Stored color/mode missing or invalid | Default theme (Sunny teal, Auto) |

## 8. Tests required

- Use cases: WatchAppearance, SaveTheme, SetProfilePhoto (size check), SetHomeBanner (size check), SetSubjectCover (size check)
- Data: AppearanceModel fromMap/toMap; SubjectModel cover
- Cubits: AppearanceCubit (default when signed out, follows the user, save success/failure), SubjectsCubit.setCover
- Widgets: existing screen tests updated; Appearance view shows palette and mode

## 9. Out of scope

Pictures or PDFs inside notes (still text only, see overview), custom fonts per user, animated themes, per-subject icons.

## 10. Open questions

- Should the teacher's Stitch screens replace this design later? (Stitch key not yet set up.)
