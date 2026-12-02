import 'package:flutter/material.dart';

import '../equipment/screens/equipment_list_screen.dart';
import '../team/screens/team_hub_screen.dart';

/// Một module trong "Danh mục quản lý".
class ManagementModule {
  const ManagementModule({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget Function() builder;
  final bool highlight; // module trọng tâm
}

final managementModules = <ManagementModule>[
  ManagementModule(icon: Icons.groups_outlined, title: 'Nhân sự', subtitle: 'Danh sách, phân công và lịch sử huấn luyện', builder: () => const TeamHubScreen()),
  ManagementModule(icon: Icons.fire_extinguisher, title: 'Phương tiện', subtitle: 'Kiểm tra, bảo quản và bảo dưỡng', builder: () => const EquipmentListScreen()),
];
