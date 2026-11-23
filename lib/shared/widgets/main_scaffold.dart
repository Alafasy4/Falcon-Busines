import 'package:falcon_business/core/theme/app_colors.dart';
import 'package:falcon_business/core/utils/breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location == '/') return 0;
    if (location.startsWith('/inventory')) return 1;
    if (location.startsWith('/pos')) return 2;
    if (location.startsWith('/reports')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/inventory');
        break;
      case 2:
        context.go('/pos');
        break;
      case 3:
        context.go('/reports');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = AppBreakpoints.isDesktop(context);
    final bool isTablet = AppBreakpoints.isTablet(context);
    final bool useNavRail = isDesktop || isTablet;

    return Scaffold(
      body: Row(
        children: [
          if (useNavRail)
            NavigationRail(
              selectedIndex: _calculateSelectedIndex(context),
              onDestinationSelected: (index) => _onItemTapped(index, context),
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.amber.withValues(alpha: 0.1),
              selectedIconTheme: const IconThemeData(color: AppColors.amber),
              selectedLabelTextStyle: const TextStyle(
                color: AppColors.amber,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedIconTheme: const IconThemeData(color: AppColors.textMuted),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Iconsax.home_copy),
                  selectedIcon: Icon(Iconsax.home),
                  label: Text('Nyumbani'),
                ),
                NavigationRailDestination(
                  icon: Icon(Iconsax.archive_1_copy),
                  selectedIcon: Icon(Iconsax.archive_1),
                  label: Text('Stoo'),
                ),
                NavigationRailDestination(
                  icon: Icon(Iconsax.add_square_copy),
                  selectedIcon: Icon(Iconsax.add_square),
                  label: Text('Uza'),
                ),
                NavigationRailDestination(
                  icon: Icon(Iconsax.chart_1_copy),
                  selectedIcon: Icon(Iconsax.chart_1),
                  label: Text('Ripoti'),
                ),
                NavigationRailDestination(
                  icon: Icon(Iconsax.user_copy),
                  selectedIcon: Icon(Iconsax.user),
                  label: Text('Akaunti'),
                ),
              ],
            ),
          if (useNavRail) const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: !useNavRail
          ? Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: _calculateSelectedIndex(context),
                onTap: (index) => _onItemTapped(index, context),
                type: BottomNavigationBarType.fixed,
                items: [
                  const BottomNavigationBarItem(
                    icon: Icon(Iconsax.home_copy),
                    activeIcon: Icon(Iconsax.home),
                    label: 'Nyumbani',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Iconsax.archive_1_copy),
                    activeIcon: Icon(Iconsax.archive_1),
                    label: 'Stoo',
                  ),
                  BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.navy,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Iconsax.add_square, color: Colors.white),
                    ),
                    label: 'Uza',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Iconsax.chart_1_copy),
                    activeIcon: Icon(Iconsax.chart_1),
                    label: 'Ripoti',
                  ),
                  const BottomNavigationBarItem(
                    icon: Icon(Iconsax.user_copy),
                    activeIcon: Icon(Iconsax.user),
                    label: 'Akaunti',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
