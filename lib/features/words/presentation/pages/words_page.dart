import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/entities/permissions.dart';
import '../../../auth/presentation/widgets/permission_gate.dart';
import '../../domain/entities/word.dart';
import '../cubit/words_list_cubit.dart';
import '../widgets/word_widgets.dart';

class WordsPage extends StatelessWidget {
  const WordsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WordsListCubit>()
        ..load()
        ..loadTags(),
      child: const _WordsView(),
    );
  }
}

class _WordsView extends StatefulWidget {
  const _WordsView();

  @override
  State<_WordsView> createState() => _WordsViewState();
}

class _WordsViewState extends State<_WordsView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 400) context.read<WordsListCubit>().loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => context.read<WordsListCubit>().search(text),
    );
  }

  /// Tra từ có thể lưu từ mới vào kho → tải lại danh sách khi quay về.
  Future<void> _openLookup() async {
    final term = _searchController.text.trim();
    await context.push<void>(AppRoutes.lookup(term.isEmpty ? null : term));
    if (!mounted) return;
    final cubit = context.read<WordsListCubit>();
    await cubit.load();
    await cubit.loadTags();
  }

  Future<void> _open(String location) async {
    final changed = await context.push<bool>(location);
    if (changed == true && mounted) {
      final cubit = context.read<WordsListCubit>();
      await cubit.load();
      await cubit.loadTags();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.words),
        actions: [
          IconButton(
            tooltip: l10n.lookupTitle,
            icon: const Icon(Icons.manage_search),
            onPressed: _openLookup,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchWords,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _searchController,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: PermissionGate(
        permission: Permissions.vocabularyCreate,
        child: FloatingActionButton.extended(
          onPressed: () => _open(AppRoutes.newWord),
          icon: const Icon(Icons.add),
          label: Text(l10n.addWord),
        ),
      ),
      body: Column(
        children: [
          const _FilterBar(),
          Expanded(
            child: BlocBuilder<WordsListCubit, WordsListState>(
              builder: (context, state) => switch (state.status) {
                WordsListStatus.initial || WordsListStatus.loading => const AppLoadingView(),
                WordsListStatus.failure => AppErrorView(
                  message: state.failure!.localizedMessage(context),
                  onRetry: context.read<WordsListCubit>().load,
                ),
                WordsListStatus.success when state.items.isEmpty => AppEmptyView(
                  message: state.isFiltered ? l10n.noResults : l10n.noWords,
                ),
                WordsListStatus.success => RefreshIndicator(
                  onRefresh: context.read<WordsListCubit>().load,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index >= state.items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: AppLoadingView(),
                        );
                      }
                      final word = state.items[index];
                      return _WordTile(
                        word: word,
                        onTap: () => _open(AppRoutes.wordDetail(word.id)),
                      );
                    },
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<WordsListCubit, WordsListState>(
      buildWhen: (a, b) => a.query != b.query || a.tags != b.tags || a.totalCount != b.totalCount,
      builder: (context, state) {
        final cubit = context.read<WordsListCubit>();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.all),
                selected: state.query.status == null,
                onSelected: (_) => cubit.filterStatus(null),
              ),
              for (final status in LearningStatus.values) ...[
                const SizedBox(width: AppSpacing.xs),
                ChoiceChip(
                  label: Text(status.label(context)),
                  selected: state.query.status == status,
                  onSelected: (selected) => cubit.filterStatus(selected ? status : null),
                ),
              ],
              const SizedBox(width: AppSpacing.sm),
              if (state.tags.isNotEmpty)
                PopupMenuButton<String?>(
                  tooltip: l10n.tags,
                  onSelected: cubit.filterTag,
                  itemBuilder: (_) => [
                    PopupMenuItem(value: null, child: Text(l10n.allTags)),
                    for (final tag in state.tags)
                      PopupMenuItem(value: tag.name, child: Text('${tag.name} (${tag.wordCount})')),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sell_outlined, size: 18),
                    label: Text(state.query.tag ?? l10n.allTags),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.word, required this.onTap});

  final WordSummary word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: WordHeadline(term: word.term, partOfSpeech: word.partOfSpeech, ipa: word.ipa),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(word.meaning, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (word.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                word.tags.map((t) => '#$t').join('  '),
                style: context.textTheme.labelSmall?.copyWith(color: context.colors.primary),
              ),
            ),
        ],
      ),
      trailing: LearningStatusChip(word.status),
    );
  }
}
