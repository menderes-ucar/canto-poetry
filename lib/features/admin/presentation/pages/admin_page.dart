import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../reports/domain/entities/report.dart';
import '../../domain/usecases/admin_usecases.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        title: context.tr('admin_panel'),
        body: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: context.tr('reports')),
                Tab(text: context.tr('users')),
              ],
            ),
            Divider(height: 1, color: p.border),
            const Expanded(
              child: TabBarView(children: [_ReportsTab(), _UsersTab()]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsTab extends StatefulWidget {
  const _ReportsTab();

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab> {
  List<Report>? _reports;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _reports = null;
      _error = false;
    });
    final r = await sl<GetOpenReports>()(const NoParams());
    if (!mounted) return;
    r.fold(
      (_) => setState(() => _error = true),
      (list) => setState(() => _reports = list),
    );
  }

  Future<void> _resolve(Report report, {required bool deleteContent}) async {
    if (deleteContent) {
      final ok = await confirmDialog(
        context,
        message: context.tr('delete_confirm'),
        confirmLabel: context.tr('delete_content'),
      );
      if (!ok || !mounted) return;
    }
    final r = await sl<ResolveReport>()(ResolveReportParams(report, deleteContent: deleteContent));
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) => setState(() => _reports = _reports!.where((x) => x.id != report.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (_error) return ErrorView(message: context.tr('err_generic'), onRetry: _load);
    if (_reports == null) return const LoadingView();
    if (_reports!.isEmpty) {
      return EmptyView(text: context.tr('no_items'), icon: Icons.verified_rounded);
    }
    return RefreshIndicator(
      color: p.accent,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 12, bottom: 32),
        itemCount: _reports!.length,
        itemBuilder: (context, i) {
          final r = _reports![i];
          return FlatCard(
            accent: p.topicColor(i),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      switch (r.target) {
                        ReportTarget.comment => Icons.chat_bubble_rounded,
                        ReportTarget.poem => Icons.article_rounded,
                        ReportTarget.user => Icons.person_rounded,
                      },
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(r.reason.l10nKey),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (r.details.isNotEmpty) ...[
                  Text(r.details,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                ],
                Text(r.snippet, maxLines: 6, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    TextButton(
                      onPressed: () => context.push(
                        r.target == ReportTarget.user
                            ? '/user/${r.reportedUserId}'
                            : '/poem/${r.poemId}',
                      ),
                      child: Text(context.tr('view')),
                    ),
                    TextButton(
                      onPressed: () => _resolve(r, deleteContent: false),
                      child: Text(context.tr('dismiss')),
                    ),
                    if (r.target != ReportTarget.user)
                    TextButton(
                      onPressed: () => _resolve(r, deleteContent: true),
                      child: Text(
                        context.tr('delete_content'),
                        style: const TextStyle(color: Color(0xFFFF4D6D)),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final res = await sl<SetUserBanned>()(SetBannedParams(r.reportedUserId, true));
                        if (!context.mounted) return;
                        res.fold(
                          (f) => showSnack(context, failureText(context, f)),
                          (_) => showSnack(context, context.tr('banned')),
                        );
                      },
                      child: Text(
                        context.tr('ban'),
                        style: const TextStyle(color: Color(0xFFFF4D6D)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UsersTab extends StatefulWidget {
  const _UsersTab();

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  final _controller = TextEditingController();
  List<UserProfile> _users = const [];
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    final r = await sl<AdminSearchUsers>()(_controller.text);
    if (!mounted) return;
    r.fold(
      (f) {
        setState(() => _loading = false);
        showSnack(context, failureText(context, f));
      },
      (list) => setState(() {
        _users = list;
        _loading = false;
      }),
    );
  }

  Future<void> _toggleBan(UserProfile u) async {
    final r = await sl<SetUserBanned>()(SetBannedParams(u.uid, !u.isBanned));
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) => _search(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: context.tr('search_user'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const LoadingView()
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, i) {
                    final u = _users[i];
                    return FlatCard(
                      accent: p.topicColor(i),
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Avatar(name: u.nickname, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.nickname,
                                    style: const TextStyle(fontWeight: FontWeight.w900)),
                                if (u.isBanned)
                                  Text(
                                    context.tr('banned'),
                                    style: const TextStyle(
                                      color: Color(0xFFFF4D6D),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _toggleBan(u),
                            child: Text(
                              u.isBanned ? context.tr('unban') : context.tr('ban'),
                              style: TextStyle(
                                color: u.isBanned ? p.accent : const Color(0xFFFF4D6D),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
