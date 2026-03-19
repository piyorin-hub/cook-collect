import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/recipe.dart';
import '../../../../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

enum ExtractionStatus { idle, loading, success, error }

class ExtractionState {
  final ExtractionStatus status;
  final Recipe? recipe;
  final String? error;

  const ExtractionState({
    this.status = ExtractionStatus.idle,
    this.recipe,
    this.error,
  });

  ExtractionState copyWith({
    ExtractionStatus? status,
    Recipe? recipe,
    String? error,
  }) {
    return ExtractionState(
      status: status ?? this.status,
      recipe: recipe ?? this.recipe,
      error: error,
    );
  }
}

class ExtractionNotifier extends StateNotifier<ExtractionState> {
  final ApiService _api;

  ExtractionNotifier(this._api) : super(const ExtractionState());

  Future<void> extract(String url) async {
    state = const ExtractionState(status: ExtractionStatus.loading);
    try {
      final recipe = await _api.extractRecipe(url);
      state = ExtractionState(
        status: ExtractionStatus.success,
        recipe: recipe,
      );
    } on ApiException catch (e) {
      state = ExtractionState(
        status: ExtractionStatus.error,
        error: e.message,
      );
    } catch (e) {
      state = ExtractionState(
        status: ExtractionStatus.error,
        error: 'サーバーとの通信に失敗しました: $e',
      );
    }
  }

  void reset() {
    state = const ExtractionState();
  }
}

final extractionProvider =
    StateNotifierProvider<ExtractionNotifier, ExtractionState>((ref) {
  return ExtractionNotifier(ref.watch(apiServiceProvider));
});
