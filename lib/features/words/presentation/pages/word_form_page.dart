import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/tts/tts_service.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/entities/permissions.dart';
import '../../../auth/presentation/widgets/permission_gate.dart';
import '../../domain/entities/word.dart';
import '../cubit/word_form_cubit.dart';
import '../widgets/word_widgets.dart';

/// Thêm từ mới ([wordId] null) hoặc sửa từ. Đóng màn hình trả về `true` nếu dữ liệu đã thay đổi.
class WordFormPage extends StatelessWidget {
  const WordFormPage({this.wordId, super.key});

  final String? wordId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WordFormCubit>()..load(wordId),
      child: _WordFormView(isEdit: wordId != null),
    );
  }
}

class _ExampleFields {
  _ExampleFields([WordExample? example])
    : text = TextEditingController(text: example?.text),
      translation = TextEditingController(text: example?.translation);

  final TextEditingController text;
  final TextEditingController translation;

  void dispose() {
    text.dispose();
    translation.dispose();
  }
}

class _WordFormView extends StatefulWidget {
  const _WordFormView({required this.isEdit});

  final bool isEdit;

  @override
  State<_WordFormView> createState() => _WordFormViewState();
}

class _WordFormViewState extends State<_WordFormView> {
  final _formKey = GlobalKey<FormState>();
  final _term = TextEditingController();
  final _ipa = TextEditingController();
  final _meaning = TextEditingController();
  final _note = TextEditingController();
  final List<_ExampleFields> _examples = [];
  final List<String> _tags = [];
  PartOfSpeech _partOfSpeech = PartOfSpeech.other;
  bool _filled = false;

  @override
  void dispose() {
    for (final c in [_term, _ipa, _meaning, _note]) {
      c.dispose();
    }
    for (final e in _examples) {
      e.dispose();
    }
    super.dispose();
  }

