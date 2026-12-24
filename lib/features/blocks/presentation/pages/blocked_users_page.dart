import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/ui_helpers.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../profile/domain/usecases/profile_usecases.dart';
import '../../domain/usecases/block_usecases.dart';
import '../blocked_store.dart';

/// Engellediğim kullanıcılar; buradan engel kaldırılabilir.
class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  final _names = <String, String>{};
  bool _loading = true;

  String get _myUid => context.read<AuthCubit>().state.user!.uid;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = sl<BlockedStore>();
    await store.load(_myUid);
    for (final id in store.value) {
      final r = await sl<GetProfile>()(IdParams(id));
      r.fold((_) => _names[id] = '?', (p) => _names[id] = p.nickname);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _unblock(String uid) async {
    final r = await sl<UnblockUser>()(BlockPairParams(_myUid, uid));
    if (!mounted) return;
    r.fold(
      (f) => showSnack(context, failureText(context, f)),
      (_) {
        sl<BlockedStore>().remove(uid);
        setState(() => _names.remove(uid));
        showSnack(context, context.tr('user_unblocked'));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.tr('blocked_users'),
      body: _loading
          ? const LoadingView()
          : _names.isEmpty
              ? EmptyView(
                  text: context.tr('no_items'), icon: Icons.block_rounded)
              : ListView(
                  children: [
                    for (final e in _names.entries)
                      ListTile(
                        leading: Avatar(name: e.value, size: 40),
                        title: Text(e.value,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        trailing: TextButton(
                          onPressed: () => _unblock(e.key),
                          child: Text(context.tr('unblock_user')),
                        ),
                      ),
                  ],
                ),
    );
  }
}
