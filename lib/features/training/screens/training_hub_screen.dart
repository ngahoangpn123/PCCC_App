import 'package:flutter/material.dart';

import '../../../core/di/locator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/choice_filter_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../models/training.dart';
import 'training_session_detail_screen.dart';
import 'training_session_form_screen.dart';

/// Chức năng 4: Huấn luyện, bồi dưỡng nghiệp vụ.
class TrainingHubScreen extends StatelessWidget {
  const TrainingHubScreen({super.key, this.dissemination = false});
  final bool dissemination;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(dissemination ? 'Tuyên truyền và phổ biến' : 'Huấn luyện và bồi dưỡng')), body: _SessionsTab(dissemination: dissemination));
  }
}

class _SessionsTab extends StatefulWidget {
  const _SessionsTab({this.dissemination = false});
  final bool dissemination;

  @override
  State<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends State<_SessionsTab> {
  late Future<List<TrainingSession>> _future;
  SessionStatus? _status;

  @override
  void initState() {
    super.initState();
    _future = Locator.training.getSessions();
  }

  void _reload() => setState(() => _future = Locator.training.getSessions());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tạo buổi huấn luyện',
        onPressed: () async {
          await pushScreen(context, TrainingSessionFormScreen(presetKind: widget.dissemination ? sessionKinds.last : sessionKinds.first));
          _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: AsyncBody<List<TrainingSession>>(
        future: _future,
        builder: (context, all) {
          final list = all.where((s) => (s.kind == sessionKinds.last) == widget.dissemination && (_status == null || s.status == _status)).toList();
          return Column(
            children: [
              const SizedBox(height: 8),
              ChoiceFilterBar<SessionStatus?>(
                options: [null, ...SessionStatus.values],
                selected: _status,
                labelOf: (s) => s?.label ?? 'Tất cả',
                onSelected: (s) => setState(() => _status = s),
              ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(icon: Icons.school_outlined, message: 'Không có buổi huấn luyện')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) => SessionCard(
                          session: list[i],
                          onTap: () async {
                            await pushScreen(context, TrainingSessionDetailScreen(sessionId: list[i].id));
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

class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.session, required this.onTap});

  final TrainingSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text('${s.date.day}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
                    Text('Th${s.date.month}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('${fmtTime(s.date)} · ${s.location}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusChip(label: s.status.label, color: s.status.color),
                        const SizedBox(width: 8),
                        Text(
                          s.status == SessionStatus.done
                              ? 'Có mặt ${s.presentCount}/${s.attendance.length}'
                              : '${s.attendance.length} người tham gia',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
