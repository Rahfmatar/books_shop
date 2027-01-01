import 'package:dio/dio.dart';

import '../models/book_model.dart';

class FavoritesRepository {
  final Dio dio;

  FavoritesRepository({required this.dio});

  // جلب الكتب المفضلة
  Future<List<BookModel>> getFavorites() async {
    final response = await dio.get('/favorites-list');

    final List<dynamic> data = response.data['favorites']['data'];

    return data
        .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  // إضافة كتاب للمفضلة
  Future<void> addFavorite(int bookId) async {
    await dio.post('/add-fav/$bookId');
  }

  // حذف كتاب من المفضلة
  Future<void> removeFavorite(int bookId) async {
    await dio.delete('/remove-fav/$bookId');
  }
}
