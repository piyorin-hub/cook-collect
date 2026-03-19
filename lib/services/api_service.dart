import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/recipe.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.timeout,
      receiveTimeout: ApiConstants.timeout,
      headers: {'Content-Type': 'application/json'},
    ));
  }

  Future<Recipe> extractRecipe(String url) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/extract',
      data: {'url': url},
    );

    final data = response.data!;
    if (data.containsKey('error')) {
      throw ApiException(data['error'] as String);
    }

    return Recipe.fromJson(data);
  }
}

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}
