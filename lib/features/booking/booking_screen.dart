import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../services/family_profile_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/service_card.dart';
import '../companions/data/companion_model.dart';
import '../companions/providers/companion_provider.dart';
import 'data/service_model.dart';
import 'providers/booking_provider.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String? initialServiceId;
  final String? initialCompanionId;

  const BookingScreen({
    super.key,
    this.initialServiceId,
    this.initialCompanionId,
  });

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  int _step = 0;
  bool _isSubmitting = false;

  ServiceModel? _selectedService;
  CompanionModel? _selectedCompanion;

  final _seniorFormKey = GlobalKey<FormState>();
  final _seniorNameController = TextEditingController();
  final _seniorAgeController = TextEditingController();
  final _seniorPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _preferencesController = TextEditingController();
  final _emergencyController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  int _durationHours = 3;

  bool _defaultsInitialized = false;

  final List<TimeOfDay> _timeSlots = const [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 10, minute: 0),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 15, minute: 0),
    TimeOfDay(hour: 16, minute: 0),
    TimeOfDay(hour: 17, minute: 0),
  ];

  @override
  void dispose() {
    _seniorNameController.dispose();
    _seniorAgeController.dispose();
    _seniorPhoneController.dispose();
    _addressController.dispose();
    _preferencesController.dispose();
    _emergencyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initDefaults(
    List<ServiceModel> services,
    List<CompanionModel> companions,
  ) {
    if (_defaultsInitialized) return;
    if (widget.initialServiceId != null) {
      try {
        _selectedService = services.firstWhere(
          (s) => s.id == widget.initialServiceId,
        );
      } catch (_) {}
    }
    if (_selectedService == null && services.isNotEmpty) {
      _selectedService = services.first;
    }

    if (widget.initialCompanionId != null) {
      try {
        _selectedCompanion = companions.firstWhere(
          (c) => c.userId == widget.initialCompanionId,
        );
      } catch (_) {}
    }
    _defaultsInitialized = true;
  }

  DateTime get _startDateTime => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  DateTime get _endDateTime =>
      _startDateTime.add(Duration(hours: _durationHours));

  double get _estimatedTotal =>
      (_selectedService?.pricePerHour ?? 0) * _durationHours;

  String get _stepTitle {
    switch (_step) {
      case 0:
        return 'Step 1 of 8 • Select Service';
      case 1:
        return 'Step 2 of 8 • Senior Citizen Details';
      case 2:
        return 'Step 3 of 8 • Select Visit Date';
      case 3:
        return 'Step 4 of 8 • Select Time Slot';
      case 4:
        return 'Step 5 of 8 • Visit Duration';
      case 5:
        return 'Step 6–7 of 8 • Choose Companion';
      case 6:
        return 'Step 8–9 of 8 • Review & Confirm';
      default:
        return 'Step 10 • Booking Confirmed';
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  bool _validateStep() {
    if (_step == 0) {
      if (_selectedService == null) {
        _showSnack('Please select a service');
        return false;
      }
    } else if (_step == 1) {
      if (!_seniorFormKey.currentState!.validate()) {
        return false;
      }
    }
    return true;
  }

  void _nextStep() {
    if (!_validateStep()) return;
    if (_step < 6) {
      setState(() => _step++);
    } else {
      _submitBooking();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  Future<void> _submitBooking() async {
    setState(() => _isSubmitting = true);
    try {
      final bookingService = ref.read(bookingServiceProvider);
      await bookingService.createBooking(
        serviceId: _selectedService!.id,
        startTime: _startDateTime,
        endTime: _endDateTime,
        address: _addressController.text.trim(),
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        seniorName: _seniorNameController.text.trim(),
        seniorAge: int.tryParse(_seniorAgeController.text.trim()) ?? 70,
        seniorPhone: _seniorPhoneController.text.trim().isNotEmpty
            ? _seniorPhoneController.text.trim()
            : null,
        specialPreferences: _preferencesController.text.trim().isNotEmpty
            ? _preferencesController.text.trim()
            : null,
        emergencyContact: _emergencyController.text.trim().isNotEmpty
            ? _emergencyController.text.trim()
            : null,
        companionId: _selectedCompanion?.userId,
      );

      ref.invalidate(myBookingsProvider);
      if (mounted) {
        setState(() => _step = 7); // Confirmation
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Failed to create booking: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(servicesProvider);
    final companionsAsync = ref.watch(approvedCompanionsProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    return AppScaffold(
      bannerText: 'Book a Companion • Guided 10-Step Booking',
      maxContentWidth: 820,
      headerAction: IconButton(
        icon: Icon(Icons.close, color: headingColor),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/dashboard');
          }
        },
      ),
      body: servicesAsync.when(
        loading: () => const SizedBox(
          height: 300,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (err, _) => SectionCard(
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(
                'Failed to load services.\n$err',
                textAlign: TextAlign.center,
                style: TextStyle(color: headingColor),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(servicesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (services) {
          if (services.isEmpty) {
            return SectionCard(
              child: Text(
                'No services are currently active.',
                style: TextStyle(color: headingColor),
              ),
            );
          }

          final companions =
              companionsAsync.asData?.value ?? const <CompanionModel>[];
          _initDefaults(services, companions);

          if (_step == 7) {
            return _buildConfirmationCard(headingColor, subtitleColor);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _stepTitle,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_step + 1) / 7.0,
                  minHeight: 8,
                  backgroundColor: isDark ? Colors.white24 : Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_step == 0) _buildServiceStep(services, headingColor, subtitleColor),
              if (_step == 1) _buildSeniorDetailsStep(headingColor, subtitleColor),
              if (_step == 2) _buildDateStep(headingColor, subtitleColor),
              if (_step == 3) _buildTimeSlotStep(headingColor, subtitleColor),
              if (_step == 4) _buildDurationStep(headingColor, subtitleColor),
              if (_step == 5) _buildCompanionStep(companionsAsync, headingColor, subtitleColor),
              if (_step == 6) _buildSummaryStep(headingColor, subtitleColor),

              const SizedBox(height: 24),

              Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: OutlinedButton.icon(
                          onPressed: _isSubmitting ? null : _prevStep,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: headingColor,
                            side: BorderSide(
                              color: isDark ? Colors.white54 : AppColors.primary,
                            ),
                          ),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Back'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: _step == 6 ? 'Confirm & Request Visit' : 'Continue',
                      icon: _step == 6 ? Icons.check : Icons.arrow_forward,
                      isLoading: _isSubmitting,
                      onPressed: _nextStep,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildServiceStep(
    List<ServiceModel> services,
    Color headingColor,
    Color subtitleColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a Service',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'DNM Care provides non-clinical senior companionship only.',
          style: TextStyle(color: subtitleColor, fontSize: 15),
        ),
        const SizedBox(height: 18),
        ...services.map((service) {
          final isSelected = _selectedService?.id == service.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selectedService = service),
              borderRadius: BorderRadius.circular(24),
              child: SectionCard(
                backgroundColor: isSelected ? AppColors.lavenderTint : null,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        iconForServiceName(service.name),
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            style: TextStyle(
                              color: headingColor,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (service.description != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              service.description!,
                              style: TextStyle(
                                color: subtitleColor,
                                fontSize: 14,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            '₹${service.pricePerHour.toStringAsFixed(0)} / hour',
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Radio<String>(
                      value: service.id,
                      // ignore: deprecated_member_use
                      groupValue: _selectedService?.id,
                      // ignore: deprecated_member_use
                      onChanged: (_) =>
                          setState(() => _selectedService = service),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSeniorDetailsStep(Color headingColor, Color subtitleColor) {
    final savedSeniors = ref.watch(seniorProfilesProvider).asData?.value ?? [];
    final savedAddresses = ref.watch(userAddressesProvider).asData?.value ?? [];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _seniorFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Senior Citizen Details',
            style: TextStyle(
              color: headingColor,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter details of your parent or elderly relative for safe coordination.',
            style: TextStyle(color: subtitleColor, fontSize: 15),
          ),
          if (savedSeniors.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Quick-fill from saved senior profile:',
              style: TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: savedSeniors.map((s) {
                return ActionChip(
                  backgroundColor: isDark ? AppColors.darkCard : AppColors.cream,
                  avatar: Icon(
                    Icons.elderly,
                    size: 18,
                    color: headingColor,
                  ),
                  label: Text(
                    '${s.fullName} (${s.age})',
                    style: TextStyle(color: headingColor),
                  ),
                  onPressed: () {
                    setState(() {
                      _seniorNameController.text = s.fullName;
                      _seniorAgeController.text = s.age.toString();
                      if (s.phone != null) {
                        _seniorPhoneController.text = s.phone!;
                      }
                      if (s.address != null) {
                        _addressController.text = s.address!;
                      }
                      if (s.specialPreferences != null) {
                        _preferencesController.text = s.specialPreferences!;
                      }
                      if (s.emergencyContactPhone != null) {
                        _emergencyController.text =
                            '${s.emergencyContactName ?? ''} ${s.emergencyContactPhone!}'
                                .trim();
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
          if (savedAddresses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: savedAddresses.map((addr) {
                return ActionChip(
                  backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                  avatar: Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: headingColor,
                  ),
                  label: Text(
                    'Use ${addr.label}',
                    style: TextStyle(color: headingColor),
                  ),
                  onPressed: () {
                    setState(() => _addressController.text = addr.fullAddress);
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          CustomTextField(
            controller: _seniorNameController,
            label: 'Senior Full Name',
            hintText: 'e.g. Kamala Devi',
            validator: Validators.validateFullName,
            prefixIcon: const Icon(
              Icons.person_outline,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _seniorAgeController,
                  label: 'Age',
                  hintText: 'e.g. 74',
                  keyboardType: TextInputType.number,
                  validator: Validators.validateAge,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CustomTextField(
                  controller: _seniorPhoneController,
                  label: 'Contact Number',
                  hintText: '10-digit phone',
                  keyboardType: TextInputType.phone,
                  validator: Validators.validatePhone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _addressController,
            label: 'Visit Address',
            hintText: 'Full home, hospital, or venue address',
            maxLines: 2,
            validator: (val) =>
                Validators.validateRequired(val, 'Visit address'),
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _emergencyController,
            label: 'Emergency Contact (Name & Phone)',
            hintText: 'e.g. Son - Vikram (98XXXXXXXX)',
            validator: (val) =>
                Validators.validateRequired(val, 'Emergency contact'),
            prefixIcon: const Icon(
              Icons.emergency_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _preferencesController,
            label: 'Special Assistance Preferences (Optional)',
            hintText:
                'Wheelchair assistance, preferred language, mobility pace...',
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _notesController,
            label: 'Additional Visit Notes (Optional)',
            hintText: 'Gate instructions, doctor department, etc.',
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildDateStep(Color headingColor, Color subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Visit Date',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          child: Column(
            children: [
              const Icon(
                Icons.calendar_month,
                color: AppColors.primary,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: headingColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.edit_calendar),
                label: const Text('Choose Another Date'),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [0, 1, 2, 3].map((offset) {
                  final d = DateTime.now().add(Duration(days: offset));
                  final label = offset == 0
                      ? 'Today'
                      : (offset == 1
                            ? 'Tomorrow'
                            : DateFormat('EEE, d MMM').format(d));
                  final isSelected =
                      _selectedDate.year == d.year &&
                      _selectedDate.month == d.month &&
                      _selectedDate.day == d.day;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: AppColors.secondary,
                    onSelected: (_) => setState(() => _selectedDate = d),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSlotStep(Color headingColor, Color subtitleColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Available Time Slot',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Popular Daytime Slots',
                style: TextStyle(
                  color: headingColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _timeSlots.map((slot) {
                  final selected =
                      _selectedTime.hour == slot.hour &&
                      _selectedTime.minute == slot.minute;
                  return ChoiceChip(
                    label: Text(slot.format(context)),
                    selected: selected,
                    selectedColor: AppColors.secondary,
                    backgroundColor: isDark ? AppColors.darkCard : AppColors.cream,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.darkText : headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _selectedTime = slot),
                  );
                }).toList(),
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Selected: ${_selectedTime.format(context)}',
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _pickCustomTime,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: const Text('Custom'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDurationStep(Color headingColor, Color subtitleColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Visit Duration',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How many hours is the companion needed?',
                style: TextStyle(
                  color: headingColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [1, 2, 3, 4, 5, 6, 8].map((hrs) {
                  final selected = _durationHours == hrs;
                  return ChoiceChip(
                    label: Text('$hrs ${hrs == 1 ? 'Hour' : 'Hours'}'),
                    selected: selected,
                    selectedColor: AppColors.secondary,
                    backgroundColor: isDark ? AppColors.darkCard : AppColors.cream,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.darkText : headingColor,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _durationHours = hrs),
                  );
                }).toList(),
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${DateFormat('h:mm a').format(_startDateTime)} – ${DateFormat('h:mm a').format(_endDateTime)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                  Text(
                    '₹${_estimatedTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompanionStep(
    AsyncValue<List<CompanionModel>> companionsAsync,
    Color headingColor,
    Color subtitleColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a Verified Companion',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose an available admin-verified companion, or let DNM Care assign the best match.',
          style: TextStyle(color: subtitleColor, fontSize: 15),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => setState(() => _selectedCompanion = null),
          borderRadius: BorderRadius.circular(24),
          child: SectionCard(
            backgroundColor: _selectedCompanion == null
                ? AppColors.lavenderTint
                : null,
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: AppColors.primary,
                  size: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assign Best Available Companion',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Admin matches the highest-rated verified companion in your area.',
                        style: TextStyle(color: subtitleColor, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Radio<String?>(
                  value: null,
                  // ignore: deprecated_member_use
                  groupValue: _selectedCompanion?.userId,
                  // ignore: deprecated_member_use
                  onChanged: (_) => setState(() => _selectedCompanion = null),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        companionsAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
          ),
          error: (e, _) => SectionCard(
            child: Text(
              'Could not load companions list ($e). You can still proceed with auto-assignment.',
              style: TextStyle(color: headingColor),
            ),
          ),
          data: (companions) {
            final available = companions.where((c) => c.available).toList();
            if (available.isEmpty) {
              return SectionCard(
                child: Text(
                  'No companions currently marked online. Proceed with "Assign Best Available Companion" and our team will confirm your match.',
                  style: TextStyle(color: headingColor),
                ),
              );
            }
            return Column(
              children: available.map((comp) {
                final selected = _selectedCompanion?.userId == comp.userId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => setState(() => _selectedCompanion = comp),
                    borderRadius: BorderRadius.circular(24),
                    child: SectionCard(
                      backgroundColor: selected
                          ? AppColors.lavenderTint
                          : null,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              comp.fullName.isNotEmpty
                                  ? comp.fullName[0].toUpperCase()
                                  : 'C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comp.fullName,
                                  style: TextStyle(
                                    color: headingColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '${comp.city ?? 'City TBD'} • ★ ${comp.ratingAvg.toStringAsFixed(1)} (${comp.ratingCount}) • ${comp.languages.join(', ')}',
                                  style: TextStyle(
                                    color: subtitleColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.push('/companions/${comp.userId}'),
                            child: const Text('Profile'),
                          ),
                          Radio<String?>(
                            value: comp.userId,
                            // ignore: deprecated_member_use
                            groupValue: _selectedCompanion?.userId,
                            // ignore: deprecated_member_use
                            onChanged: (_) =>
                                setState(() => _selectedCompanion = comp),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryStep(Color headingColor, Color subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking Summary',
          style: TextStyle(
            color: headingColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow('Service', _selectedService?.name ?? '', headingColor, subtitleColor),
              _SummaryRow(
                'Senior Citizen',
                '${_seniorNameController.text.trim()} (${_seniorAgeController.text.trim()} yrs)',
                headingColor,
                subtitleColor,
              ),
              _SummaryRow('Senior Contact', _seniorPhoneController.text.trim(), headingColor, subtitleColor),
              _SummaryRow(
                'Emergency Contact',
                _emergencyController.text.trim(),
                headingColor,
                subtitleColor,
              ),
              _SummaryRow('Address', _addressController.text.trim(), headingColor, subtitleColor),
              _SummaryRow(
                'Date',
                DateFormat('EEE, d MMM yyyy').format(_selectedDate),
                headingColor,
                subtitleColor,
              ),
              _SummaryRow(
                'Time & Duration',
                '${DateFormat('h:mm a').format(_startDateTime)} – ${DateFormat('h:mm a').format(_endDateTime)} ($_durationHours hrs)',
                headingColor,
                subtitleColor,
              ),
              _SummaryRow(
                'Companion',
                _selectedCompanion?.fullName ??
                    'Best Available (Admin Assigned)',
                headingColor,
                subtitleColor,
              ),
              if (_preferencesController.text.trim().isNotEmpty)
                _SummaryRow('Preferences', _preferencesController.text.trim(), headingColor, subtitleColor),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estimated Total',
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '₹${_estimatedTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkCard
                      : AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppStrings.nonClinicalNote,
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationCard(Color headingColor, Color subtitleColor) {
    return Center(
      child: SectionCard(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
              size: 72,
            ),
            const SizedBox(height: 20),
            Text(
              'Booking Requested Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: headingColor,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your visit request has been submitted to DNM Care. Our team will verify and confirm your companion match shortly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: subtitleColor, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'View My Bookings',
              icon: Icons.event_note,
              onPressed: () => context.go('/bookings'),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Return to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;
  final Color subtitleColor;

  const _SummaryRow(this.label, this.value, this.textColor, this.subtitleColor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: subtitleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
