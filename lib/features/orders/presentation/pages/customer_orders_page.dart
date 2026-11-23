import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/models/order.dart';
import '../providers/orders_provider.dart';

class CustomerOrdersPage extends ConsumerWidget {
  const CustomerOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(customerOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Oda Zangu'),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  const Text('Hujafanya oda yoyote bado'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _CustomerOrderListItem(order: order);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Hitilafu: $e')),
      ),
    );
  }
}

class _CustomerOrderListItem extends StatelessWidget {
  final Order order;
  const _CustomerOrderListItem({required this.order});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Muhtasari wa Oda',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              _buildStatusChip(order.status),
            ],
          ),
          const SizedBox(height: 12),
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('${item.productName} x${item.quantity}', style: AppTextStyles.bodyMedium),
          )),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jumla:',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
              ),
              Text(
                CurrencyFormatter.format(order.totalAmount, currency: 'TZS'),
                style: AppTextStyles.titleSmall.copyWith(color: AppColors.navy),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return const StatusChip(label: 'Inasubiri', variant: StatusVariant.warning);
      case OrderStatus.accepted:
        return const StatusChip(label: 'Imekubaliwa', variant: StatusVariant.success);
      case OrderStatus.completed:
        return const StatusChip(label: 'Imekamilika', variant: StatusVariant.success);
      case OrderStatus.cancelled:
        return const StatusChip(label: 'Imefutwa', variant: StatusVariant.danger);
      default:
        return StatusChip(label: status.name, variant: StatusVariant.warning);
    }
  }
}


