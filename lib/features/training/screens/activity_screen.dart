import 'package:flutter/material.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/async_body.dart';
import '../../calendar/models/calendar_event.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../calendar/widgets/month_grid.dart';
import 'training_hub_screen.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, this.headerAction});
  final Widget? headerAction;
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late Future<List<CalendarEvent>> _future = Locator.calendar.getEvents();
  DateTime _month = dateOnly(DateTime.now());
  DateTime _selected = dateOnly(DateTime.now());

  bool _deadline(CalendarEvent e) =>
      e.kind == EventKind.deadline || e.kind == EventKind.maintenance;

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (mounted) setState(() => _future = Locator.calendar.getEvents());
  }

  Future<void> _event(CalendarEvent e) async {
    await openEventTarget(context, e);
    if (mounted) setState(() => _future = Locator.calendar.getEvents());
  }

  void _changeMonth(DateTime month) {
    setState(() {
      _month = month;
      final today = dateOnly(DateTime.now());
      _selected = today.year == month.year && today.month == month.month
          ? today
          : DateTime(month.year, month.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Hoạt động'),
      actions: [if (widget.headerAction != null) widget.headerAction!],
    ),
    body: AsyncBody<List<CalendarEvent>>(
      future: _future,
      builder: (context, events) {
        final markers = <DateTime, List<Color>>{};
        for (final e in events) {
          final colors = markers.putIfAbsent(dateOnly(e.date), () => []);
          final color = _deadline(e) ? AppColors.danger : AppColors.info;
          if (!colors.contains(color)) colors.add(color);
        }
        final selectedEvents = events.where((e) => sameDay(e.date, _selected)).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(child: _activityTile(Icons.menu_book, 'Tuyên truyền', () => _open(const TrainingHubScreen(dissemination: true)))),
              const SizedBox(width: 12),
              Expanded(child: _activityTile(Icons.school_outlined, 'Huấn luyện', () => _open(const TrainingHubScreen()))),
            ]),
            const SizedBox(height: 16),
            Card(child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(children: [
                MonthGrid(
                  month: _month,
                  selected: _selected,
                  markers: markers,
                  onSelect: (d) => setState(() => _selected = d),
                  onMonthChanged: _changeMonth,
                ),
                const SizedBox(height: 8),
                const Wrap(alignment: WrapAlignment.center, spacing: 16, children: [
                  _Legend(color: AppColors.danger, label: 'Thời hạn'),
                  _Legend(color: AppColors.info, label: 'Hoạt động'),
                ]),
                const SizedBox(height: 8),
              ]),
            )),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Text(fmtFullDate(_selected), style: Theme.of(context).textTheme.titleMedium)),
              TextButton(onPressed: () => _changeMonth(dateOnly(DateTime.now())), child: const Text('Hôm nay')),
            ]),
            if (selectedEvents.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Không có lịch trong ngày', style: TextStyle(color: AppColors.textSecondary)))),
            for (final e in selectedEvents)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                leading: Icon(e.kind.icon, color: _deadline(e) ? AppColors.danger : AppColors.info),
                title: Text(e.title),
                subtitle: Text(
                  e.kind == EventKind.training
                      ? e.subtitle
                      : _deadline(e)
                      ? 'Thời hạn'
                      : e.kind.label,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _event(e),
              ),
          ],
        );
      },
    ),
  );

  Widget _activityTile(IconData icon, String title, VoidCallback onTap) => Card(
    color: AppColors.primary,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(children: [
          Icon(icon, color: AppColors.goldLight, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
        ]),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.circle, size: 8, color: color),
    const SizedBox(width: 5),
    Text(label, style: const TextStyle(fontSize: 12)),
  ]);
}
