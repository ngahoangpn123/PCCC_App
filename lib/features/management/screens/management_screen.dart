import 'package:flutter/material.dart';
import '../../team/screens/member_list_tab.dart';
import '../../equipment/screens/equipment_list_screen.dart';

class ManagementScreen extends StatelessWidget {
  const ManagementScreen({super.key, this.headerAction});

  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý'),
          actions: [if (headerAction != null) headerAction!],
          bottom: const TabBar(
            tabs: [Tab(text: 'Nhân viên'), Tab(text: 'Phương tiện')],
          ),
        ),
        body: const TabBarView(
          children: [
            MemberListTab(showAssignment: true),
            EquipmentListScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
