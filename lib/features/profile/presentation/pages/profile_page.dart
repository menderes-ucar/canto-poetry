import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../blocks/domain/repositories/block_repository.dart';
import '../../../blocks/domain/usecases/block_usecases.dart';
import '../../../blocks/presentation/user_actions_menu.dart';
import '../../../chat/domain/entities/chat_entities.dart';
import '../../../chat/domain/usecases/chat_usecases.dart';
import '../../../poems/domain/entities/poem.dart';
import '../../../poems/domain/usecases/poem_usecases.dart';
import '../../../poems/presentation/widgets/poem_tile.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile_usecases.dart';

/// Profil sekmesi (kendi profilim) — ana kabukta gösterilir.
class MyProfileTab extends StatelessWidget {
  const MyProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.select((AuthCubit c) => c.state.user?.uid);
    if (uid == null) return const LoadingView();
    return SafeArea(
      bottom: false,
      child: ProfileView(key: ValueKey(uid), uid: uid, isMe: true),
    );
  }
}

/// Başka bir kullanıcının profili (tam sayfa).
class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key, required this.uid});

  final String uid;

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  BlockStatus _block = const BlockStatus();

  @override
  void initState() {
    super.initState();
    _loadBlock();
  }

  Future<void> _loadBlock() async {
    final me = context.read<AuthCubit>().state.user?.uid;
    if (me == null || me == widget.uid) return;
    final r = await sl<GetBlockStatus>()(BlockPairParams(me, widget.uid));
    if (!mounted) return;
    r.fold((_) {}, (s) => setState(() => _block = s));
  }

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthCubit>().state.user?.uid;
    return AppScaffold(
      title: '',
      actions: [
        if (me != null && me != widget.uid)
          UserActionsMenu(
            myUid: me,
            otherUid: widget.uid,
            block: _block,
            onBlockChanged: (b) => setState(() => _block = b),
          ),
      ],
      body: ProfileView(uid: widget.uid, isMe: me == widget.uid),
    );
  }
}

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  UserProfile? _profile;
  Failure0? _error;
  final List<Poem> _poems = [];
  Object? _cursor;
  bool _hasMore = false;
  bool _loadingPoems = true;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadingProfile = true;
      _loadingPoems = true;
      _error = null;
      _poems.clear();
      _cursor = null;
    });
    final r = await sl<GetProfile>()(IdParams(widget.uid));
    if (!mounted) return;
    r.fold(
      (f) => setState(() {
        _error = Failure0(f.code.name);
        _loadingProfile = false;
        _loadingPoems = false;
      }),
      (p) {
        setState(() {
          _profile = p;
          _loadingProfile = false;
        });
        _loadPoems();
      },
    );
  }

  Future<void> _loadPoems() async {
    setState(() => _loadingPoems = true);
    final r = await sl<GetUserPoems>()(GetUserPoemsParams(widget.uid, cursor: _cursor));
    if (!mounted) return;
    r.fold(
      (_) => setState(() => _loadingPoems = false),
      (page) => setState(() {
        _poems.addAll(page.items);
        _cursor = page.cursor;
        _hasMore = page.hasMore;
        _loadingPoems = false;
      }),
    );
  }

  Future<void> _message() async {
    final me = context.read<AuthCubit>().state.user!;
    final other = _profile!;
    final r = await sl<EnsureConversation>()(EnsureConversationParams(
      myUid: me.uid,
      myNickname: me.nickname,
      otherUid: other.uid,
      otherNickname: other.nickname,
    ));
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (id) => context.push(
        '/chat/$id?uid=${other.uid}&nick=${Uri.encodeComponent(other.nickname)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (_loadingProfile) return const LoadingView();
    if (_error != null || _profile == null) {
      return ErrorView(message: context.tr('err_generic'), onRetry: _load);
    }
    final u = _profile!;

    return RefreshIndicator(
      color: p.accent,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Avatar(name: u.nickname, size: 92),
                const SizedBox(height: 14),
                Text(
                  u.nickname,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                ),
                if (widget.isMe && (u.firstName.isNotEmpty || u.lastName.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${u.firstName} ${u.lastName}'.trim(),
                      style: TextStyle(color: p.textMuted),
                    ),
                  ),
                if (u.bio.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    u.bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.4),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Stat(value: u.poemCount, label: context.tr('poems'), color: p.accent),
                    const SizedBox(width: 14),
                    _Stat(value: u.totalLikes, label: context.tr('likes_count'), color: p.accent2),
                  ],
                ),
                const SizedBox(height: 18),
                if (widget.isMe)
                  GradientButton(
                    label: context.tr('edit_profile'),
                    icon: Icons.edit_rounded,
                    outlined: true,
                    onPressed: () async {
                      final changed = await context.push<bool>('/edit-profile');
                      if (changed == true && mounted) _load();
                    },
                  )
                else
                  GradientButton(
                    label: context.tr('message'),
                    icon: Icons.chat_rounded,
                    onPressed: _message,
                  ),
              ],
            ),
          ),
          if (_poems.isEmpty && !_loadingPoems)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(context.tr('no_poems'), style: TextStyle(color: p.textMuted)),
              ),
            ),
          for (var i = 0; i < _poems.length; i++)
            PoemTile(key: ValueKey(_poems[i].id), poem: _poems[i], colorIndex: i, maxLines: 4),
          if (_loadingPoems)
            const Padding(padding: EdgeInsets.all(16), child: LoadingView()),
          if (_hasMore && !_loadingPoems)
            Center(
              child: TextButton(
                onPressed: _loadPoems,
                child: Text(context.tr('view')),
              ),
            ),
        ],
      ),
    );
  }
}

/// Basit hata taşıyıcı (ekran içi durum için).
class Failure0 {
  const Failure0(this.code);
  final String code;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: 1.5),
        boxShadow: p.shadow(color),
      ),
      child: Column(
        children: [
          Text('$value', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
