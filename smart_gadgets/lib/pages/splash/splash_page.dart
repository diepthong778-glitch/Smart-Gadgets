import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/theme/app_colors.dart';
import '../auth/login_page.dart';
import '../shell/main_shell.dart';

class SplashPage extends StatefulWidget {
  final AppDependencies dependencies;

  const SplashPage({
    super.key,
    required this.dependencies,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _checking = false;

  Future<void> _enterApp() async {
    if (_checking) {
      return;
    }

    setState(() => _checking = true);
    final isAuthenticated =
        await widget.dependencies.authRepository.restoreSession();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => isAuthenticated
            ? MainShell(dependencies: widget.dependencies)
            : LoginPage(dependencies: widget.dependencies),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF9F1E3), Color(0xFFEFE4D1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Column(
              children: [
                const _BrandPill(),
                const Spacer(),
                Hero(
                  tag: 'smart-gadgets-mascot',
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(38),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 34,
                          offset: const Offset(0, 22),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/brand/smart_gadgets_mascot.png',
                      width: 300,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Smart Gadgets',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    height: 1.02,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Chụp lại khoảnh khắc chi tiêu, hiểu rõ tiền của bạn mỗi ngày.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 16,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _checking ? null : _enterApp,
                  icon: _checking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt_rounded),
                  label: Text(_checking ? 'Đang kiểm tra...' : 'Bắt đầu'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Photo-first spending tracker',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandPill extends StatelessWidget {
  const _BrandPill();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.line),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              'Smart Gadgets',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
