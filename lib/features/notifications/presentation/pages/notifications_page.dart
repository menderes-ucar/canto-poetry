import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/notification_usecases.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final String _uid = context.read<AuthCubit>().state.user!.uid;

  @override
  void dispose() {
    // Sayfadan çıkarken hepsini okundu işaretle.
    sl<MarkAllNotificationsRead>()(_uid);
    super.dispose();
  }

  IconData _icon(String type) => switch (type) {
        'like' => Icons.favorite_rounded,
        'comment' => Icons.chat_bubble_rounded,
        'message' => Icons.mail_rounded,
        'daily' => Icons.auto_stories_rounded,
        _ => Icons.celebration_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppScaffold(
      title: context.tr('notifications'),
      body: StreamBuilder<List<AppNotification>>(
        stream: sl<WatchNotifications>()(_uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
            return const LoadingView();
          }
          final items = snap.data ?? const <AppNotification>[];
          if (items.isEmpty) {
            return EmptyView(
              text: context.tr('no_notifications'),
              icon: Icons.notifications_none_rounded,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final n = items[i];
              final accent = p.topicColor(i);
              return FlatCard(
                accent: accent,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                padding: const EdgeInsets.all(14),
                onTap: () {
                  if (n.poemId != null) {
                    context.push('/poem/${n.poemId}');
                  } else if (n.conversationId != null) {
                    context.go('/messages');
                  }
                },
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.border, width: 1.4),
                      ),
                      child: Icon(_icon(n.type), color: p.onAccent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: TextStyle(
                              fontWeight: n.read ? FontWeight.w700 : FontWeight.w900,
                            ),
                          ),
                          if (n.body.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                n.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textMuted, fontSize: 13),
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            formatDate(context, n.createdAt),
                            style: TextStyle(color: p.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (!n.read)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: p.accent2, shape: BoxShape.circle),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
