import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/my_orders/cubit/orders_cubit.dart';
import 'package:frontend/features/my_orders/cubit/orders_state.dart';
import 'package:frontend/features/my_orders/models/order_model.dart';
import 'package:frontend/features/my_orders/services/order_service.dart';

class MyOrderPage extends StatelessWidget {
  const MyOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(
        ordersService: OrdersService(),
        authStorage: AuthStorage(),
      )..getMyOrders(),
      child: const _MyOrderView(),
    );
  }
}

class _MyOrderView extends StatefulWidget {
  const _MyOrderView();

  @override
  State<_MyOrderView> createState() => _MyOrderViewState();
}

class _MyOrderViewState extends State<_MyOrderView> {
  // 0 = الكل، 1 = الحالية، 2 = السابقة
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('orders.title'))),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoading || state is OrdersInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is OrdersError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 56,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr(state.message),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<OrdersCubit>().getMyOrders();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(context.tr('orders.retry')),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is OrdersSuccess) {
            final filteredOrders = state.orders.where((order) {
              if (_selectedFilter == 1) {
                return order.status == 'pending' ||
                    order.status == 'preparing' ||
                    order.status == 'shipped';
              } else if (_selectedFilter == 2) {
                return order.status == 'received' ||
                    order.status == 'cancelled';
              }
              return true;
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => context.read<OrdersCubit>().getMyOrders(),
                    child: filteredOrders.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.55,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.receipt_long_outlined,
                                        size: 64,
                                        color: isDark
                                            ? Colors.grey[500]
                                            : Colors.grey[400],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        context.tr('orders.empty'),
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredOrders.length,
                            itemBuilder: (context, index) {
                              final order = filteredOrders[index];
                              return _buildOrderCard(
                                context,
                                order,
                                primaryColor,
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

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

  Widget _buildOrderCard(
    BuildContext context,
    OrderModel order,
    Color primaryColor,
  ) {
    final statusColor = _getStatusColor(order.status);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark ? Colors.grey[300] : Colors.grey[700];
    final iconColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final dateText = order.formattedDate;
    final hasLocation =
        order.deliveryLocation != null &&
        order.deliveryLocation!.trim().isNotEmpty;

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
            if (dateText.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 15, color: iconColor),
                  const SizedBox(width: 6),
                  Text(
                    dateText,
                    style: TextStyle(color: secondaryTextColor, fontSize: 13),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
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
            if (hasLocation) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: iconColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.deliveryLocation!,
                      style: TextStyle(color: secondaryTextColor, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 22),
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

  void _showOrderDetails(
    BuildContext context,
    OrderModel order,
    Color primaryColor,
  ) {
    final locationText =
        (order.deliveryLocation != null &&
            order.deliveryLocation!.trim().isNotEmpty)
        ? order.deliveryLocation!
        : context.tr('orders.not_specified');
    final paymentText =
        (order.paymentDetails != null &&
            order.paymentDetails!.trim().isNotEmpty)
        ? order.paymentDetails!
        : context.tr('orders.not_specified');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                Text(
                  '${context.tr('orders.delivery_location')}: $locationText',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  '${context.tr('orders.payment_method')}: $paymentText',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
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
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'x${book.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (book.returnDate != null)
                          Text(
                            '${book.returnDate} ${context.tr('orders.days')}',
                            style: TextStyle(fontSize: 12, color: primaryColor),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.amber.shade700;
      case 'preparing':
        return Colors.orange;
      case 'shipped':
        return Colors.blue;
      case 'received':
        return Colors.green;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(BuildContext context, String status) {
    switch (status) {
      case 'pending':
        return context.tr('orders.status_pending');
      case 'preparing':
        return context.tr('orders.status_preparing');
      case 'shipped':
        return context.tr('orders.status_shipped');
      case 'received':
        return context.tr('orders.status_received');
      case 'cancelled':
        return context.tr('orders.status_cancelled');
      default:
        return status;
    }
  }
}
