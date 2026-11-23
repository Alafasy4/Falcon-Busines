import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/models/order.dart';
import '../providers/orders_provider.dart';

class MerchantOrdersPage extends ConsumerWidget {
  const MerchantOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(businessOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Oda za Wateja'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('Huna oda yoyote kwa sasa'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _OrderListItem(order: order);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Kosa: $e')),
      ),
    );
  }
}

class _OrderListItem extends ConsumerWidget {
  final Order order;
  const _OrderListItem({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Oda ya Mteja',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              _buildStatusChip(order.status),
            ],
          ),
          const Divider(height: 24),
          Text('Mteja: ${order.customerName ?? 'Mteja wa FalconBusiness'}', style: AppTextStyles.bodyLarge),
          Text('Simu: ${order.customerPhone ?? 'N/A'}', style: AppTextStyles.bodySmall),
          const SizedBox(height: 8),
          Text('Bidhaa:', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold)),
          ...order.items.map((item) => Text('${item.productName} x${item.quantity}')),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CurrencyFormatter.format(order.totalAmount, currency: 'TZS'),
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.navy),
              ),
              if (order.status == OrderStatus.pending)
                Row(
                  children: [
                    TextButton(
                      onPressed: () => ref.read(orderControllerProvider.notifier).rejectOrder(order.id),
                      child: const Text('Kataa', style: TextStyle(color: AppColors.dangerText)),
                    ),
                    ElevatedButton(
                      onPressed: () => ref.read(orderControllerProvider.notifier).acceptOrder(order.id),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
                      child: const Text('Kubali', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                )
              else if (order.status == OrderStatus.accepted)
                ElevatedButton(
                  onPressed: () => ref.read(orderControllerProvider.notifier).completeOrder(order.id),
                  child: const Text('Kamilisha'),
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
        return const StatusChip(label: 'Mpya', variant: StatusVariant.warning);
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


