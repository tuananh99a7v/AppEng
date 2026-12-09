import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/tts/tts_service.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/practice.dart';
import '../cubit/practice_session_cubit.dart';
import '../widgets/grammar_widgets.dart';

/// Một lượt bài tập (tối đa 10 bài) theo [type].
class PracticeSessionPage extends StatelessWidget {
  const PracticeSessionPage({required this.type, super.key});

  final PracticeType type;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PracticeSessionCubit>(param1: type)..load(),
      child: const _SessionView(),
    );
  }
}

extension PracticeTypeL10n on PracticeType {
  String title(BuildContext context) => switch (this) {
    PracticeType.cloze => context.l10n.exerciseCloze,
    PracticeType.sentence => context.l10n.exerciseSentence,
    PracticeType.translation => context.l10n.exerciseTranslation,
  };

  String emptyMessage(BuildContext context) => switch (this) {
    PracticeType.cloze => context.l10n.practiceEmptyCloze,
    PracticeType.sentence => context.l10n.practiceEmptySentence,
    PracticeType.translation => context.l10n.practiceEmptyTranslation,
  };
}

class _SessionView extends StatefulWidget {
  const _SessionView();

  @override
  State<_SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<_SessionView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<PracticeSessionCubit>().submit(_controller.text);
  }

  void _next() {
    _controller.clear();
    context.read<PracticeSessionCubit>().next();
  }

  void _skip() {
    _controller.clear();
    context.read<PracticeSessionCubit>().skip();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PracticeSessionCubit, PracticeSessionState>(
      listenWhen: (a, b) =>
          b.failure != null && a.failure != b.failure && b.phase == PracticePhase.answering,
      listener: (context, state) =>
          context.showSnackBar(state.failure!.localizedMessage(context), isError: true),
      builder: (context, state) {
        final total = state.exercises.length;
        return Scaffold(
          appBar: AppBar(
            title: Text(state.type.title(context)),
            bottom: total == 0 || state.phase == PracticePhase.finished
                ? null
                : PreferredSize(
                    preferredSize: const Size.fromHeight(4),
                    child: LinearProgressIndicator(value: (state.index + 1) / total),
                  ),
            actions: [
              if (total > 0 && state.phase != PracticePhase.finished)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: Text('${state.index + 1}/$total'),
                  ),
                ),
            ],
          ),
          body: switch (state.phase) {
            PracticePhase.loading => const AppLoadingView(),
            PracticePhase.failure => AppErrorView(
              message: state.failure!.localizedMessage(context),
              onRetry: () => context.read<PracticeSessionCubit>().load(),
            ),
            PracticePhase.empty => AppEmptyView(message: state.type.emptyMessage(context)),
            PracticePhase.finished => _Summary(state: state),
            _ => _ExerciseView(
              state: state,
              controller: _controller,
              onSubmit: _submit,
              onNext: _next,
              onSkip: _skip,
            ),
          },
        );
      },
    );
  }
}

class _ExerciseView extends StatelessWidget {
  const _ExerciseView({
    required this.state,
    required this.controller,
    required this.onSubmit,
    required this.onNext,
    required this.onSkip,
  });

