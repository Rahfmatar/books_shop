import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:frontend/core/widgets/language_toggle_button.dart';
import 'package:frontend/features/my_orders/models/mock_order.dart';
import 'package:frontend/features/my_orders/models/order_model.dart';

class MyOrderPage extends StatefulWidget {
  const MyOrderPage({super.key});

  @override
  State<MyOrderPage> createState() => _MyOrderPageState();
}

class _MyOrderPageState extends State<MyOrderPage> {
  // 0 = الكل، 1 = الحالية، 2 = السابقة
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // تصفية الطلبات حسب الفلتر المختار
    final filteredOrders = mockOrders.where((order) {
      if (_selectedFilter == 1) {
        return order.status == 'preparing' || order.status == 'shipped';
      } else if (_selectedFilter == 2) {
        return order.status == 'received';
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('orders.title')),
        // actions: const [LanguageToggleButton()],
      ),
      body: Column(
        children: [
          // 1. شريط الفلاتر
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildFilterButton(
                  context: context,
                  index: 0,
                  label: context.tr('orders.filter_all'),
                  primaryColor: primaryColor,
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  context: context,
                  index: 1,
                  label: context.tr('orders.filter_present'),
                  primaryColor: primaryColor,
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  context: context,
                  index: 2,
                  label: context.tr('orders.filter_previous'),
                  primaryColor: primaryColor,
                ),
              ],
            ),
          ),

          // 2. قائمة الطلبات (أو رسالة الفراغ)
          Expanded(
            child: filteredOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('orders.status_preparing'),
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return _buildOrderCard(context, order, primaryColor);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // زر الفلتر الواحد
  Widget _buildFilterButton({
    required BuildContext context,
    required int index,
    required String label,
    required Color primaryColor,
  }) {
    final isSelected = _selectedFilter == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: TextButton(
        onPressed: () {
          setState(() {
            _selectedFilter = index;
          });
        },
        style: TextButton.styleFrom(
          backgroundColor: isSelected
              ? primaryColor
              : Theme.of(context).cardColor,
          foregroundColor: isSelected
              ? Colors.white
              : (isDark ? Colors.white70 : Colors.grey[700]),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  // بطاقة الطلب الواحد
  Widget _buildOrderCard(
    BuildContext context,
    OrderModel order,
    Color primaryColor,
  ) {
    final statusColor = _getStatusColor(order.status);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark ? Colors.grey[300] : Colors.grey[700];
    final iconColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصف الأول: رقم الطلب + شارة الحالة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${context.tr('orders.order_number')} #${order.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(context, order.status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // التاريخ
            Row(
              children: [
                Icon(Icons.calendar_today, size: 15, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  order.createdAt,
                  style: TextStyle(color: secondaryTextColor, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // عدد الكتب
            Row(
              children: [
                Icon(Icons.menu_book, size: 15, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  '${context.tr('orders.books_count')}: ${order.books.length}',
                  style: TextStyle(color: secondaryTextColor, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // مكان الاستلام
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: iconColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.deliveryLocation,
                    style: TextStyle(color: secondaryTextColor, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const Divider(height: 22),

            // زر عرض التفاصيل بالأسفل فقط
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () =>
                    _showOrderDetails(context, order, primaryColor),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(
                  context.tr('orders.view_details'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(foregroundColor: primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // نافذة تفاصيل الطلب (BottomSheet)
  void _showOrderDetails(
    BuildContext context,
    OrderModel order,
    Color primaryColor,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العنوان وزر الإغلاق
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${context.tr('orders.order_details')} #${order.id}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // مكان الاستلام وطريقة الدفع
              Text(
                '${context.tr('orders.delivery_location')}: ${order.deliveryLocation}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                '${context.tr('orders.payment_method')}: ${order.paymentDetails}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),

              // قائمة الكتب داخل الطلب
              Text(
                '${context.tr('orders.borrowed_books')} (${order.books.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...order.books.map(
                (book) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 55,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.book, color: primaryColor),
                  ),
                  title: Text(
                    book.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(book.author),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // لون الشارة حسب حالة الطلب
  Color _getStatusColor(String status) {
    switch (status) {
      case 'preparing':
        return Colors.orange;
      case 'shipped':
        return Colors.blue;
      case 'received':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // نص الحالة المترجم
  String _getStatusText(BuildContext context, String status) {
    switch (status) {
      case 'preparing':
        return context.tr('orders.status_preparing');
      case 'shipped':
        return context.tr('orders.status_shipped');
      case 'received':
        return context.tr('orders.status_received');
      default:
        return status;
    }
  }
}
