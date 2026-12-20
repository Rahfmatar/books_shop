import 'order_book_model.dart';
import 'order_model.dart';

final List<OrderModel> mockOrders = [
  OrderModel(
    id: 1042,
    status: 'preparing',
    paymentStatus: 'paid',
    deliveryLocation: 'المكتبة المركزية - الطابق الأول',
    paymentDetails: 'استعارة - اشتراك سنوي',
    createdAt: '2026-12-18',
    books: [
      OrderBookModel(
        id: 1,
        title: 'مقدمة في علم البيانات',
        author: 'د. خالد عبد الله',
        price: 0,
        coverUrl: 'https://via.placeholder.com/100x140',
      ),
      OrderBookModel(
        id: 2,
        title: 'تاريخ الأدب العربي',
        author: 'أحمد شوقي',
        price: 0,
        coverUrl: 'https://via.placeholder.com/100x140',
      ),
    ],
  ),
  OrderModel(
    id: 1041,
    status: 'shipped',
    paymentStatus: 'unpaid',
    deliveryLocation: 'فرع كلية الهندسة المعلوماتية',
    paymentDetails: 'الدفع عند الاستلام',
    createdAt: '2026-12-16',
    books: [
      OrderBookModel(
        id: 3,
        title: 'فن التصميم الرقمي',
        author: 'سارة محمد',
        price: 15.0,
        coverUrl: 'https://via.placeholder.com/100x140',
      ),
    ],
  ),
  OrderModel(
    id: 1039,
    status: 'received',
    paymentStatus: 'paid',
    deliveryLocation: 'المكتبة المركزية - الطابق الأول',
    paymentDetails: 'استعارة - اشتراك سنوي',
    createdAt: '2026-12-10',
    books: [
      OrderBookModel(
        id: 4,
        title: 'أساسيات Flutter و Dart',
        author: 'م. طارق الحسن',
        price: 0,
        coverUrl: 'https://via.placeholder.com/100x140',
      ),
    ],
  ),
];
