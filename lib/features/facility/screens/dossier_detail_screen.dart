import 'package:flutter/material.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/history_timeline.dart';
import '../../../core/widgets/status_chip.dart';
import '../models/dossier.dart';
import 'dossier_form_screen.dart';
import 'form_template_detail_screen.dart';
class DossierDetailScreen extends StatefulWidget {
  const DossierDetailScreen({super.key, required this.dossierId});
  final String dossierId;
  @override
  State<DossierDetailScreen> createState() => _DossierDetailScreenState();
}
class _DossierDetailScreenState extends State<DossierDetailScreen> {
  late Future<Dossier> _future = Locator.facility.getDossier(widget.dossierId);
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Chi tiết hồ sơ')),
    body: AsyncBody<Dossier>(future: _future, builder: (context, d) => ListView(padding: const EdgeInsets.all(16), children: [
      Text(d.title, style: Theme.of(context).textTheme.titleLarge),
      Align(alignment: Alignment.centerLeft, child: StatusChip(label: d.internalLabel, color: d.internalColor)),
      Text('Người phụ trách: ${d.owner}'), Text('Cập nhật: ${fmtDate(d.updatedAt)}'),
      if (d.dueDate != null) Text('Hạn theo dõi mẫu: ${fmtDate(d.dueDate!)}'),
      const SizedBox(height: 12), const Text('Thành phần cần bổ sung (tiêu chí mẫu)'),
      for (final part in d.missingParts) ListTile(leading: const Icon(Icons.warning_amber), title: Text(part)),
      if (d.missingParts.isEmpty) const Text('Không thiếu trường cơ bản; cần đối chiếu nội dung thực tế.'),
      OutlinedButton(onPressed: () async { final templates = await Locator.facility.getFormTemplates(); final t = templates.where((t) => t.code == d.formCode).firstOrNull; if (!context.mounted) return; if (t == null) { showSnack(context, 'Chưa có biểu mẫu'); return; } await pushScreen(context, FormTemplateDetailScreen(template: t)); }, child: Text('Hướng dẫn mẫu ${d.formCode}')),
      const Text('Tài liệu đã lưu (tên tệp mẫu)'),
      for (final file in d.attachments) ListTile(leading: const Icon(Icons.description_outlined), title: Text(file)),
      Text(d.note), const Text('Lịch sử cập nhật'), HistoryTimeline(entries: d.history),
      FilledButton(onPressed: () async { await pushScreen(context, DossierFormScreen(dossier: d)); if (mounted) setState(() => _future = Locator.facility.getDossier(widget.dossierId)); }, child: Text(d.isComplete ? 'Cập nhật hồ sơ' : 'Bổ sung hồ sơ')),
    ])));
}
