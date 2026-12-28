import 'package:dio/dio.dart';
import 'package:frontend/features/books/models/book_details_model.dart';

import '../models/book_model.dart';
import '../models/category_model.dart';

class BooksRepository {
  final Dio dio;

  BooksRepository({required this.dio});

  // جلب جميع الكتب أو الكتب حسب التصنيف
  Future<List<BookModel>> getBooks({int? categoryId}) async {
    final response = await dio.get(
      '/books',
      queryParameters: {'category_id': ?categoryId},
    );

    final List<dynamic> data = response.data;

    return data
        .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  // جلب جميع التصنيفات
  Future<List<CategoryModel>> getCategories() async {
    final response = await dio.get('/categories');

    final List<dynamic> data = response.data;

    return data
        .map((json) => CategoryModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  // البحث عن الكتب حسب الاسم أو التصنيف
  Future<List<BookModel>> searchBooks({
    String? title,
    String? categoryName,
  }) async {
    final response = await dio.get(
      '/books/search',
      queryParameters: {
        if (title != null && title.isNotEmpty) 'title': title,
        if (categoryName != null && categoryName.isNotEmpty)
          'category_name': categoryName,
      },
    );

    final List<dynamic> data = response.data;

    return data
        .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  // جلب تفاصيل الكتاب
  Future<BookDetailsModel> getBookDetails(int id) async {
    final response = await dio.get('/details/$id');

    return BookDetailsModel.fromJson(
      Map<String, dynamic>.from(response.data['data']),
    );
  }
}
