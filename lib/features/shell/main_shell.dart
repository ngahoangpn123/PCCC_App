import 'package:flutter/material.dart';
import '../../core/di/locator.dart';
import '../../core/session/app_session.dart';
import '../home/screens/home_screen.dart';
import '../facility/screens/facility_hub_screen.dart';
import '../management/screens/management_screen.dart';
import '../training/screens/activity_screen.dart';
import '../notifications/screens/notifications_screen.dart';
import '../profile/screens/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int _index = 0, _unread = 0, _revision = 0;
  @override
  void initState() { super.initState(); AppSession.instance.addListener(_facilityChanged); _refreshUnread(); }
  @override
  void dispose() { AppSession.instance.removeListener(_facilityChanged); super.dispose(); }
  void _facilityChanged() { setState(() => _revision++); _refreshUnread(); }
  Future<void> _refreshUnread() async {
    final id = AppSession.instance.currentFacilityId;
    final count = await Locator.notifications.unreadCount();
    if (mounted && id == AppSession.instance.currentFacilityId) setState(() => _unread = count);
  }
  void _goTo(int index) { setState(() { _index = index; _revision++; }); _refreshUnread(); }
  Future<void> _openNotifications() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => NotificationsScreen(onChanged: _refreshUnread)));
    if (!mounted) return;
    setState(() => _revision++); _refreshUnread();
  }
  @override
  Widget build(BuildContext context) {
    final bell = IconButton(tooltip: 'Thông báo', onPressed: _openNotifications,
      icon: Badge(isLabelVisible: _unread > 0, label: Text('$_unread'), child: const Icon(Icons.notifications_outlined)));
    final page = switch (_index) {
      0 => HomeScreen(onOpenTab: _goTo, headerAction: bell),
      1 => FacilityHubScreen(headerAction: bell),
      2 => ManagementScreen(headerAction: bell),
      3 => ActivityScreen(headerAction: bell),
      _ => ProfileScreen(headerAction: bell),
    };
    return Scaffold(body: KeyedSubtree(key: ValueKey(_revision), child: page),
      bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Trang chủ'),
          NavigationDestination(icon: Icon(Icons.folder_open_outlined), label: 'Hồ sơ'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Quản lý'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Hoạt động'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Cá nhân'),
        ]));
  }
}
