import 'package:bloc_test/bloc_test.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_cubit.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

class MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

class MockAppearanceCubit extends MockCubit<AppearanceState>
    implements AppearanceCubit {}
