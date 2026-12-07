import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../companions/data/companion_model.dart';
import 'companion_onboarding_screen.dart';

final myAvailabilityProvider = FutureProvider<List<AvailabilitySlotModel>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(companionAppServiceProvider).fetchMyAvailability(user.id);
});

class CompanionAvailabilityScreen extends ConsumerStatefulWidget {
  const CompanionAvailabilityScreen({super.key});

  @override
  ConsumerState<CompanionAvailabilityScreen> createState() =>
      _CompanionAvailabilityScreenState();
}

class _CompanionAvailabilityScreenState
    extends ConsumerState<CompanionAvailabilityScreen> {
  int _selectedDay = 1; // Monday
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  bool _saving = false;

  static const _days = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  String _formatSqlTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  Future<void> _addSlot() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final startMin = _startTime.hour * 60 + _startTime.minute;
    final endMin = _endTime.hour * 60 + _endTime.minute;
    if (endMin <= startMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(companionAppServiceProvider)
          .addAvailabilitySlot(
            userId: user.id,
            dayOfWeek: _selectedDay,
            startTime: _formatSqlTime(_startTime),
            endTime: _formatSqlTime(_endTime),
          );
      ref.invalidate(myAvailabilityProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Availability slot added.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slotsAsync = ref.watch(myAvailabilityProvider);

    return AppScaffold(
      bannerText: 'Companion Availability • Schedule',
      maxContentWidth: 760,
      headerAction: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
        onPressed: () => context.go('/companion/dashboard'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manage Weekly Availability',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Set the days and hours when families can book you for companionship visits.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 20),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Availability Slot',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: _selectedDay,
                  items: List.generate(
                    7,
                    (i) => DropdownMenuItem(value: i, child: Text(_days[i])),
                  ),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDay = val);
                  },
                  decoration: InputDecoration(
                    labelText: 'Day of Week',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final p = await showTimePicker(
                            context: context,
                            initialTime: _startTime,
                          );
                          if (p != null) setState(() => _startTime = p);
                        },
                        icon: const Icon(Icons.access_time),
                        label: Text('Start: ${_startTime.format(context)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final p = await showTimePicker(
                            context: context,
                            initialTime: _endTime,
                          );
                          if (p != null) setState(() => _endTime = p);
                        },
                        icon: const Icon(Icons.access_time_filled),
                        label: Text('End: ${_endTime.format(context)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _addSlot,
                    icon: const Icon(Icons.add),
                    label: Text(_saving ? 'Saving...' : 'Add Slot'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Your Saved Slots',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          slotsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
            error: (e, _) => SectionCard(child: Text('Error: $e')),
            data: (slots) {
              if (slots.isEmpty) {
                return const SectionCard(
                  child: Text('No weekly slots added yet.'),
                );
              }
              return Column(
                children: slots.map((slot) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SectionCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                slot.dayLabel,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                slot.shortRange,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(companionAppServiceProvider)
                                  .deleteAvailabilitySlot(slot.id);
                              ref.invalidate(myAvailabilityProvider);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
