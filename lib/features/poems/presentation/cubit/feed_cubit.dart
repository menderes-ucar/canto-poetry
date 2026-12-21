import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/poem.dart';
import '../../domain/usecases/poem_usecases.dart';

enum FeedStatus { loading, ready, failure }

class FeedState extends Equatable {
  const FeedState({
    this.filter = const PoemFilter(),
    this.status = FeedStatus.loading,
    this.poems = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
  });

  final PoemFilter filter;
  final FeedStatus status;
  final List<Poem> poems;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  FeedState copyWith({
    PoemFilter? filter,
    FeedStatus? status,
    List<Poem>? poems,
    bool? hasMore,
    bool? loadingMore,
    Failure? failure,
  }) =>
      FeedState(
        filter: filter ?? this.filter,
        status: status ?? this.status,
        poems: poems ?? this.poems,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        failure: failure,
      );

  @override
  List<Object?> get props => [filter, status, poems, hasMore, loadingMore, failure];
}

class FeedCubit extends Cubit<FeedState> {
  FeedCubit(this._getPoems) : super(const FeedState());

  final GetPoems _getPoems;
  Object? _cursor;
  int _token = 0; // eski isteklerin yeni filtreyi ezmesini engeller

  Future<void> load([PoemFilter? filter]) async {
    final f = filter ?? state.filter;
    final token = ++_token;
    _cursor = null;
    emit(FeedState(filter: f, status: FeedStatus.loading));
    final r = await _getPoems(GetPoemsParams(f));
    if (token != _token || isClosed) return;
    r.fold(
      (fail) => emit(FeedState(filter: f, status: FeedStatus.failure, failure: fail)),
      (page) {
        _cursor = page.cursor;
        emit(FeedState(
          filter: f,
          status: FeedStatus.ready,
          poems: page.items,
          hasMore: page.hasMore,
        ));
      },
    );
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore || state.status != FeedStatus.ready) return;
    final token = _token;
    emit(state.copyWith(loadingMore: true));
    final r = await _getPoems(GetPoemsParams(state.filter, cursor: _cursor));
    if (token != _token || isClosed) return;
    r.fold(
      (_) => emit(state.copyWith(loadingMore: false)),
      (page) {
        _cursor = page.cursor;
        emit(state.copyWith(
          poems: [...state.poems, ...page.items],
          hasMore: page.hasMore,
          loadingMore: false,
        ));
      },
    );
  }

  Future<void> setFilter(PoemFilter f) => load(f);

  void removeLocal(String poemId) => emit(
        state.copyWith(poems: state.poems.where((p) => p.id != poemId).toList()),
      );
}
