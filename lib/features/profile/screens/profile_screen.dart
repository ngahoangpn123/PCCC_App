import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../auth/screens/login_screen.dart';
import '../models/user_account.dart';
import 'account_info_screen.dart';
import '../../facility/screens/facility_info_tab.dart';
import 'facility_switch_screen.dart';
import 'help_screen.dart';
import 'notification_settings_screen.dart';
import 'security_screen.dart';

/// Tab "Cá nhân".
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.headerAction});
  final Widget? headerAction;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserAccount> _future = Locator.profile.getAccount();

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (!mounted) return;
    setState(() => _future = Locator.profile.getAccount());
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(
      context,
      title: 'Đăng xuất',
      message: 'Bạn có chắc muốn đăng xuất?',
      confirmLabel: 'Đăng xuất',
    );
    if (!ok) return;
    await Locator.auth.signOut();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cá nhân'), actions: [if (widget.headerAction != null) widget.headerAction!]),
      body: AsyncBody<UserAccount>(
        future: _future,
        builder: (context, a) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(color: AppColors.primaryDark, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              Row(children: [PersonAvatar(a.name, radius: 26), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), Text(a.role, style: const TextStyle(color: Colors.white70)), Text(a.email, style: const TextStyle(color: Colors.white70, fontSize: 12))]))]),
              const SizedBox(height: 16),
              Material(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(12), child: ListTile(leading: const Icon(Icons.business_outlined, color: Colors.white), title: const Text('Cơ sở đang quản lý', style: TextStyle(color: Colors.white70, fontSize: 12)), subtitle: Text(AppSession.instance.currentFacilityName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), trailing: const Icon(Icons.expand_more, color: Colors.white), onTap: () => _open(const FacilitySwitchScreen()))),
            ]))),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  _MenuTile(Icons.person_outline, 'Thông tin tài khoản', () => _open(const AccountInfoScreen())),
                  _MenuTile(Icons.business_outlined, 'Thông tin cơ sở', () => _open(Scaffold(appBar: AppBar(title: const Text('Thông tin cơ sở')), body: const FacilityInfoTab()))),
                  _MenuTile(Icons.notifications_active_outlined, 'Cài đặt thông báo',
                      () => _open(const NotificationSettingsScreen())),
                  _MenuTile(Icons.lock_outline, 'Bảo mật & đăng nhập', () => _open(const SecurityScreen())),
                  _MenuTile(Icons.help_outline, 'Hướng dẫn, hỗ trợ & phản hồi', () => _open(const HelpScreen()),
                      showDivider: false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text('Phiên bản 0.1.0 (giao diện)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(this.icon, this.title, this.onTap, {this.showDivider = true});

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        if (showDivider) const Divider(indent: 56),
      ],
    );
  }
}
