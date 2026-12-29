import 'package:dio/dio.dart';
import 'package:frontend/features/books/models/book_details_model.dart';

import '../models/book_model.dart';
import '../models/category_model.dart';

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class BooksRepository {
  final Dio dio;

  BooksRepository({required this.dio});

  // جلب جميع الكتب أو الكتب حسب التصنيف
  Future<List<BookModel>> getBooks({int? categoryId}) async {
    try {
      final response = await dio.get(
        '/books',
        queryParameters: {'category_id': categoryId},
      );

      final List<dynamic> data = response.data;

      final books = data
          .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      if (categoryId == null) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          'cached_books',
          jsonEncode(books.map((book) => book.toJson()).toList()),
        );
      }

      return books;
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();

      final cachedData = prefs.getString('cached_books');

      if (cachedData != null) {
        final List<dynamic> data = jsonDecode(cachedData);

        final cachedBooks = data
            .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();

        if (categoryId == null) {
          return cachedBooks;
        }

        return cachedBooks
            .where((book) => book.categoryId == categoryId)
            .toList();
      }

      rethrow;
    }
  }

  // جلب جميع التصنيفات
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await dio.get('/categories');

      final List<dynamic> data = response.data;

      final categories = data
          .map(
            (json) => CategoryModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'cached_categories',
        jsonEncode(categories.map((category) => category.toJson()).toList()),
      );

      return categories;
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();

      final cachedData = prefs.getString('cached_categories');

      if (cachedData != null) {
        final List<dynamic> data = jsonDecode(cachedData);

        return data
            .map(
              (json) => CategoryModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();
      }

      rethrow;
    }
  }

  // البحث عن الكتب حسب الاسم أو التصنيف
  Future<List<BookModel>> searchBooks({
    String? title,
    String? categoryName,
  }) async {
    try {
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
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();

      final cachedData = prefs.getString('cached_books');

      if (cachedData != null) {
        final List<dynamic> data = jsonDecode(cachedData);

        final cachedBooks = data
            .map((json) => BookModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();

        if (title == null || title.isEmpty) {
          return cachedBooks;
        }

        return cachedBooks
            .where(
              (book) => book.title.toLowerCase().startsWith(
                title.trim().toLowerCase(),
              ),
            )
            .toList();
      }

      rethrow;
    }
  }

  // جلب تفاصيل الكتاب
  Future<BookDetailsModel> getBookDetails(int id) async {
    try {
      final response = await dio.get('/details/$id');

      final book = BookDetailsModel.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'cached_book_details_$id',
        jsonEncode(book.toJson()),
      );

      return book;
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();

      final cachedData = prefs.getString('cached_book_details_$id');

      if (cachedData != null) {
        return BookDetailsModel.fromJson(
          Map<String, dynamic>.from(jsonDecode(cachedData)),
        );
      }

      rethrow;
    }
  }
}
