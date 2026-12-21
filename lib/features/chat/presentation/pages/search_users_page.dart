import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../blocks/domain/usecases/block_usecases.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/usecases/profile_usecases.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

/// Kullanıcı adıyla kişi bulup sohbet başlatma.
class SearchUsersPage extends StatefulWidget {
  const SearchUsersPage({super.key});

  @override
  State<SearchUsersPage> createState() => _SearchUsersPageState();
}

class _SearchUsersPageState extends State<SearchUsersPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<UserProfile> _results = const [];
  bool _loading = false;
  bool _searched = false;
  int _token = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(q));
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      setState(() {
        _results = const [];
        _searched = false;
        _loading = false;
      });
      return;
    }
    final token = ++_token;
    setState(() => _loading = true);
    final r = await sl<SearchUsers>()(q);
    if (!mounted || token != _token) return;
    final myUid = context.read<AuthCubit>().state.user?.uid;
    final blocked = myUid == null
        ? <String>{}
        : (await sl<GetMyBlockedIds>()(myUid)).getOrElse(() => <String>{});
    if (!mounted || token != _token) return;
    r.fold(
      (f) {
        setState(() => _loading = false);
        showSnack(context, failureText(context, f));
      },
      (list) => setState(() {
        _results = list
            .where((u) => u.uid != myUid && !u.isBanned && !blocked.contains(u.uid))
            .toList();
        _loading = false;
        _searched = true;
      }),
    );
  }

  Future<void> _startChat(UserProfile other) async {
    final me = context.read<AuthCubit>().state.user!;
    final r = await sl<EnsureConversation>()(EnsureConversationParams(
      myUid: me.uid,
      myNickname: me.nickname,
      otherUid: other.uid,
      otherNickname: other.nickname,
    ));
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (id) => context.pushReplacement(
        '/chat/$id?uid=${other.uid}&nick=${Uri.encodeComponent(other.nickname)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppScaffold(
      title: context.tr('search_user'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: context.tr('search_user'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : (_searched && _results.isEmpty)
                    ? EmptyView(text: context.tr('no_items'), icon: Icons.search_off_rounded)
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, i) {
                          final u = _results[i];
                          return FlatCard(
                            accent: p.topicColor(i),
                            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            padding: const EdgeInsets.all(12),
                            onTap: () => context.push('/user/${u.uid}'),
                            child: Row(
                              children: [
                                Avatar(name: u.nickname, size: 42),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    u.nickname,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                  ),
                                ),
                                IconButton(
                                  tooltip: context.tr('message'),
                                  onPressed: () => _startChat(u),
                                  icon: Icon(Icons.chat_rounded, color: p.accent),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
