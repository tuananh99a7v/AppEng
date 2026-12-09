import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/practice.dart';
import '../cubit/grammar_cubit.dart';
import '../widgets/grammar_widgets.dart';

/// Kiểm tra ngữ pháp: nhập văn bản → lỗi được tô màu, chạm gợi ý để sửa (tự kiểm tra lại).
class GrammarPage extends StatelessWidget {
  const GrammarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<GrammarCubit>(), child: const _GrammarView());
  }
}

class _GrammarView extends StatefulWidget {
  const _GrammarView();

  @override
  State<_GrammarView> createState() => _GrammarViewState();
}

class _GrammarViewState extends State<_GrammarView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Vị trí lỗi tính trên văn bản đã kiểm tra. Nếu người dùng đã sửa ô nhập sau đó thì kiểm tra lại
  /// văn bản hiện tại thay vì áp gợi ý (tránh ghi đè phần vừa gõ).
  Future<void> _apply(GrammarIssue issue, String replacement) async {
    final cubit = context.read<GrammarCubit>();
    if (_controller.text != cubit.state.text) {
      await cubit.check(_controller.text);
      return;
    }
    final text = await cubit.apply(issue, replacement);
    if (!mounted) return;
    _controller.text = text;
  }

  void _check() {
    FocusScope.of(context).unfocus();
    context.read<GrammarCubit>().check(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.grammarTitle)),
      body: BlocConsumer<GrammarCubit, GrammarState>(
        listenWhen: (a, b) => a.status != b.status && b.status == GrammarStatus.failure,
        listener: (context, state) =>
            context.showSnackBar(state.failure!.localizedMessage(context), isError: true),
        builder: (context, state) {
          final checking = state.status == GrammarStatus.checking;
          final done = state.status == GrammarStatus.done;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              TextField(
                controller: _controller,
                minLines: 4,
                maxLines: 10,
                maxLength: 2000,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(hintText: l10n.grammarHint),
              ),
              FilledButton.icon(
                onPressed: checking ? null : _check,
                icon: checking
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.spellcheck),
                label: Text(l10n.check),
              ),
              if (done) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: HighlightedText(text: state.text, issues: state.issues),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.issues.isEmpty)
                  ListTile(
                    leading: Icon(Icons.check_circle, color: context.semantic.success),
                    title: Text(l10n.noIssues),
                    subtitle: Text(l10n.grammarLimitNote),
                  )
                else ...[
                  Text(l10n.issuesFound(state.issues.length), style: context.textTheme.titleMedium),
                  Text(
                    l10n.tapToApply,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final issue in state.issues)
                    GrammarIssueTile(
                      key: ValueKey('${state.text.hashCode}-${issue.offset}-${issue.message}'),
                      issue: issue,
                      text: state.text,
                      onApply: (replacement) => _apply(issue, replacement),
                    ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}
