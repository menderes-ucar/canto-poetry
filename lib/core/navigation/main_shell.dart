
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/chat/domain/usecases/chat_usecases.dart';
import '../../features/chat/presentation/cubit/conversations_cubit.dart';
import '../../injection_container.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../utils/color_x.dart';
import '../widgets/app_background.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final uid = context.select((AuthCubit c) => c.state.user?.uid);
    if (uid == null) return const SizedBox.shrink();

    return BlocProvider(
      key: ValueKey(uid),
      create: (_) => ConversationsCubit(sl<WatchConversations>(), uid),
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: shell,
          bottomNavigationBar: _NavBar(
            index: shell.currentIndex,
            onSelect: (i) => shell.goBranch(
              i,
              initialLocation: i == shell.currentIndex,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home_rounded, 'nav_home'),
      (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'nav_messages'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'nav_profile'),
      (Icons.settings_outlined, Icons.settings_rounded, 'nav_settings'),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            color: p.navBg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.border, width: 1.8),
            boxShadow: p.shadow(p.accent2),
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavItem(
                    selected: index == i,
                    icon: items[i].$1,
                    activeIcon: items[i].$2,
                    label: context.tr(items[i].$3),
                    color: p.topicColor(i),
                    showBadge: i == 1,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.selected,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
    required this.showBadge,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;
  final bool showBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          decoration: BoxDecoration(
            color: selected
                ? color.o(p.isDark ? 0.9 : 1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: selected
                ? Border.all(color: p.border, width: 1.4)
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? activeIcon : icon,
                    size: 22,
                    color: selected ? p.onAccent : p.textMuted,
                  ),
                  const SizedBox(height: 3),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? p.onAccent : p.textMuted,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              if (showBadge)
                Positioned(
                  top: -5,
                  right: 1,
                  child: BlocBuilder<ConversationsCubit, ConversationsState>(
                    builder: (context, s) {
                      if (s.totalUnread == 0) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4D6D),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.totalUnread > 99 ? '99+' : '${s.totalUnread}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
