import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/history_item.dart';
import '../../data/history_repository.dart';

class HistoryState {
  const HistoryState({this.items = const [], this.loading = true});

  final List<HistoryItem> items;
  final bool loading;
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  final HistoryRepository _repository;

  Future<void> load() async {
    final items = await _repository.getAll();
    if (!isClosed) emit(HistoryState(items: items, loading: false));
  }

  Future<void> clear() async {
    await _repository.clear();
    if (!isClosed) emit(const HistoryState(loading: false));
  }
}