import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_spacing.dart';
import 'package:falcon_business/core/widgets/app_header.dart';
import 'package:falcon_business/core/widgets/app_search_bar.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/inventory/presentation/widgets/scan/barcode_scanner_dialog.dart';
import 'package:falcon_business/core/widgets/app_loading.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../providers/inventory_provider.dart';
import '../widgets/product_card.dart';

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(filteredProductsProvider);
    final businessAsync = ref.watch(tenantBusinessProvider);
    final currency = businessAsync.value?.currency ?? 'TZS';
    final searchQuery = ref.watch(productSearchQueryProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              title: 'Stoki ya Bidhaa',
              isHero: true,
              trailing: isAdmin
                  ? IconButton(
                      icon: const Icon(Iconsax.add_square_copy, color: Colors.white),
                      onPressed: () => context.push('/inventory/add'),
                    )
                  : null,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: Row(
                children: [
                  Expanded(
                    child: AppSearchBar(
                      hintText: 'Tafuta bidhaa...',
                      onChanged: (value) => ref.read(productSearchQueryProvider.notifier).updateQuery(value),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  _ActionButton(
                    icon: Iconsax.scan_barcode_copy,
                    onTap: () async {
                      final result = await showDialog<String>(
                        context: context,
                        builder: (context) => const BarcodeScannerDialog(),
                      );
                      if (result != null) {
                        ref.read(productSearchQueryProvider.notifier).updateQuery(result);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.m)),

          // Product List
          productsAsync.when(
            data: (products) {
              if (products.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.box_search,
                          size: 64,
                          color: AppColors.textMuted.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          searchQuery.isEmpty ? 'Huna bidhaa bado' : 'Hatujapata bidhaa',
                          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18),
                        ),
                      ],
                    ).animate().fadeIn().scale(),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = products[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s),
                        child: ProductCard(
                          product: product,
                          currency: currency,
                          index: index,
                          onTap: () => context.push('/inventory/${product.id}'),
                        ),
                      );
                    },
                    childCount: products.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: AppLoading(),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: Center(child: Text('Hitilafu: $error')),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => context.push('/inventory/add'),
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusM)),
              child: const Icon(Iconsax.add_copy, size: 24),
            ).animate().scale(delay: 400.ms, curve: Curves.fastOutSlowIn)
          : null,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusM),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
          child: Icon(icon, color: AppColors.navy, size: 20),
        ),
      ),
    );
  }
}




