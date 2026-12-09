import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/tts/tts_service.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../words/presentation/widgets/word_widgets.dart';
import '../../domain/entities/review.dart';
import '../../domain/services/answer_grader.dart';
import '../cubit/review_session_cubit.dart';
import '../widgets/review_labels.dart';

/// Một phiên ôn tập theo [mode]. Đóng màn hình trả về `true` nếu đã ôn ít nhất một thẻ.
class ReviewPage extends StatelessWidget {
  const ReviewPage({required this.mode, super.key});

  final ReviewMode mode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReviewSessionCubit>(param1: mode)..start(),
      child: const _ReviewView(),
    );
  }
}

class _ReviewView extends StatelessWidget {
  const _ReviewView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ReviewSessionCubit, ReviewSessionState>(
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.pop(state.reviewed > 0);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => context.pop(state.reviewed > 0),
              ),
              title: Text(state.mode.label(context)),
              actions: [
                if (state.status == SessionStatus.inProgress)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: Center(
                      child: Text(l10n.sessionProgress(state.reviewed, state.queue.length)),
                    ),
                  ),
              ],
            ),
            body: Column(
              children: [
                if (state.unsaved > 0)
                  MaterialBanner(
                    content: Text(l10n.unsavedReviews(state.unsaved)),
                    leading: const Icon(Icons.cloud_off),
                    actions: [
                      TextButton(
                        onPressed: context.read<ReviewSessionCubit>().retryUnsaved,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                Expanded(
                  child: switch (state.status) {
                    SessionStatus.loading => const AppLoadingView(),
                    SessionStatus.failure => AppErrorView(
                      message: state.failure!.localizedMessage(context),
                      onRetry: context.read<ReviewSessionCubit>().start,
                    ),
                    SessionStatus.empty => _DoneView(title: l10n.allDoneToday, state: state),
                    SessionStatus.finished => _DoneView(title: l10n.sessionDone, state: state),
                    SessionStatus.inProgress => _CardView(
                      key: ValueKey('${state.current!.cardId}-${state.reviewed}'),
                      state: state,
                    ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.state, super.key});

  final ReviewSessionState state;

  @override
  Widget build(BuildContext context) {
    final card = state.current!;
    final answered = state.phase == CardPhase.answered;
    final mode = state.currentMode;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: switch (mode) {
              ReviewMode.flashcard => _FlashcardBody(card: card, answered: answered),
              ReviewMode.choice => _ChoiceBody(card: card, state: state),
              ReviewMode.typing || ReviewMode.dictation => _TypingBody(
                card: card,
                state: state,
                dictation: mode == ReviewMode.dictation,
              ),
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _ActionBar(card: card, state: state),
          ),
        ),
      ],
    );
  }
}

/// Nút ở cuối màn hình: "Hiện đáp án" → 4 nút chấm (flashcard) hoặc "Tiếp tục" với mức chấm tự động.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.card, required this.state});

  final ReviewCard card;
  final ReviewSessionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ReviewSessionCubit>();

    if (state.phase == CardPhase.question) {
      return switch (state.currentMode) {
        ReviewMode.flashcard => FilledButton(onPressed: cubit.reveal, child: Text(l10n.showAnswer)),
        _ => const SizedBox.shrink(),
      };
    }

    final suggested = state.suggestedRating;
    if (state.currentMode != ReviewMode.flashcard && suggested != null) {
      return FilledButton(
        onPressed: () => cubit.rate(suggested),
        child: Text(
          '${l10n.continueLabel}  ·  ${formatInterval(context, card.nextIntervals.of(suggested))}',
        ),
      );
    }

    return Row(
      children: [
        for (final rating in ReviewRating.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  padding: EdgeInsets.zero,
                  foregroundColor: rating.color(context),
                ),
                onPressed: () => cubit.rate(rating),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rating.label(context),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      formatInterval(context, card.nextIntervals.of(rating)),
                      style: context.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TermHeader extends StatelessWidget {
  const _TermHeader({required this.card});

  final ReviewCard card;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                card.term,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: context.l10n.pronounce,
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: () => getIt<TtsService>().speak(card.term),
            ),
          ],
        ),
        WordHeadline(term: '', partOfSpeech: card.partOfSpeech, ipa: card.ipa),
        const SizedBox(height: AppSpacing.sm),
        LearningStatusChip(card.status),
      ],
    );
  }
}

class _AnswerDetails extends StatelessWidget {
  const _AnswerDetails({required this.card, this.showMeaning = true});

  final ReviewCard card;
  final bool showMeaning;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: AppSpacing.xl),
        if (showMeaning)
          Text(card.meaning, textAlign: TextAlign.center, style: context.textTheme.titleLarge),
        for (final example in card.examples) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            example.text,
            style: context.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
          ),
          if (example.translation != null)
            Text(
              example.translation!,
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
        ],
        if (card.note != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(card.note!, style: context.textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _FlashcardBody extends StatelessWidget {
  const _FlashcardBody({required this.card, required this.answered});

  final ReviewCard card;
  final bool answered;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xl),
        _TermHeader(card: card),
        if (answered) _AnswerDetails(card: card),
      ],
    );
  }
}

