import 'package:material_ui/material_ui.dart';

import '../models/learning_reminder.dart';
import '../providers/wordwise_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_widgets.dart';

/// Screen allowing users to configure and persist their daily WordWise
/// learning reminder schedule (enable toggle, time, and days of the week).
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.controller,
  });

  final WordWiseController controller;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late LearningReminder _draft;

  static const List<String> _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _draft = widget.controller.reminder;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _draft.hour, minute: _draft.minute),
    );
    if (picked == null) return;
    setState(() {
      _draft = _draft.copyWith(hour: picked.hour, minute: picked.minute);
    });
  }

  void _toggleDay(int day) {
    final next = Set<int>.from(_draft.days);
    if (next.contains(day)) {
      if (next.length > 1) next.remove(day);
    } else {
      next.add(day);
    }
    setState(() => _draft = _draft.copyWith(days: next));
  }

  void _setPresetDays(Set<int> days) {
    setState(() => _draft = _draft.copyWith(days: days));
  }

  Future<void> _save() async {
    await widget.controller.updateReminder(_draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _draft.enabled
              ? 'Reminder set for ${_draft.formattedTime} (${_draft.daysSummary})'
              : 'Daily learning reminders turned off',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Reminders'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Status Banner
            FadeSlideIn(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: _draft.enabled
                      ? AppColors.tealGradient
                      : AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: (_draft.enabled ? AppColors.teal : AppColors.indigo)
                          .withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 9),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        _draft.enabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _draft.enabled ? 'Reminder Active' : 'Reminders Paused',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _draft.enabled
                                ? '${_draft.formattedTime}  •  ${_draft.daysSummary}'
                                : 'Turn on daily reminders to protect your study streak.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.90),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Toggle & Time Card
            FadeSlideIn(
              delayMs: 60,
              child: Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      title: const Text(
                        'Daily study reminder',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: const Text('Build a consistent English learning habit'),
                      value: _draft.enabled,
                      onChanged: (value) {
                        setState(() => _draft = _draft.copyWith(enabled: value));
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      enabled: _draft.enabled,
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.indigo.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.access_time_rounded, color: AppColors.indigo),
                      ),
                      title: const Text(
                        'Reminder time',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        _draft.formattedTime,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.indigo,
                        ),
                      ),
                      trailing: FilledButton.tonal(
                        onPressed: _draft.enabled ? _pickTime : null,
                        child: const Text('Change'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Repeat Days Card
            FadeSlideIn(
              delayMs: 120,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Repeat on',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Every day'),
                            onPressed: _draft.enabled
                                ? () => _setPresetDays({1, 2, 3, 4, 5, 6, 7})
                                : null,
                          ),
                          ActionChip(
                            label: const Text('Weekdays'),
                            onPressed: _draft.enabled
                                ? () => _setPresetDays({1, 2, 3, 4, 5})
                                : null,
                          ),
                          ActionChip(
                            label: const Text('Weekends'),
                            onPressed: _draft.enabled
                                ? () => _setPresetDays({6, 7})
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(7, (index) {
                          final day = index + 1;
                          final selected = _draft.days.contains(day);
                          return FilterChip(
                            label: Text(_dayLabels[index]),
                            selected: selected,
                            onSelected: _draft.enabled ? (_) => _toggleDay(day) : null,
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Note: Schedule preferences are saved locally on your device for offline access.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),

            FadeSlideIn(
              delayMs: 170,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save reminder schedule'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
