import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/theme/app_text_styles.dart';
import 'package:falcon_business/core/presentation/widgets/shimmer_loader.dart';
import 'package:falcon_business/core/utils/currency_formatter.dart';
import 'package:falcon_business/features/business/presentation/providers/business_provider.dart';
import 'package:falcon_business/features/reports/presentation/providers/expenses_provider.dart';
import 'package:falcon_business/core/widgets/app_buttons.dart';
import 'package:falcon_business/core/widgets/app_card.dart';
import '../../../../core/services/language_service.dart';

class ExpensesPage extends ConsumerStatefulWidget {
  const ExpensesPage({super.key});

  @override
  ConsumerState<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends ConsumerState<ExpensesPage> {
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
      ref.read(expensesProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = ref.watch(tenantBusinessProvider).value;
    final currency = business?.currency ?? 'TZS';
    final l10n = ref.watch(l10nProvider);

    final expensesAsync = ref.watch(expensesProvider);
    final notifier = ref.watch(expensesProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180.0,
            floating: false,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.navy,
            elevation: 0,
            leading: Center(
              child: IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.white, size: 20),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/reports');
                  }
                },
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  padding: const EdgeInsets.all(10),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.navy,
                    ),
                  ),
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                ],
              ),
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              title: Text(
                l10n.expenses,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Iconsax.add_square_copy, color: Colors.white),
                onPressed: () => _showAddExpenseDialog(context, ref, l10n),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  padding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
          expensesAsync.when(
            data: (expenses) => expenses.isEmpty
                ? SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: AppColors.navy.withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Iconsax.receipt_item_copy,
                              size: 64,
                              color: AppColors.navy.withValues(alpha: 0.2),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.noExpensesYet,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.recordExpenseEmptyState,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 32),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 240),
                            child: PrimaryButton(
                              label: l10n.recordExpense,
                              onPressed: () => _showAddExpenseDialog(context, ref, l10n),
                            ),
                          ),
                        ],
                      ).animate().fadeIn().slideY(begin: 0.1, end: 0),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == expenses.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.navy,
                                  strokeWidth: 3,
                                ),
                              ),
                            );
                          }
                          final expense = expenses[index];
                          return _ExpenseCard(
                            expense: expense,
                            currency: currency,
                            onLongPress: () => _showDeleteConfirmation(context, ref, expense.id),
                          ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
                        },
                        childCount: expenses.length + (notifier.hasMore ? 1 : 0),
                      ),
                    ),
                  ),
            loading: () => SliverFillRemaining(
              child: ShimmerLoader.list(count: 8),
            ),
            error: (e, st) => SliverFillRemaining(
              child: Center(
                child: Text(
                  'Hitilafu: $e',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.dangerText),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseDialog(context, ref, l10n),
        backgroundColor: AppColors.primary,
        elevation: 4,
        icon: const Icon(Icons.add, color: Colors.white, size: 24),
        label: Text(
          l10n.recordExpense,
          style: AppTextStyles.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
        ),
      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.5, end: 0),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, String expenseId) {
    final l10n = ref.read(l10nProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.deleteExpense, style: Theme.of(context).textTheme.titleMedium),
        content: Text(
          l10n.deleteExpenseConfirm,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel, style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              ref.read(expensesProvider.notifier).deleteExpense(expenseId);
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, WidgetRef ref, L10n l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddExpenseSheet(l10n: l10n),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final dynamic expense;
  final String currency;
  final VoidCallback onLongPress;

  const _ExpenseCard({
    required this.expense,
    required this.currency,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.arrow_up_copy, color: AppColors.dangerText, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.category,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    if (expense.description != null && expense.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        expense.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('dd MMM yyyy • HH:mm').format(expense.createdAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.format(expense.amount, currency: currency),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      fontFeatures: [const FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddExpenseSheet extends ConsumerStatefulWidget {
  final L10n l10n;
  const _AddExpenseSheet({required this.l10n});

  @override
  ConsumerState<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<_AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Text(
                widget.l10n.recordExpense,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _buildInputField(
                controller: _categoryController,
                label: widget.l10n.expenseCategory,
                hint: widget.l10n.recordExpenseHint,
                icon: Iconsax.category_copy,
                validator: (val) => val == null || val.isEmpty ? widget.l10n.categoryRequired : null,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _amountController,
                label: widget.l10n.amount,
                hint: '0.00',
                icon: Iconsax.money_3_copy,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return widget.l10n.amountRequired;
                  if (double.tryParse(val) == null || double.parse(val) <= 0) return widget.l10n.enterValidAmount;
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildInputField(
                controller: _descController,
                label: widget.l10n.descriptionOptional,
                hint: widget.l10n.recordExpenseDescHint,
                icon: Iconsax.document_text_copy,
                maxLines: 3,
              ),
              const SizedBox(height: 40),
              PrimaryButton(
                label: widget.l10n.saveExpense,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _submit,
                icon: const Icon(Iconsax.tick_circle_copy, color: AppColors.navy),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final amount = double.parse(_amountController.text.trim());
      await ref.read(expensesProvider.notifier).addExpense(
            category: _categoryController.text.trim(),
            amount: (amount * 100).round(),
            description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hitilafu: $e'),
            backgroundColor: AppColors.dangerText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 15),
          cursorColor: AppColors.navy,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5), fontSize: 14),
            prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.dangerText, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.dangerText, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}


