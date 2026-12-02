import 'package:flutter/material.dart';
import 'dossier_list_tab.dart';
class FacilityHubScreen extends StatelessWidget {
  const FacilityHubScreen({super.key, this.initialTab = 0, this.headerAction});
  final int initialTab; // tương thích các liên kết cũ
  final Widget? headerAction;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hồ sơ PCCC & CNCH'), actions: [if (headerAction != null) headerAction!]),
    body: const DossierListTab(),
  );
}