class _ChoiceBody extends StatelessWidget {
  const _ChoiceBody({required this.card, required this.state});

  final ReviewCard card;
  final ReviewSessionState state;

  @override
  Widget build(BuildContext context) {
    final answered = state.phase == CardPhase.answered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        _TermHeader(card: card),
        const SizedBox(height: AppSpacing.lg),
        Text(
          context.l10n.chooseMeaning,
          textAlign: TextAlign.center,
          style: context.textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final option in card.choices!)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _ChoiceButton(
              text: option,
              state: !answered
                  ? null
                  : option == card.meaning
                  ? true
                  : option == state.selectedChoice
                  ? false
                  : null,
              onTap: answered ? null : () => context.read<ReviewSessionCubit>().choose(option),
            ),
          ),
        if (answered) _AnswerDetails(card: card, showMeaning: false),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({required this.text, required this.state, required this.onTap});

  final String text;

  /// true = đáp án đúng, false = đã chọn sai, null = bình thường.
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      true => context.semantic.success,
      false => context.colors.error,
      null => context.colors.outline,
    };
    return OutlinedButton(
      onPressed: onTap ?? () {},
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: color, width: state == null ? 1 : 2),
        backgroundColor: state == null ? null : color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: state == null ? null : color),
      ),
    );
  }
}

/// Gõ lại từ (nhìn nghĩa) hoặc nghe rồi viết (nghe phát âm).
class _TypingBody extends StatefulWidget {
  const _TypingBody({required this.card, required this.state, required this.dictation});

  final ReviewCard card;
  final ReviewSessionState state;
  final bool dictation;

  @override
  State<_TypingBody> createState() => _TypingBodyState();
}

class _TypingBodyState extends State<_TypingBody> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.dictation) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => getIt<TtsService>().speak(widget.card.term),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<ReviewSessionCubit>();
    final state = cubit.state;
    if (state.phase == CardPhase.question) {
      cubit.checkTyped(_controller.text);
    } else if (state.suggestedRating != null) {
      cubit.rate(state.suggestedRating!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = widget.card;
    final answered = widget.state.phase == CardPhase.answered;
    final tts = getIt<TtsService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        if (widget.dictation) ...[
          Text(
            l10n.listenAndType,
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                iconSize: 40,
                icon: const Icon(Icons.volume_up),
                onPressed: () => tts.speak(card.term),
              ),
              const SizedBox(width: AppSpacing.md),
              IconButton.outlined(
                icon: const Icon(Icons.slow_motion_video),
                tooltip: l10n.listenSlowly,
                onPressed: () => tts.speak(card.term, slow: true),
              ),
            ],
          ),
        ] else ...[
          Text(l10n.typeTheWord, textAlign: TextAlign.center, style: context.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(card.meaning, textAlign: TextAlign.center, style: context.textTheme.headlineSmall),
          if (card.partOfSpeech.abbreviation != '—')
            Text(
              card.partOfSpeech.abbreviation,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall,
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _controller,
          autofocus: true,
          enabled: !answered,
          autocorrect: false,
          enableSuggestions: false,
          textAlign: TextAlign.center,
          style: context.textTheme.titleLarge,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(hintText: l10n.yourAnswer),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!answered) FilledButton(onPressed: _submit, child: Text(l10n.check)),
        if (answered) ...[
          _TypedResult(match: widget.state.typedMatch!, card: card),
          _AnswerDetails(card: card, showMeaning: widget.dictation),
        ],
      ],
    );
  }
}

class _TypedResult extends StatelessWidget {
  const _TypedResult({required this.match, required this.card});

  final AnswerMatch match;
  final ReviewCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (text, color, icon) = switch (match) {
      AnswerMatch.exact => (l10n.answerCorrect, context.semantic.success, Icons.check_circle),
      AnswerMatch.typo => (l10n.answerAlmost, context.semantic.warning, Icons.info),
      AnswerMatch.wrong => (l10n.answerWrong, context.colors.error, Icons.cancel),
    };
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.sm),
            Text(text, style: context.textTheme.titleMedium?.copyWith(color: color)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _TermHeader(card: card),
      ],
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.title, required this.state});

  final String title;
  final ReviewSessionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accuracy = state.reviewed == 0 ? 0 : (state.correct * 100 / state.reviewed).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_outlined, size: 72, color: context.colors.primary),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: context.textTheme.headlineSmall, textAlign: TextAlign.center),
            if (state.reviewed > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Text(l10n.reviewedCards(state.reviewed)),
              Text(l10n.accuracy(accuracy)),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () => context.pop(state.reviewed > 0),
              child: Text(l10n.backHome),
            ),
          ],
        ),
      ),
    );
  }
}
