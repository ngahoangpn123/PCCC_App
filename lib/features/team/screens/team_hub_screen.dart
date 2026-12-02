import 'package:flutter/material.dart';
import 'member_list_tab.dart';
import 'task_assignment_tab.dart';
class TeamHubScreen extends StatelessWidget {
  const TeamHubScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  Widget build(BuildContext context) => DefaultTabController(length: 2,
    initialIndex: initialTab == 3 ? 1 : 0,
    child: Scaffold(appBar: AppBar(title: const Text('Nhân sự'), bottom: const TabBar(tabs: [Tab(text: 'Nhân sự'), Tab(text: 'Phân công')])),
      body: const TabBarView(children: [MemberListTab(), TaskAssignmentTab()])));
}
