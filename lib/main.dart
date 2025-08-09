
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'draggable_gantt_bar.dart';

void main() {
  runApp(const GanttChartApp());
}

class GanttChartApp extends StatelessWidget {
  const GanttChartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gantt Chart Editor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const GanttChartEditor(),
    );
  }
}

class GanttTask {
  String title;
  DateTime start;
  DateTime end;
  bool isMilestone;
  GanttTask({
    required this.title,
    required this.start,
    required this.end,
    this.isMilestone = false,
  });
}

class GanttChartEditor extends StatefulWidget {
  const GanttChartEditor({super.key});

  @override
  State<GanttChartEditor> createState() => _GanttChartEditorState();
}

class _GanttChartEditorState extends State<GanttChartEditor> {
  final List<GanttTask> _tasks = [
    GanttTask(
      title: 'Design',
      start: DateTime.now(),
      end: DateTime.now().add(Duration(days: 3)),
    ),
    GanttTask(
      title: 'Milestone 1',
      start: DateTime.now().add(Duration(days: 3)),
      end: DateTime.now().add(Duration(days: 3)),
      isMilestone: true,
    ),
    GanttTask(
      title: 'Development',
      start: DateTime.now().add(Duration(days: 4)),
      end: DateTime.now().add(Duration(days: 10)),
    ),
  ];

  static const double _barHeight = 28;
  static const double _barSpacing = 12;

  DateTime get _minDate => _tasks.map((t) => t.start).reduce((a, b) => a.isBefore(b) ? a : b);
  DateTime get _maxDate => _tasks.map((t) => t.end).reduce((a, b) => a.isAfter(b) ? a : b);
  int get _totalDays => _maxDate.difference(_minDate).inDays + 1;

  Widget _buildGanttChart() {
    if (_tasks.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        height: _tasks.length * (_barHeight + _barSpacing),
        width: (_totalDays * 40).toDouble() + 80,
  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        child: Stack(
          children: [
            // Date labels
            Positioned.fill(
              child: Row(
                children: List.generate(_totalDays, (i) {
                  final date = _minDate.add(Duration(days: i));
                  return Container(
                    width: 40,
                    alignment: Alignment.topCenter,
                    child: Text(DateFormat('MM/dd').format(date), style: const TextStyle(fontSize: 10)),
                  );
                }),
              ),
            ),
            // Task bars
            ..._tasks.asMap().entries.map((entry) {
              final i = entry.key;
              final task = entry.value;
              final startOffset = task.start.difference(_minDate).inDays;
              final duration = (task.isMilestone ? 1 : task.end.difference(task.start).inDays + 1);
              return Positioned(
                top: i * (_barHeight + _barSpacing) + 18,
                left: startOffset * 40.0,
                child: DraggableGanttBar(
                  width: duration * 40.0,
                  height: _barHeight,
                  color: task.isMilestone ? Colors.amber : Colors.blueAccent,
                  isMilestone: task.isMilestone,
                  onDrag: (dx) {
                    setState(() {
                      final daysDelta = (dx / 40.0).round();
                      if (task.isMilestone) {
                        task.start = task.start.add(Duration(days: daysDelta));
                        task.end = task.start;
                      } else {
                        task.start = task.start.add(Duration(days: daysDelta));
                        task.end = task.end.add(Duration(days: daysDelta));
                      }
                    });
                  },
                  label: task.title,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _addTask({bool milestone = false}) {
    setState(() {
      final now = DateTime.now();
      _tasks.add(GanttTask(
        title: milestone ? 'New Milestone' : 'New Task',
        start: now,
        end: milestone ? now : now.add(const Duration(days: 1)),
        isMilestone: milestone,
      ));
    });
  }

  void _removeTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  Widget _buildTaskRow(int index) {
    final task = _tasks[index];
    return Card(
      color: task.isMilestone ? Colors.amber[100] : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            // Title
            Expanded(
              flex: 2,
              child: InlineEditableText(
                initialText: task.title,
                label: task.isMilestone ? 'Milestone' : 'Task',
                onChanged: (val) {
                  setState(() => task.title = val);
                },
              ),
            ),
            // Start Date
            Expanded(
              flex: 2,
              child: InlineEditableDate(
                initialDate: task.start,
                label: 'Start',
                onChanged: (date) {
                  setState(() => task.start = date);
                },
              ),
            ),
            // End Date (hide for milestones)
            if (!task.isMilestone)
              Expanded(
                flex: 2,
                child: InlineEditableDate(
                  initialDate: task.end,
                  label: 'End',
                  onChanged: (date) {
                    setState(() => task.end = date);
                  },
                ),
              ),
            // Remove button
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _removeTask(index),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gantt Chart Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag),
            tooltip: 'Add Milestone',
            onPressed: () => _addTask(milestone: true),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Task',
            onPressed: () => _addTask(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: _buildGanttChart(),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _tasks.length,
              itemBuilder: (context, index) => _buildTaskRow(index),
            ),
          ),
        ],
      ),
    );
  }
}

class InlineEditableText extends StatefulWidget {
  final String initialText;
  final String label;
  final ValueChanged<String> onChanged;
  const InlineEditableText({
    super.key,
    required this.initialText,
    required this.label,
    required this.onChanged,
  });

  @override
  State<InlineEditableText> createState() => _InlineEditableTextState();
}

class _InlineEditableTextState extends State<InlineEditableText> {
  late TextEditingController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void didUpdateWidget(covariant InlineEditableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialText != widget.initialText) {
      _controller.text = widget.initialText;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return TextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (val) {
          setState(() => _editing = false);
          widget.onChanged(val);
        },
        onEditingComplete: () {
          setState(() => _editing = false);
          widget.onChanged(_controller.text);
        },
      );
    }
    return GestureDetector(
      onTap: () => setState(() => _editing = true),
      child: Row(
        children: [
          Text('${widget.label}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Flexible(child: Text(widget.initialText)),
          const Icon(Icons.edit, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}

class InlineEditableDate extends StatefulWidget {
  final DateTime initialDate;
  final String label;
  final ValueChanged<DateTime> onChanged;
  const InlineEditableDate({
    super.key,
    required this.initialDate,
    required this.label,
    required this.onChanged,
  });

  @override
  State<InlineEditableDate> createState() => _InlineEditableDateState();
}

class _InlineEditableDateState extends State<InlineEditableDate> {
  late DateTime _date;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
  }

  @override
  void didUpdateWidget(covariant InlineEditableDate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDate != widget.initialDate) {
      _date = widget.initialDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          setState(() => _date = picked);
          widget.onChanged(picked);
        }
      },
      child: Row(
        children: [
          Text('${widget.label}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(_dateFormat.format(_date)),
          const Icon(Icons.edit_calendar, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
