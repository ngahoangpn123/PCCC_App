import 'package:flutter/material.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../team/models/member.dart';
import '../../equipment/models/equipment.dart';
import '../management_modules.dart';

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({super.key, this.headerAction});
  final Widget? headerAction;
  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}
class _ManagementScreenState extends State<ManagementScreen> {
  late Future<(List<Member>, List<Equipment>)> _future = _load();
  Future<(List<Member>, List<Equipment>)> _load() async => (await Locator.team.getMembers(), await Locator.equipment.getEquipment());
  Future<void> _open(int index) async {
    await pushScreen(context, managementModules[index].builder());
    if (mounted) setState(() => _future = _load());
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Quản lý'), actions: [if (widget.headerAction != null) widget.headerAction!]),
    body: AsyncBody<(List<Member>, List<Equipment>)>(future: _future, builder: (context, data) {
      final (members, equipment) = data;
      return ListView(padding: const EdgeInsets.all(16), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _tile(0, members.length, '${members.where((m) => m.status == MemberStatus.active).length} đang tham gia')),
          const SizedBox(width: 12),
          Expanded(child: _tile(1, equipment.length, '${equipment.where((e) => e.status == EquipmentStatus.needCheck || e.status == EquipmentStatus.needRepair).length} cần xử lý')),
        ]),
      ]);
    }),
  );
  Widget _tile(int index, int count, String subtitle) => Card(color: AppColors.primary, child: InkWell(borderRadius: BorderRadius.circular(16), onTap: () => _open(index), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(managementModules[index].icon, color: AppColors.goldLight, size: 28), const SizedBox(height: 14), Text('$count', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)), Text(managementModules[index].title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12))]))));
}
