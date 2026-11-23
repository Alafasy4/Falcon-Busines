import 'package:falcon_business/core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../providers/sales_provider.dart';
import '../../domain/models/sale.dart';

class SalesHistoryPage extends ConsumerStatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  ConsumerState<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends ConsumerState<SalesHistoryPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(salesHistoryProvider.notifier).loadMore();
    }
  }

  void _showFilterSheet() {
    final notifier = ref.read(salesHistoryProvider.notifier);
    final currentFilter = notifier.filter;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SalesFilterSheet(
        initialFilter: currentFilter,
        onApply: (filter) {
          notifier.setFilter(filter);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final salesAsync = ref.watch(salesHistoryProvider);
    final business = ref.watch(tenantBusinessProvider).value;
    final notifier = ref.watch(salesHistoryProvider.notifier);
    final filter = notifier.filter;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.read(salesHistoryProvider.notifier).refresh(),
        color: AppColors.navy,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Premium Sliver App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: false,
                titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                title: Text(
                  'Historia ya Mauzo',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Iconsax.filter_copy, color: AppColors.textPrimary),
                      onPressed: _showFilterSheet,
                    ),
                    if (!filter.isEmpty)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.amber,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 8,
                            minHeight: 8,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
            if (!filter.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Iconsax.filter_search_copy, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (filter.startDate != null)
                                _FilterChip(
                                  label: 'Kuanzia: ${DateFormat('dd/MM').format(filter.startDate!)}',
                                  onDelete: () => notifier.setFilter(filter.copyWith(clearDate: true)),
                                ),
                              if (filter.paymentMethod != null)
                                _FilterChip(
                                  label: filter.paymentMethod!.displayName,
                                  onDelete: () => notifier.setFilter(filter.copyWith(clearMethod: true)),
                                ),
                            ],
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => notifier.setFilter(const SalesFilter()),
                        child: const Text('Futa Zote', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),

            salesAsync.when(
              data: (sales) {
                if (sales.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.receipt_item_copy,
                            size: 64,
                            color: AppColors.textMuted.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Hakuna mauzo yaliyofanyika bado.',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == sales.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: AppColors.navy,
                              ),
                            ),
                          );
                        }
                        final sale = sales[index];
                        return _SaleHistoryCard(
                          sale: sale,
                          currency: business?.currency ?? 'TZS',
                          index: index,
                        );
                      },
                      childCount: sales.length + (notifier.hasMore ? 1 : 0),
                    ),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.navy,
                  ),
                ),
              ),
              error: (e, st) => SliverFillRemaining(
                child: Center(
                  child: Text(
                    'Hitilafu: $e',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDelete;

  const _FilterChip({required this.label, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.navy.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.navy, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, size: 14, color: AppColors.navy),
          ),
        ],
      ),
    );
  }
}

class _SalesFilterSheet extends StatefulWidget {
  final SalesFilter initialFilter;
  final Function(SalesFilter) onApply;

  const _SalesFilterSheet({required this.initialFilter, required this.onApply});

  @override
  State<_SalesFilterSheet> createState() => _SalesFilterSheetState();
}

class _SalesFilterSheetState extends State<_SalesFilterSheet> {
  late DateTime? _startDate;
  late DateTime? _endDate;
  late PaymentMethod? _paymentMethod;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialFilter.startDate;
    _endDate = widget.initialFilter.endDate;
    _paymentMethod = widget.initialFilter.paymentMethod;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chuja Mauzo',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                    _paymentMethod = null;
                  });
                },
                child: const Text('Futa'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Tarehe', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picker = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: _startDate != null && _endDate != null
                          ? DateTimeRange(start: _startDate!, end: _endDate!)
                          : null,
                    );
                    if (picker != null) {
                      setState(() {
                        _startDate = picker.start;
                        _endDate = picker.end.add(const Duration(hours: 23, minutes: 59, seconds: 59));
                      });
                    }
                  },
                  icon: const Icon(Iconsax.calendar_1_copy, size: 18),
                  label: Text(_startDate == null ? 'Chagua Tarehe' : DateFormat('dd/MM/yyyy').format(_startDate!)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Njia ya Malipo', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: PaymentMethod.values.map((method) {
              final isSelected = _paymentMethod == method;
              return ChoiceChip(
                label: Text(method.displayName),
                selected: isSelected,
                onSelected: (val) {
                  setState(() => _paymentMethod = val ? method : null);
                },
                selectedColor: AppColors.navy,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.navy,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(SalesFilter(
                  startDate: _startDate,
                  endDate: _endDate,
                  paymentMethod: _paymentMethod,
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Tafuta', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleHistoryCard extends StatelessWidget {
  final Sale sale;
  final String currency;
  final int index;

  const _SaleHistoryCard({
    required this.sale,
    required this.currency,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM, HH:mm');
    final paymentType = sale.paymentMethod;

    return AppCard(
      onTap: () => context.push('/sales-history/${sale.id}'),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: paymentType.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(paymentType.icon, color: paymentType.color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paymentType.displayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateFormat.format(sale.createdAt),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                CurrencyFormatter.format(sale.payableAmount / 100.0, currency: currency),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: paymentType.color,
                    ),
              ),
              const SizedBox(height: 4),
              const Icon(Iconsax.arrow_right_3_copy, size: 14, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms).slideX(begin: 0.1, duration: 300.ms);
  }
}



