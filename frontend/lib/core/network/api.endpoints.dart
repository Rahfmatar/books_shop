class ApiEndpoints {
  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String logout = '/logout';
  static const String user = '/user';

  // Books
  static const String books = '/books';
  static const String searchBooks = '/books/search';

  static String bookDetails(int id) => '/details/$id';

  // Admin
  static const String adminBooks = '/admin/books';
  static const String adminSearchBooks = '/admin/books/search';

  static String updateBook(int id) => '/admin/books/$id';

  static String deleteBook(int id) => '/admin/books/$id';

  // Profile
  static const String profileInfo = '/profileInfo';
  static const String updateProfile = '/profile';
}
