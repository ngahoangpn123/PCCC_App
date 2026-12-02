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
  DateTime _month = DateTime.now(), _selected = DateTime.now();
  int _filter = 0;
  bool _expanded = false;
  bool _deadline(CalendarEvent e) => e.kind == EventKind.deadline || e.kind == EventKind.maintenance;
  Future<void> _open(Widget screen) async { await pushScreen(context, screen); if (mounted) setState(() => _future = Locator.calendar.getEvents()); }
  Future<void> _event(CalendarEvent e) async { await openEventTarget(context, e); if (mounted) setState(() => _future = Locator.calendar.getEvents()); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Hoạt động'), actions: [if (widget.headerAction != null) widget.headerAction!]),
    body: AsyncBody<List<CalendarEvent>>(future: _future, builder: (context, events) {
      final markers = <DateTime,List<Color>>{};
      for (final e in events) { (markers[dateOnly(e.date)] ??= []).add(_deadline(e) ? AppColors.danger : AppColors.info); }
      final upcoming = events.where((e) => !dateOnly(e.date).isBefore(dateOnly(DateTime.now())) && (_filter == 0 || (_filter == 1) == _deadline(e))).toList();
      return ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: ListTile(leading: const Icon(Icons.menu_book), title: const Text('Tuyên truyền và phổ biến'), trailing: const Icon(Icons.chevron_right), onTap: () => _open(const TrainingHubScreen(dissemination: true)))),
        Card(child: ListTile(leading: const Icon(Icons.school_outlined), title: const Text('Huấn luyện và bồi dưỡng'), trailing: const Icon(Icons.chevron_right), onTap: () => _open(const TrainingHubScreen()))),
        Card(child: Column(children: [ListTile(title: const Text('Lịch công việc'), trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more), onTap: () => setState(() => _expanded = !_expanded)),
          if (_expanded) ...[MonthGrid(month: _month, selected: _selected, markers: markers, onSelect: (d) => setState(() => _selected = d), onMonthChanged: (d) => setState(() => _month = d)),
          const Text('Đỏ: thời hạn · Xanh: hoạt động'),
          for (final e in events.where((e) => sameDay(e.date, _selected))) EventTile(event: e, onTap: () => _event(e)),
          if (!events.any((e) => sameDay(e.date, _selected))) const Text('Không có sự kiện trong ngày')]])),
        const SizedBox(height: 12), Text('Sắp tới', style: Theme.of(context).textTheme.titleLarge),
        Wrap(spacing: 8, children: [for (final (i,label) in [(0,'Tất cả'),(1,'Thời hạn'),(2,'Hoạt động')]) ChoiceChip(label: Text(label), selected: _filter == i, onSelected: (_) => setState(() => _filter = i))]),
        for (final e in upcoming) EventTile(event: e, showDate: true, onTap: () => _event(e)),
        if (upcoming.isEmpty) const Text('Không có sự kiện sắp tới'),
      ]);
    }));
}
