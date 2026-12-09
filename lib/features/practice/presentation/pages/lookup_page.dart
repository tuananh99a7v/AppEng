import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/tts/tts_service.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/entities/permissions.dart';
import '../../../auth/presentation/widgets/permission_gate.dart';
import '../../../words/domain/entities/word.dart';
import '../../domain/practice.dart';
import '../cubit/lookup_cubit.dart';

/// Tra từ: IPA, phát âm, nghĩa tiếng Việt gợi ý, định nghĩa Anh–Anh (kèm bản dịch), ví dụ, từ đồng nghĩa.
class LookupPage extends StatelessWidget {
  const LookupPage({this.initialTerm, super.key});

  final String? initialTerm;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<LookupCubit>();
        if (initialTerm?.trim().isNotEmpty ?? false) cubit.lookup(initialTerm!);
        return cubit;
      },
      child: _LookupView(initialTerm: initialTerm),
    );
  }
}

class _LookupView extends StatefulWidget {
  const _LookupView({this.initialTerm});

  final String? initialTerm;

  @override
  State<_LookupView> createState() => _LookupViewState();
}

class _LookupViewState extends State<_LookupView> {
  late final _controller = TextEditingController(text: widget.initialTerm);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search([String? value]) {
    FocusScope.of(context).unfocus();
    context.read<LookupCubit>().lookup(value ?? _controller.text);
  }

  Future<void> _save(WordLookup result) async {
    final saved = await context.push<bool>(AppRoutes.newWord, extra: result.toDraft());
    if ((saved ?? false) && mounted) _search(result.term);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lookupTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: TextField(
              controller: _controller,
              autofocus: widget.initialTerm == null,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: l10n.lookupHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: _search),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<LookupCubit, LookupState>(
              builder: (context, state) => switch (state.status) {
                LookupStatus.initial => const SizedBox.shrink(),
                LookupStatus.loading => const AppLoadingView(),
                LookupStatus.failure => AppErrorView(
                  message: state.failure!.localizedMessage(context),
                  onRetry: () => _search(state.term),
                ),
                LookupStatus.success => _LookupResult(
                  result: state.result!,
                  onSave: () => _save(state.result!),
                  onLookup: (term) {
                    _controller.text = term;
                    _search(term);
                  },
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LookupResult extends StatelessWidget {
  const _LookupResult({required this.result, required this.onSave, required this.onLookup});

  final WordLookup result;
  final VoidCallback onSave;
  final ValueChanged<String> onLookup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.term, style: context.textTheme.headlineMedium),
                  if (result.ipa != null || result.partOfSpeech != PartOfSpeech.other)
                    Text(
                      [
                        if (result.partOfSpeech != PartOfSpeech.other)
                          result.partOfSpeech.abbreviation,
                        ?result.ipa,
                      ].join('  '),
                      style: muted,
                    ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.pronounce,
              icon: const Icon(Icons.volume_up),
              onPressed: () => getIt<TtsService>().speak(result.term),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (!result.foundInDictionary) _Notice(l10n.lookupNotFound),
        if (!result.translated) _Notice(l10n.lookupNoTranslation),
        if (result.meaning != null)
          Card(
            color: context.colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.suggestedMeaning,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    result.meaning!,
                    style: context.textTheme.titleLarge?.copyWith(
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        PermissionGate(
          permission: Permissions.vocabularyCreate,
          child: result.existingWordId == null
              ? FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(l10n.saveToWords),
                )
              : OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.wordDetail(result.existingWordId!)),
                  icon: const Icon(Icons.bookmark_added),
                  label: Text('${l10n.alreadyInWords} · ${l10n.openWord}'),
                ),
        ),
        if (result.senses.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.definitions, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final (i, sense) in result.senses.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 28, child: Text('${i + 1}.', style: muted)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sense.partOfSpeech != PartOfSpeech.other)
                          Text(
                            sense.partOfSpeech.abbreviation,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                        Text(sense.definition, style: context.textTheme.bodyLarge),
                        if (sense.definitionVi != null) Text(sense.definitionVi!, style: muted),
                        if (sense.example != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              '“${sense.example}”',
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (result.synonyms.isNotEmpty) ...[
          Text(l10n.synonyms, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in result.synonyms)
                ActionChip(label: Text(s), onPressed: () => onLookup(s)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: context.colors.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
