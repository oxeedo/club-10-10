import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dashboard/instructor_dashboard_screen.dart';
import 'courses/course_list_screen.dart';
import 'messages/message_list_screen.dart';
import '../widgets/app_drawer.dart';
import '../theme/app_theme.dart';
import 'earnings/earnings_screen.dart';
import '../providers/navigation_provider.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  void _onItemTapped(int index) {
    context.read<NavigationProvider>().setSelectedIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.watch<NavigationProvider>().selectedIndex;

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      drawer: const AppDrawer(),
      body: IndexedStack(
        index: selectedIndex,
        children: const [
          InstructorDashboardScreen(),
          CourseListScreen(),
          MessageListScreen(),
          EarningsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        height: 80,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(0, HugeIcons.strokeRoundedDashboardSquare01, 'Home'),
              _buildNavItem(1, HugeIcons.strokeRoundedBookOpen01, 'Courses'),
              _buildNavItem(2, HugeIcons.strokeRoundedChat01, 'Messages'),
              _buildNavItem(3, HugeIcons.strokeRoundedCoins01, 'Earnings'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, dynamic icon, String label) {
    final selectedIndex = context.watch<NavigationProvider>().selectedIndex;
    final isSelected = selectedIndex == index;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 0,
          vertical: 8,
        ),
        height: 56,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.getTextColor(context).withValues(alpha: 0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? theme.primaryColor : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: icon,
                color: isSelected ? Colors.white : AppTheme.getTextColor(context).withValues(alpha: 0.4),
                size: 20,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isSelected ? 1 : 0,
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.getTextColor(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
