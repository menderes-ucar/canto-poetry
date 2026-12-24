import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/content_filter.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../comments/domain/usecases/comment_usecases.dart';
import '../../../blocks/presentation/blocked_store.dart';
import '../../../comments/presentation/cubit/comments_cubit.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/presentation/report_sheet.dart';
import '../../domain/entities/poem.dart';
import '../../domain/usecases/poem_usecases.dart';
import '../widgets/poem_tile.dart';
import '../widgets/share_poem_sheet.dart';

class PoemDetailPage extends StatefulWidget {
  const PoemDetailPage({super.key, required this.poemId});

  final String poemId;

  @override
  State<PoemDetailPage> createState() => _PoemDetailPageState();
}

class _PoemDetailPageState extends State<PoemDetailPage> {
  late Future<Result<Poem>> _future = sl<GetPoem>()(IdParams(widget.poemId));

  void _reload() => setState(() => _future = sl<GetPoem>()(IdParams(widget.poemId)));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Result<Poem>>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) {
          return AppScaffold(title: '', body: const LoadingView());
        }
        return snap.data!.fold(
          (f) => AppScaffold(
            title: '',
            body: ErrorView(message: failureText(context, f), onRetry: _reload),
          ),
          (poem) => _Detail(poem: poem),
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.poem});

  final Poem poem;

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      message: context.tr('delete_confirm'),
      confirmLabel: context.tr('delete'),
    );
    if (!ok || !context.mounted) return;
    final r = await sl<DeletePoem>()(IdParams(poem.id));
    if (!context.mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        showSnack(context, context.tr('deleted'));
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthCubit>().state;
    final me = auth.user;
    final mine = me?.uid == poem.authorId;
    final canDelete = mine || auth.isAdmin;

    return BlocProvider(
      create: (_) => CommentsCubit(
        poem.id,
        sl<WatchComments>(),
        sl<AddComment>(),
        sl<DeleteComment>(),
      ),
      child: AppScaffold(
        title: '',
        actions: [
          IconButton(
            tooltip: context.tr('share'),
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () => showSharePoemSheet(context, poem),
          ),
          if (!mine && me != null)
            IconButton(
              tooltip: context.tr('report'),
              icon: const Icon(Icons.flag_rounded),
              onPressed: () => showReportSheet(
                context,
                target: ReportTarget.poem,
                poemId: poem.id,
                reportedUserId: poem.authorId,
                reporterId: me.uid,
                snippet: '${poem.title}\n${poem.content}',
              ),
            ),
          if (canDelete)
            IconButton(
              tooltip: context.tr('delete'),
              icon: const Icon(Icons.delete_rounded),
              onPressed: () => _delete(context),
            ),
        ],
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                children: [
                  PoemTile(poem: poem, maxLines: 1000, openDetail: false),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      poemDate(context, poem),
                      style: TextStyle(color: context.palette.textMuted, fontSize: 12),
                    ),
                  ),
                  const _CommentList(),
                ],
              ),
            ),
            _CommentInput(poem: poem),
          ],
        ),
      ),
    );
  }
}

String poemDate(BuildContext context, Poem p) => formatDate(context, p.createdAt);

class _CommentList extends StatelessWidget {
  const _CommentList();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final auth = context.read<AuthCubit>().state;
    return BlocBuilder<CommentsCubit, CommentsState>(
      builder: (context, state) {
        final blocked = sl<BlockedStore>().value;
        final comments = state.comments
            .where((c) => !blocked.contains(c.authorId))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Text(
                '${context.tr('comments')} (${comments.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            if (state.loading)
              const Padding(padding: EdgeInsets.all(24), child: LoadingView())
            else if (comments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(context.tr('no_comments'), style: TextStyle(color: p.textMuted)),
                ),
              )
            else
              for (final c in comments)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Avatar(name: c.authorNickname, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: p.border, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.authorNickname,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  if (auth.user != null &&
                                      (auth.user!.uid == c.authorId || auth.isAdmin))
                                    _SmallIcon(
                                      icon: Icons.delete_outline_rounded,
                                      onTap: () async {
                                        final ok = await confirmDialog(
                                          context,
                                          message: context.tr('delete_confirm'),
                                          confirmLabel: context.tr('delete'),
                                        );
                                        if (ok && context.mounted) {
                                          context.read<CommentsCubit>().delete(c.id);
                                        }
                                      },
                                    )
                                  else if (auth.user != null)
                                    _SmallIcon(
                                      icon: Icons.flag_outlined,
                                      onTap: () => showReportSheet(
                                        context,
                                        target: ReportTarget.comment,
                                        poemId: c.poemId,
                                        commentId: c.id,
                                        reportedUserId: c.authorId,
                                        reporterId: auth.user!.uid,
                                        snippet: c.text,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(c.text, style: const TextStyle(height: 1.4)),
                            ],
                          ),
                        ),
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

class _SmallIcon extends StatelessWidget {
  const _SmallIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 18, color: context.palette.textMuted),
        ),
      );
}

class _CommentInput extends StatefulWidget {
  const _CommentInput({required this.poem});

  final Poem poem;

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final me = context.read<AuthCubit>().state.user;
    if (text.isEmpty || me == null) return;
    if (ContentFilter.isInappropriate(text)) {
      showSnack(context, context.tr('err_inappropriate'));
      return;
    }
    final ok = await context.read<CommentsCubit>().send(
          authorId: me.uid,
          authorNickname: me.nickname,
          text: text,
        );
    if (!mounted) return;
    if (ok) {
      _controller.clear();
    } else {
      showSnack(context, context.tr('err_generic'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        8,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: p.navBg,
        border: Border(top: BorderSide(color: p.border, width: 1.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              maxLength: AppConfig.commentMax,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: context.tr('write_comment'),
                counterText: '',
                isDense: true,
              ),
            ),
          ),
          BlocBuilder<CommentsCubit, CommentsState>(
            buildWhen: (a, b) => a.sending != b.sending,
            builder: (context, state) => IconButton(
              onPressed: state.sending ? null : _send,
              icon: Icon(Icons.send_rounded, color: p.accent),
            ),
          ),
        ],
      ),
    );
  }
}
