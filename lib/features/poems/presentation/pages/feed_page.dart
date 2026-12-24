import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/poem_topics.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/poem.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../blocks/presentation/blocked_store.dart';
import '../cubit/feed_cubit.dart';
import '../widgets/poem_tile.dart';

/// Ana sayfa: Yeni / İlk 25 sekmesi, dil filtresi, konu çipleri.
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FeedCubit>()..load(),
      child: const _FeedView(),
    );
  }
}

class _FeedView extends StatefulWidget {
  const _FeedView();

  @override
  State<_FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<_FeedView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthCubit>().state.user?.uid;
    if (uid != null) sl<BlockedStore>().load(uid);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        context.read<FeedCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            children: [
              _Header(),
              const _Filters(),
              Expanded(
                child: ValueListenableBuilder<Set<String>>(
                  valueListenable: sl<BlockedStore>(),
                  builder: (context, blocked, _) =>
                      BlocBuilder<FeedCubit, FeedState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case FeedStatus.loading:
                        return const LoadingView();
                      case FeedStatus.failure:
                        return ErrorView(
                          message: failureText(context, state.failure!),
                          onRetry: () => context.read<FeedCubit>().load(),
                        );
                      case FeedStatus.ready:
                        final poems = state.poems
                            .where((e) => !blocked.contains(e.authorId))
                            .toList();
                        if (poems.isEmpty) {
                          // Sayfanın tamamı engellenen kişilerdense sonrakini getir.
                          if (state.hasMore) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (context.mounted) {
                                context.read<FeedCubit>().loadMore();
                              }
                            });
                            return const LoadingView();
                          }
                          return EmptyView(text: context.tr('no_poems'));
                        }
                        final top = state.filter.sort == PoemSort.top;
                        return RefreshIndicator(
                          color: p.accent,
                          onRefresh: () => context.read<FeedCubit>().load(),
                          child: ListView.builder(
                            controller: _scroll,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.only(
                              top: 8,
                              bottom: MediaQuery.paddingOf(context).bottom + 96,
                            ),
                            itemCount: poems.length + (state.loadingMore ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i >= poems.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: LoadingView(),
                                );
                              }
                              final poem = poems[i];
                              return PoemTile(
                                key: ValueKey(poem.id),
                                poem: poem,
                                rank: top ? i + 1 : null,
                                colorIndex: i,
                              );
                            },
                          ),
                        );
                    }
                  },
                ),
                ),
              ),
            ],
          ),
          Positioned(
            right: 20,
            // Alt menünün yüksekliği cihaza göre değişir; her zaman üstünde dur.
            bottom: MediaQuery.paddingOf(context).bottom + 16,
            child: _WriteButton(
              onPressed: () async {
                final created = await context.push<bool>('/write');
                if (created == true && context.mounted) {
                  context.read<FeedCubit>().load();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: ShaderMask(
              shaderCallback: (r) => p.gradient.createShader(r),
              child: const Text(
                AppConfig.appName,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_rounded),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<FeedCubit, FeedState>(
      buildWhen: (a, b) => a.filter != b.filter,
      builder: (context, state) {
        final cubit = context.read<FeedCubit>();
        final f = state.filter;
        final lang = f.language == null ? null : languageByCode(f.language!);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _SortChip(
                    label: context.tr('sort_new'),
                    icon: Icons.schedule_rounded,
                    selected: f.sort == PoemSort.newest,
                    onTap: () => cubit.setFilter(f.copyWith(sort: PoemSort.newest)),
                  ),
                  const SizedBox(width: 8),
                  _SortChip(
                    label: context.tr('top25'),
                    icon: Icons.emoji_events_rounded,
                    selected: f.sort == PoemSort.top,
                    onTap: () => cubit.setFilter(f.copyWith(sort: PoemSort.top)),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final pick = await showLanguagePicker(
                        context,
                        selected: f.language,
                        allowAll: true,
                      );
                      if (pick == null || !context.mounted) return;
                      cubit.setFilter(pick.code == null
                          ? f.copyWith(clearLanguage: true)
                          : f.copyWith(language: pick.code));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: lang == null ? p.card : p.accent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.border, width: 1.5),
                      ),
                      child: Text(
                        lang?.flag ?? '🌍',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _TopicChip(
                    label: context.tr('all_topics'),
                    selected: f.topic == null,
                    onTap: () => cubit.setFilter(f.copyWith(clearTopic: true)),
                  ),
                  for (final t in poemTopics)
                    _TopicChip(
                      label: context.tr('topic_$t'),
                      selected: f.topic == t,
                      onTap: () => cubit.setFilter(f.copyWith(topic: t)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? p.gradient : null,
          color: selected ? null : p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? p.onAccent : p.text),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? p.onAccent : p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.accent2 : p.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? p.onAccent : p.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _WriteButton extends StatelessWidget {
  const _WriteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: p.gradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border, width: 1.6),
            boxShadow: p.shadow(p.accent3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_rounded, color: p.onAccent),
              const SizedBox(width: 8),
              Text(
                context.tr('write_poem'),
                style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