  void _fill(Word? word) {
    if (_filled) return;
    _filled = true;
    if (word == null) return;
    _term.text = word.term;
    _ipa.text = word.ipa ?? '';
    _meaning.text = word.meaning;
    _note.text = word.note ?? '';
    _partOfSpeech = word.partOfSpeech;
    _examples.addAll(word.examples.map(_ExampleFields.new));
    _tags.addAll(word.tags);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<WordFormCubit>().save(
      WordInput(
        term: _term.text,
        meaning: _meaning.text,
        partOfSpeech: _partOfSpeech,
        ipa: _ipa.text,
        note: _note.text,
        examples: [
          for (final e in _examples)
            if (e.text.text.trim().isNotEmpty)
              WordExample(text: e.text.text, translation: e.translation.text),
        ],
        tags: _tags,
        audioUrl: context.read<WordFormCubit>().state.word?.audioUrl,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteWordConfirm(_term.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if ((ok ?? false) && mounted) await context.read<WordFormCubit>().delete();
  }

  void _addTag(String raw) {
    final tag = raw.trim();
    if (tag.isEmpty || _tags.any((t) => t.toLowerCase() == tag.toLowerCase())) return;
    setState(() => _tags.add(tag));
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? context.l10n.fieldRequired : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<WordFormCubit, WordFormState>(
      listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
      listener: (context, state) {
        switch (state.status) {
          case WordFormStatus.saved:
            context.showSnackBar(l10n.wordSaved);
            context.pop(true);
          case WordFormStatus.deleted:
            context.showSnackBar(l10n.wordDeleted);
            context.pop(true);
          default:
            if (state.failure != null && state.status == WordFormStatus.ready) {
              context.showSnackBar(state.failure!.localizedMessage(context), isError: true);
            }
        }
      },
      builder: (context, state) {
        if (state.status == WordFormStatus.loading) {
          return Scaffold(appBar: AppBar(), body: const AppLoadingView());
        }
        if (state.status == WordFormStatus.failure) {
          return Scaffold(
            appBar: AppBar(),
            body: AppErrorView(message: state.failure!.localizedMessage(context)),
          );
        }
        _fill(state.word);
        final saving = state.status == WordFormStatus.saving;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.isEdit ? l10n.editWord : l10n.addWord),
            actions: [
              if (widget.isEdit)
                PopupMenuButton<String>(
                  onSelected: (value) => switch (value) {
                    'reset' => context.read<WordFormCubit>().resetProgress(),
                    _ => _confirmDelete(),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'reset', child: Text(l10n.resetProgress)),
                    if (context.read<WordFormCubit>().state.word != null)
                      PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (state.word != null) ...[
                  _ProgressBanner(word: state.word!),
                  const SizedBox(height: AppSpacing.md),
                ],
                TextFormField(
                  controller: _term,
                  decoration: InputDecoration(
                    labelText: l10n.term,
                    suffixIcon: IconButton(
                      tooltip: l10n.pronounce,
                      icon: const Icon(Icons.volume_up_outlined),
                      onPressed: () => getIt<TtsService>().speak(_term.text),
                    ),
                  ),
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: _required,
                  maxLength: 200,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<PartOfSpeech>(
                        initialValue: _partOfSpeech,
                        // Ô chỉ rộng nửa dòng: co theo ô, cắt chữ dài thay vì tràn.
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l10n.partOfSpeech),
                        items: [
                          for (final pos in PartOfSpeech.values)
                            DropdownMenuItem(
                              value: pos,
                              child: Text(
                                pos == PartOfSpeech.other
                                    ? l10n.notSpecified
                                    : '${pos.name} (${pos.abbreviation})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (pos) =>
                            setState(() => _partOfSpeech = pos ?? PartOfSpeech.other),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextFormField(
                        controller: _ipa,
                        decoration: InputDecoration(
                          labelText: l10n.ipa,
                          hintText: '/rɪˈzɪl.i.ənt/',
                        ),
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _meaning,
                  decoration: InputDecoration(labelText: l10n.meaning),
                  validator: _required,
                  minLines: 1,
                  maxLines: 4,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionTitle(l10n.examples),
                for (final (index, example) in _examples.indexed) ...[
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: example.text,
                                  decoration: InputDecoration(
                                    labelText: l10n.exampleSentence,
                                    isDense: true,
                                  ),
                                  maxLines: null,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => _examples.removeAt(index).dispose()),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextFormField(
                            controller: example.translation,
                            decoration: InputDecoration(
                              labelText: l10n.exampleTranslation,
                              isDense: true,
                            ),
                            maxLines: null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_examples.length < 10)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _examples.add(_ExampleFields())),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addExample),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                _SectionTitle(l10n.tags),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final tag in _tags)
                      InputChip(
                        label: Text(tag),
                        onDeleted: () => setState(() => _tags.remove(tag)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _TagInput(
                  suggestions: state.tagSuggestions.where((s) => !_tags.contains(s)).toList(),
                  onAdd: _addTag,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _note,
                  decoration: InputDecoration(labelText: l10n.note),
                  minLines: 1,
                  maxLines: 5,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: PermissionGate(
                permission: widget.isEdit
                    ? Permissions.vocabularyUpdate
                    : Permissions.vocabularyCreate,
                child: FilledButton(
                  onPressed: saving ? null : _save,
                  child: saving
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: context.textTheme.titleSmall),
  );
}

class _ProgressBanner extends StatelessWidget {
  const _ProgressBanner({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = word.due;
    return Row(
      children: [
        LearningStatusChip(word.status),
        const SizedBox(width: AppSpacing.sm),
        if (word.status != LearningStatus.newWord && due != null)
          Expanded(
            child: Text(
              l10n.nextReviewOn(MaterialLocalizations.of(context).formatMediumDate(due.toLocal())),
              style: context.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _TagInput extends StatefulWidget {
  const _TagInput({required this.suggestions, required this.onAdd});

  final List<String> suggestions;
  final ValueChanged<String> onAdd;

  @override
  State<_TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<_TagInput> {
  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      optionsBuilder: (value) {
        final text = value.text.trim().toLowerCase();
        if (text.isEmpty) return const Iterable<String>.empty();
        return widget.suggestions.where((s) => s.toLowerCase().contains(text));
      },
      onSelected: widget.onAdd,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextField(
        controller: controller,
        focusNode: focusNode,
        decoration: InputDecoration(
          hintText: context.l10n.addTagHint,
          prefixIcon: const Icon(Icons.sell_outlined),
          isDense: true,
        ),
        onSubmitted: (value) {
          widget.onAdd(value);
          controller.clear();
          focusNode.requestFocus();
        },
      ),
    );
  }
}
