import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/pick_image.dart';
import '../../../appearance/domain/appearance_rules.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/home_header.dart';
import '../widgets/subject_form_sheet.dart';
import '../widgets/subject_tile.dart';

class SubjectsView extends StatelessWidget {
  const SubjectsView({
    super.key,
    this.userName = '',
    this.photo,
    this.banner,
    this.onOpenProfile,
  });

  final String userName;
  final Uint8List? photo;
  final Uint8List? banner;

  /// Opens the profile. Defaults to pushing `/profile`; the page passes its
  /// own so it can refresh the greeting when the user comes back.
  final VoidCallback? onOpenProfile;

  Future<void> _pickCover(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final bytes = await pickImage(
      maxWidth: AppearanceRules.photoMaxSide,
      maxHeight: AppearanceRules.photoMaxSide,
      quality: AppearanceRules.imageQuality,
    );
    if (bytes != null) await cubit.setCover(subject.id, bytes);
  }

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectFormSheet(context);
    if (result == null) return;
    await cubit.createSubject(name: result.name, colorValue: result.colorValue);
  }

  Future<void> _rename(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectFormSheet(
      context,
      initialName: subject.name,
      showColors: false,
    );
    if (result == null) return;
    await cubit.renameSubject(subjectId: subject.id, name: result.name);
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subject.id);
    if (!context.mounted) return;
    final notes = switch (count) {
      null => 'all its notes',
      1 => 'its 1 note',
      _ => 'its $count notes',
    };
    final confirmed = await showConfirmDialog(
      context,
      message: 'Delete ${subject.name} and $notes?',
      confirmLabel: 'Delete',
    );
    if (confirmed) await cubit.deleteSubject(subject.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeHeader(
              userName: userName,
              photo: photo,
              banner: banner,
              onOpenProfile:
                  onOpenProfile ?? () => context.push(AppRoutes.profile),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    return BlocConsumer<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) => current.actionError != null,
      listener: (context, state) =>
          showMessageSnackBar(context, state.actionError!),
      builder: (context, state) => switch (state.status) {
        SubjectsStatus.initial ||
        SubjectsStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        SubjectsStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? '',
            onRetry: context.read<SubjectsCubit>().start,
          ),
        SubjectsStatus.success when state.subjects.isEmpty => EmptyStateView(
            icon: Icons.menu_book_outlined,
            message: 'No subjects yet',
            actionLabel: 'Create your first subject',
            onAction: () => _create(context),
          ),
        SubjectsStatus.success => GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 160,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
            ),
            itemCount: state.subjects.length,
            itemBuilder: (context, index) {
              final subject = state.subjects[index];
              return SubjectTile(
                subject: subject,
                onTap: () => context.push(
                  AppRoutes.subjectNotesPath(subject.id),
                  extra: subject.name,
                ),
                onRename: () => _rename(context, subject),
                onDelete: () => _delete(context, subject),
                onPickCover: () => _pickCover(context, subject),
                onRemoveCover: () =>
                    context.read<SubjectsCubit>().setCover(subject.id, null),
              );
            },
          ),
      },
    );
  }
}
