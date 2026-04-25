import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/unauthorized_handler.dart';
import '../auth/login_page.dart';
import '../home/home_page.dart';
import '../expense/search_expense_page.dart';
import '../profile/profile_page.dart';
import '../statistics/statistics_page.dart';

class MainShell extends StatefulWidget {
  final AppDependencies dependencies;

  const MainShell({
    super.key,
    required this.dependencies,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    UnauthorizedHandler.instance.setCallback(_redirectToLogin);
  }

  @override
  void dispose() {
    UnauthorizedHandler.instance.setCallback(null);
    super.dispose();
  }

  void _redirectToLogin() {
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginPage(dependencies: widget.dependencies),
      ),
      (_) => false,
    );
  }

  Future<void> _logout() async {
    await widget.dependencies.authRepository.logout();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginPage(dependencies: widget.dependencies),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(dependencies: widget.dependencies),
      SearchExpensePage(dependencies: widget.dependencies),
      StatisticsPage(
        dependencies: widget.dependencies,
        month: DateTime(DateTime.now().year, DateTime.now().month),
      ),
      ProfilePage(
        dependencies: widget.dependencies,
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.manage_search_rounded),
            label: 'Tìm kiếm',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}
