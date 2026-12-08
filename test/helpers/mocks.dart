import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/appearance/domain/repositories/appearance_repository.dart';
import 'package:studybuddy/features/appearance/domain/usecases/save_theme.dart';
import 'package:studybuddy/features/appearance/domain/usecases/set_home_banner.dart';
import 'package:studybuddy/features/appearance/domain/usecases/set_profile_photo.dart';
import 'package:studybuddy/features/appearance/domain/usecases/watch_appearance.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/count_notes.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/set_subject_cover.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSignIn extends Mock implements SignIn {}

class MockRegister extends Mock implements Register {}

class MockSignOut extends Mock implements SignOut {}

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountNotes extends Mock implements CountNotes {}

class MockWatchNotes extends Mock implements WatchNotes {}

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockSummarizeNote extends Mock implements SummarizeNote {}

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockSetSubjectCover extends Mock implements SetSubjectCover {}

class MockAppearanceRepository extends Mock implements AppearanceRepository {}

class MockWatchAppearance extends Mock implements WatchAppearance {}

class MockSaveTheme extends Mock implements SaveTheme {}

class MockSetProfilePhoto extends Mock implements SetProfilePhoto {}

class MockSetHomeBanner extends Mock implements SetHomeBanner {}
