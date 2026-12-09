import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/practice.dart';

extension GrammarIssueKindX on GrammarIssueKind {
  String label(BuildContext context) => switch (this) {
    GrammarIssueKind.grammar => context.l10n.issueGrammar,
    GrammarIssueKind.spelling => context.l10n.issueSpelling,
    GrammarIssueKind.punctuation => context.l10n.issuePunctuation,
    GrammarIssueKind.style => context.l10n.issueStyle,
  };

  Color color(BuildContext context) => switch (this) {
    GrammarIssueKind.grammar => context.colors.error,
    GrammarIssueKind.spelling => context.semantic.warning,
    GrammarIssueKind.punctuation => context.colors.primary,
    GrammarIssueKind.style => context.colors.outline,
  };
}

/// Văn bản có gạch chân các đoạn lỗi (màu theo loại lỗi).
class HighlightedText extends StatelessWidget {
  const HighlightedText({required this.text, required this.issues, this.style, super.key});

  final String text;
  final List<GrammarIssue> issues;
  final TextStyle? style;

  /// Tách [text] thành các đoạn (đoạn thường, đoạn lỗi). Lỗi chồng lấn / vị trí sai bị bỏ qua.
  static List<(String, GrammarIssue?)> segments(String text, List<GrammarIssue> issues) {
    final sorted = [...issues]..sort((a, b) => a.offset.compareTo(b.offset));
    final result = <(String, GrammarIssue?)>[];
    var cursor = 0;
    for (final issue in sorted) {
      final end = issue.offset + issue.length;
      if (issue.offset < cursor || end > text.length || issue.length <= 0) continue;
      if (issue.offset > cursor) result.add((text.substring(cursor, issue.offset), null));
      result.add((text.substring(issue.offset, end), issue));
      cursor = end;
    }
    if (cursor < text.length) result.add((text.substring(cursor), null));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.textTheme.bodyLarge;
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final (part, issue) in segments(text, issues))
            issue == null
                ? TextSpan(text: part)
                : TextSpan(
                    text: part,
                    style: TextStyle(
                      color: issue.kind.color(context),
                      backgroundColor: issue.kind.color(context).withValues(alpha: 0.12),
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.wavy,
                      decorationColor: issue.kind.color(context),
                    ),
                  ),
        ],
      ),
    );
  }
}

/// Một lỗi: đoạn sai → gợi ý sửa, giải thích (có nút dịch sang tiếng Việt).
class GrammarIssueTile extends StatefulWidget {
  const GrammarIssueTile({required this.issue, required this.text, this.onApply, super.key});

  final GrammarIssue issue;
  final String text;
  final ValueChanged<String>? onApply;

  @override
  State<GrammarIssueTile> createState() => _GrammarIssueTileState();
}

class _GrammarIssueTileState extends State<GrammarIssueTile> {
  String? _translated;
  bool _translating = false;

  Future<void> _translate() async {
    setState(() => _translating = true);
    final result = await getIt<PracticeRepository>().translate(widget.issue.message);
    if (!mounted) return;
    setState(() {
      _translating = false;
      _translated = result.dataOrNull;
    });
    result.fold((f) => context.showSnackBar(f.localizedMessage(context), isError: true), (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final issue = widget.issue;
    final color = issue.kind.color(context);
    final fragment = issue.fragmentOf(widget.text);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    issue.kind.label(context),
                    style: context.textTheme.labelMedium?.copyWith(color: color),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    fragment,
                    style: context.textTheme.bodyLarge?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_translated == null)
                  _translating
                      ? const Padding(
                          padding: EdgeInsets.all(AppSpacing.sm),
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: _translate,
                          icon: const Icon(Icons.translate, size: 18),
                          label: Text(context.l10n.translateMessage),
                        ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(issue.message),
            if (_translated != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _translated!,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (issue.replacements.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final r in issue.replacements)
                    widget.onApply == null
                        ? Chip(label: Text(r.isEmpty ? '∅' : r))
                        : ActionChip(
                            avatar: const Icon(Icons.auto_fix_high, size: 18),
                            label: Text(r.isEmpty ? '∅' : r),
                            onPressed: () => widget.onApply!(r),
                          ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
