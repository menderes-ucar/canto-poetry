import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../injection_container.dart';
import '../../domain/entities/poem.dart';
import '../../domain/usecases/poem_usecases.dart';
import '../cubit/reaction_cubit.dart';
import 'poem_card.dart';

/// Kart + kendi ReactionCubit'i. Listelerde ve detayda aynı şekilde kullanılır.
class PoemTile extends StatelessWidget {
  const PoemTile({
    super.key,
    required this.poem,
    this.rank,
    this.colorIndex = 0,
    this.maxLines = 6,
    this.openDetail = true,
  });

  final Poem poem;
  final int? rank;
  final int colorIndex;
  final int maxLines;
  final bool openDetail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReactionCubit(poem, sl<GetMyReaction>(), sl<SetReaction>()),
      child: PoemCard(
        poem: poem,
        rank: rank,
        colorIndex: colorIndex,
        maxLines: maxLines,
        showAllImages: !openDetail,
        onOpen: () {
          if (openDetail) context.push('/poem/${poem.id}');
        },
        onAuthorTap: () => context.push('/user/${poem.authorId}'),
      ),
    );
  }
}
