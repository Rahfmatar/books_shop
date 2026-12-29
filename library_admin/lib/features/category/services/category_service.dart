import 'package:library_admin/features/auth/services/auth_service.dart';

class CategoryService {
  final AuthService api;
  CategoryService(this.api);

  Future<Map<int, String>> categories() async {
    final data = await api.request<List>('/categories', method: 'GET');
    return {for (final item in data) item['id'] as int: item['name'] as String};
  }

  Future<void> addCategory(String name) async {
    await api.request<Map>('/admin/add-category', data: {'name': name});
  }
}
