import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/color_x.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/avatar.dart';
import '../../../../core/widgets/flat_card.dart';
import '../../domain/entities/poem.dart';
import '../cubit/reaction_cubit.dart';
import 'poem_images.dart';

class PoemCard extends StatelessWidget {
  const PoemCard({
    super.key,
    required this.poem,
    required this.onOpen,
    this.onAuthorTap,
    this.rank,
    this.maxLines = 6,
    this.colorIndex = 0,
    this.showAllImages = false,
  });

  final Poem poem;
  final VoidCallback onOpen;
  final VoidCallback? onAuthorTap;
  final int? rank;
  final int maxLines;
  final int colorIndex;
  final bool showAllImages;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = p.topicColor(colorIndex);
    final lang = languageByCode(poem.language);

    return FlatCard(
      accent: accent,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (rank != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border, width: 1.4),
                  ),
                  child: Text(
                    '$rank',
                    style: TextStyle(color: p.onAccent, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              GestureDetector(
                onTap: onAuthorTap,
                child: Row(
                  children: [
                    Avatar(name: poem.authorNickname, size: 30),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Text(
                        poem.authorNickname,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(lang.flag, style: const TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            poem.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          if (poem.content.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              poem.content,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, height: 1.5, color: p.text.o(0.85)),
            ),
          ],
          if (poem.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            showAllImages
                ? PoemImageList(images: poem.images)
                : PoemImagePreview(images: poem.images),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              _Tag(text: context.tr('topic_${poem.topic}'), color: accent),
              const Spacer(),
              _ReactionBar(poem: poem),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.o(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1.2),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: p.isDark ? color : p.text,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Üstte bir ReactionCubit sağlayıcısı gerekir (bkz. PoemTile).
class _ReactionBar extends StatelessWidget {
  const _ReactionBar({required this.poem});

  final Poem poem;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReactionCubit, ReactionState>(
      builder: (context, s) {
        final cubit = context.read<ReactionCubit>();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Pill(
              icon: s.mine == 1 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              count: s.likes,
              active: s.mine == 1,
              activeColor: const Color(0xFFFF4D8D),
              onTap: () => cubit.toggle(1),
            ),
            const SizedBox(width: 8),
            _Pill(
              icon: s.mine == -1 ? Icons.thumb_down_rounded : Icons.thumb_down_outlined,
              count: s.dislikes,
              active: s.mine == -1,
              activeColor: const Color(0xFF8F7CFF),
              onTap: () => cubit.toggle(-1),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 18, color: context.palette.textMuted),
                const SizedBox(width: 4),
                Text('${poem.commentsCount}',
                    style: TextStyle(color: context.palette.textMuted, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.count,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? activeColor : p.textMuted;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// Tarih satırı gerektiren yerler için (detay sayfası).
String poemDate(BuildContext context, Poem poem) => formatDate(context, poem.createdAt);
