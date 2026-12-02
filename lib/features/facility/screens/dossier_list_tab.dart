import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/choice_filter_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/search_box.dart';
import '../models/dossier.dart';
import 'dossier_detail_screen.dart';
import 'dossier_form_screen.dart';

/// Theo dõi hồ sơ: thiếu, sắp đến hạn, đã nộp, cần bổ sung...
class DossierListTab extends StatefulWidget {
  const DossierListTab({super.key});

  @override
  State<DossierListTab> createState() => _DossierListTabState();
}

class _DossierListTabState extends State<DossierListTab> {
  late Future<List<Dossier>> _future;
  String _status = 'Tất cả';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = Locator.facility.getDossiers();
  }

  void _reload() => setState(() => _future = Locator.facility.getDossiers());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await pushScreen(context, const DossierFormScreen());
          _reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('Tạo hồ sơ'),
      ),
      body: AsyncBody<List<Dossier>>(
        future: _future,
        builder: (context, all) {
          final q = _query.toLowerCase();
          final list = all.where((d) {
            final okStatus = _status == 'Tất cả' || (_status == 'Đầy đủ' ? d.isComplete : !d.isComplete);
            final okQuery = q.isEmpty ||
                d.title.toLowerCase().contains(q) ||
                d.formCode.toLowerCase().contains(q);
            return okStatus && okQuery;
          }).toList()
            ..sort((a, b) {
              final ad = a.dueDate ?? DateTime(2100);
              final bd = b.dueDate ?? DateTime(2100);
              final rank = (Dossier d) => d.isOverdue ? 0 : d.isComplete ? 2 : 1;
              final r = rank(a).compareTo(rank(b));
              return r != 0 ? r : ad.compareTo(bd);
            });

          return Column(
            children: [
              Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
                Text('${all.where((d) => d.isComplete).length}/${all.length} hồ sơ đầy đủ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: all.isNotEmpty && all.every((d) => d.isComplete) ? AppColors.success : AppColors.danger)),
                const Text('Danh mục mẫu · Chưa xác minh diện áp dụng'),
                Text('${all.where((d) => !d.isComplete && !d.isOverdue).length} còn thiếu · ${all.where((d) => d.isOverdue).length} quá hạn'),
                OutlinedButton.icon(onPressed: () => showDialog<void>(context: context, builder: (c) => AlertDialog(title: const Text('Xem trước danh mục xuất PDF + ZIP'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('Mô phỏng: chưa tạo tệp thật.'), for (final d in all) ListTile(title: Text(d.title), subtitle: Text('${d.internalLabel} · ${d.attachments.length} tệp mẫu'))])), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Đóng'))])), icon: const Icon(Icons.download_outlined), label: const Text('Xuất bộ hồ sơ')),
              ]))),
              SearchBox(
                hint: 'Tìm tên hoặc mã hồ sơ',
                onChanged: (v) => setState(() => _query = v),
              ),
              ChoiceFilterBar<String>(
                options: const ['Tất cả', 'Cần xử lý', 'Đầy đủ'],
                selected: _status,
                labelOf: (s) => s,
                onSelected: (s) => setState(() => _status = s),
              ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(
                        icon: Icons.folder_open,
                        message: 'Không có hồ sơ nào',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => DossierCard(
                          dossier: list[i],
                          onTap: () async {
                            await pushScreen(
                              context,
                              DossierDetailScreen(dossierId: list[i].id),
                            );
                            _reload();
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DossierCard extends StatelessWidget {
  const DossierCard({super.key, required this.dossier, required this.onTap});

  final Dossier dossier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final due = dossier.dueDate;
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(12), child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      leading: Icon(dossier.isComplete ? Icons.task_outlined : Icons.description_outlined, color: AppColors.primary),
      title: Text(dossier.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(dossier.formCode, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Text([dossier.internalLabel, if (due != null && !dossier.isComplete) dueText(due)].join(' · '), style: TextStyle(color: dossier.internalColor, fontSize: 13)),
      ]), trailing: const Icon(Icons.chevron_right), onTap: onTap,
    ));
  }
}
