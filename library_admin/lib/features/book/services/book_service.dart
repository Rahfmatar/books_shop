import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';

class BookService {
  final AuthService api;
  BookService(this.api);

  Future<List<Book>> books({String title = '', String category = ''}) async {
    final filters = {
      if (title.isNotEmpty) 'title': title,
      if (category.isNotEmpty) 'category_name': category,
    };
    final data = await api.request<List>(
      filters.isEmpty ? '/admin/books' : '/admin/books/search',
      method: 'GET',
      query: filters,
    );
    return data.map((item) => Book.fromJson(item)).toList();
  }

  Future<Map> details(int id) async {
    final result = await api.request<Map>('/details/$id', method: 'GET');
    return result['data'];
  }

  Future<void> saveBook(int? id, Map<String, dynamic> fields) async {
    await api.request<Map>(
      id == null ? '/admin/books' : '/admin/books/$id',
      method: id == null ? 'POST' : 'PUT',
      data: fields,
    );
  }

  Future<void> deleteBook(int id) async {
    await api.request<Map>('/admin/books/$id', method: 'DELETE');
  }
}