  final PracticeSessionState state;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exercise = state.current!;
    final answering = state.phase == PracticePhase.answering;
    final checking = state.phase == PracticePhase.checking;
    final feedback = state.feedback;
    final isLast = state.index + 1 >= state.exercises.length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _Prompt(exercise: exercise),
        const SizedBox(height: AppSpacing.lg),
        if (feedback == null)
          TextField(
            controller: controller,
            enabled: answering,
            autofocus: true,
            // Không để bàn phím tự sửa / gợi ý: đó chính là phần người học phải tự làm.
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: exercise.type == PracticeType.cloze
                ? TextInputType.visiblePassword
                : TextInputType.multiline,
            minLines: exercise.type == PracticeType.cloze ? 1 : 2,
            maxLines: exercise.type == PracticeType.cloze ? 1 : 5,
            textInputAction: exercise.type == PracticeType.cloze
                ? TextInputAction.done
                : TextInputAction.newline,
            onSubmitted: exercise.type == PracticeType.cloze ? (_) => onSubmit() : null,
            decoration: InputDecoration(
              labelText: exercise.type == PracticeType.cloze
                  ? l10n.typeMissingWord
                  : l10n.yourAnswer,
            ),
          )
        else
          _Feedback(exercise: exercise, answer: state.answer, feedback: feedback),
        const SizedBox(height: AppSpacing.lg),
        if (feedback == null) ...[
          FilledButton(
            onPressed: answering ? onSubmit : null,
            child: checking
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.check),
          ),
          TextButton(onPressed: answering ? onSkip : null, child: Text(l10n.skip)),
        ] else
          FilledButton(onPressed: onNext, child: Text(isLast ? l10n.seeResults : l10n.next)),
      ],
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.exercise});

  final PracticeExercise exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant);
    final (instruction, main, hint) = switch (exercise.type) {
      PracticeType.cloze => (
        l10n.typeMissingWord,
        exercise.prompt,
        l10n.hintMeaning(exercise.meaning),
      ),
      PracticeType.sentence => (
        l10n.writeSentenceWith(exercise.term),
        exercise.term,
        l10n.hintMeaning(exercise.meaning),
      ),
      PracticeType.translation => (
        l10n.translateToEnglish,
        exercise.prompt,
        l10n.useWordHint('${exercise.term} (${exercise.meaning})'),
      ),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(instruction, style: muted),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    main,
                    style: exercise.type == PracticeType.sentence
                        ? context.textTheme.headlineSmall
                        : context.textTheme.titleLarge,
                  ),
                ),
                if (exercise.type == PracticeType.sentence)
                  IconButton(
                    tooltip: l10n.pronounce,
                    icon: const Icon(Icons.volume_up_outlined),
                    onPressed: () => getIt<TtsService>().speak(exercise.term),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(hint, style: muted),
          ],
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.exercise, required this.answer, required this.feedback});

  final PracticeExercise exercise;
  final String answer;
  final PracticeFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final score = feedback.score;
    final color = score >= 80
        ? context.semantic.success
        : score >= 50
        ? context.semantic.warning
        : context.colors.error;
    final muted = context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(score >= 80 ? Icons.check_circle : Icons.error_outline, color: color, size: 32),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.scorePoints(score),
              style: context.textTheme.headlineSmall?.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.yourAnswer, style: muted),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: HighlightedText(text: answer.trim(), issues: feedback.issues),
          ),
        ),
        if (exercise.type != PracticeType.cloze && !feedback.usesWord)
          _Line(Icons.warning_amber, l10n.missingWord(exercise.term), context.semantic.warning),
        if (exercise.type == PracticeType.sentence && feedback.usedForm != null)
          _Line(Icons.check, l10n.usedForm(feedback.usedForm!), context.semantic.success),
        if (exercise.type != PracticeType.cloze)
          _Line(
            Icons.info_outline,
            feedback.grammarChecked ? l10n.grammarLimitNote : l10n.grammarNotChecked,
            context.colors.onSurfaceVariant,
          ),
        if (feedback.reference != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(switch (exercise.type) {
            PracticeType.cloze => l10n.correctAnswer,
            PracticeType.sentence => l10n.exampleFromWords,
            PracticeType.translation => l10n.originalSentence,
          }, style: muted),
          Card(
            color: context.colors.secondaryContainer,
            child: ListTile(
              title: Text(
                feedback.reference!,
                style: TextStyle(color: context.colors.onSecondaryContainer),
              ),
              trailing: IconButton(
                tooltip: l10n.pronounce,
                icon: const Icon(Icons.volume_up_outlined),
                onPressed: () => getIt<TtsService>().speak(feedback.reference!),
              ),
            ),
          ),
        ],
        if (exercise.type == PracticeType.translation)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(l10n.similarityNote, style: muted),
          ),
        if (feedback.issues.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.issuesFound(feedback.issues.length), style: context.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final issue in feedback.issues) GrammarIssueTile(issue: issue, text: answer.trim()),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final PracticeSessionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 64, color: context.semantic.streak),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.practiceDone, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.averageScore(state.averageScore), style: context.textTheme.titleLarge),
            Text(l10n.exercisesCount(state.scores.length)),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => context.read<PracticeSessionCubit>().load(),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.newRound),
            ),
            TextButton(onPressed: () => context.pop(), child: Text(l10n.close)),
          ],
        ),
      ),
    );
  }
}
