import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/data/booking_model.dart';
import '../booking/data/service_model.dart';
import 'providers/admin_provider.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  int _currentTab = 0;

  Future<void> _refreshAll() async {
    ref.invalidate(adminMetricsProvider);
    ref.invalidate(adminBookingsProvider);
    ref.invalidate(adminCompanionsProvider);
    ref.invalidate(adminServicesProvider);
    ref.invalidate(adminUsersProvider);
    ref.invalidate(adminReviewsProvider);
    ref.invalidate(adminComplaintsProvider);
    ref.invalidate(adminAuditLogsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      'Overview',
      'Bookings',
      'Companions',
      'Users',
      'Services',
      'Reviews',
      'Complaints',
      'Activity',
    ];

    return AppScaffold(
      bannerText: 'Admin Control Console • Mitra Care Management',
      headerAction: IconButton(
        icon: const Icon(Icons.refresh, color: AppColors.darkText),
        tooltip: 'Refresh all admin data',
        onPressed: _refreshAll,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const StatusChip(status: 'admin'),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage users, companion verifications, bookings, services, reviews, complaints, and platform logs.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.all(4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(tabs.length, (index) {
                  final isSelected = _currentTab == index;
                  return GestureDetector(
                    onTap: () => setState(() => _currentTab = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.darkText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (_currentTab == 0)
            _AdminOverviewTab()
          else if (_currentTab == 1)
            _AdminBookingsTab(onRefresh: _refreshAll)
          else if (_currentTab == 2)
            _AdminCompanionsTab(onRefresh: _refreshAll)
          else if (_currentTab == 3)
            _AdminUsersTab(onRefresh: _refreshAll)
          else if (_currentTab == 4)
            _AdminServicesTab(onRefresh: _refreshAll)
          else if (_currentTab == 5)
            _AdminReviewsTab(onRefresh: _refreshAll)
          else if (_currentTab == 6)
            _AdminComplaintsTab(onRefresh: _refreshAll)
          else
            _AdminActivityTab(),
        ],
      ),
    );
  }
}

class _AdminOverviewTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(adminMetricsProvider);

    return metricsAsync.when(
      loading: () => const SizedBox(
        height: 260,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      ),
      error: (e, _) => SectionCard(child: Text('Error loading metrics: $e')),
      data: (m) {
        final cards = [
          (
            'Total Users',
            m['total_users'] ?? 0,
            Icons.groups,
            AppColors.primary,
          ),
          (
            'Families',
            m['total_families'] ?? 0,
            Icons.family_restroom,
            AppColors.primary,
          ),
          (
            'Total Companions',
            m['total_companions'] ?? 0,
            Icons.volunteer_activism,
            AppColors.primary,
          ),
          (
            'Pending Verifications',
            m['pending_companions'] ?? 0,
            Icons.hourglass_top,
            AppColors.secondary,
          ),
          (
            'Approved Companions',
            m['approved_companions'] ?? 0,
            Icons.verified_user,
            AppColors.success,
          ),
          (
            'Total Bookings',
            m['total_bookings'] ?? 0,
            Icons.event_note,
            AppColors.primary,
          ),
          (
            'Active Bookings',
            m['active_bookings'] ?? 0,
            Icons.pending_actions,
            AppColors.secondary,
          ),
          (
            'Completed Bookings',
            m['completed_bookings'] ?? 0,
            Icons.check_circle,
            AppColors.success,
          ),
          (
            'Cancelled Bookings',
            m['cancelled_bookings'] ?? 0,
            Icons.cancel,
            AppColors.error,
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 800
                ? 3
                : (constraints.maxWidth >= 500 ? 2 : 1);
            const spacing = 14.0;
            final width = (constraints.maxWidth - spacing * (cols - 1)) / cols;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: cards.map((item) {
                return SizedBox(
                  width: width,
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(item.$3, color: item.$4, size: 28),
                            Text(
                              item.$2.toString(),
                              style: TextStyle(
                                color: item.$4,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.$1,
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }
}

class _AdminBookingsTab extends ConsumerStatefulWidget {
  final Future<void> Function() onRefresh;
  const _AdminBookingsTab({required this.onRefresh});

  @override
  ConsumerState<_AdminBookingsTab> createState() => _AdminBookingsTabState();
}

class _AdminBookingsTabState extends ConsumerState<_AdminBookingsTab> {
  String _filterStatus = 'all';

  Future<void> _showAssignDialog(BookingModel booking) async {
    final approvedCompanions = await ref.read(
      adminApprovedCompanionsProvider.future,
    );
    if (!mounted) return;

    if (approvedCompanions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No approved companions available for assignment.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    String? selectedId = approvedCompanions.first['user_id'] as String?;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Assign Verified Companion',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: DropdownButtonFormField<String>(
            initialValue: selectedId,
            dropdownColor: Colors.white,
            items: approvedCompanions.map((comp) {
              final profile = comp['profile'] as Map? ?? {};
              final name = profile['full_name'] as String? ?? 'Companion';
              return DropdownMenuItem<String>(
                value: comp['user_id'] as String,
                child: Text('$name (★ ${comp['rating_avg'] ?? 0})'),
              );
            }).toList(),
            onChanged: (val) => setDialogState(() => selectedId = val),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.cream),
              ),
            ),
            ElevatedButton(
              onPressed: selectedId == null
                  ? null
                  : () async {
                      try {
                        await ref
                            .read(adminServiceProvider)
                            .adminAssignCompanion(booking.id, selectedId!);
                        widget.onRefresh();
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showStatusDialog(BookingModel booking) async {
    String selectedStatus = booking.status;
    const statuses = [
      'requested',
      'confirmed',
      'assigned',
      'in_progress',
      'completed',
      'cancelled',
    ];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Update Booking Status',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: DropdownButtonFormField<String>(
            initialValue: selectedStatus,
            dropdownColor: Colors.white,
            items: statuses
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text(s.toUpperCase().replaceAll('_', ' ')),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setDialogState(() => selectedStatus = v);
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.cream),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(adminServiceProvider)
                    .adminSetBookingStatus(booking.id, selectedStatus);
                widget.onRefresh();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMarkPaidDialog(BookingModel booking) async {
    final methodController = TextEditingController(text: 'UPI / Demo');
    final refController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Mark Booking Paid',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: methodController,
              label: 'Payment Method',
              hintText: 'UPI / Card',
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: refController,
              label: 'Reference (Optional)',
              hintText: 'Transaction reference',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(adminServiceProvider)
                  .adminMarkPaid(
                    booking.id,
                    methodController.text,
                    refController.text,
                  );
              widget.onRefresh();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Paid'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(adminBookingsProvider);

    return bookingsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (bookings) {
        final filtered = _filterStatus == 'all'
            ? bookings
            : bookings.where((b) => b.status == _filterStatus).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    [
                      'all',
                      'requested',
                      'confirmed',
                      'assigned',
                      'in_progress',
                      'completed',
                      'cancelled',
                    ].map((st) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(st.toUpperCase().replaceAll('_', ' ')),
                          selected: _filterStatus == st,
                          selectedColor: AppColors.secondary,
                          backgroundColor: AppColors.cream,
                          onSelected: (_) => setState(() => _filterStatus = st),
                        ),
                      );
                    }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              const SectionCard(child: Text('No bookings match this filter.'))
            else
              ...filtered.map((b) {
                final dateStr = DateFormat('d MMM yyyy, h:mm a')
                    .format(b.startTime);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${b.service} (${b.displayCode})',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            StatusChip(status: b.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Date: $dateStr',
                          style: const TextStyle(color: AppColors.greyText),
                        ),
                        if (b.familyProfile?['full_name'] != null)
                          Text('Family: ${b.familyProfile!['full_name']}'),
                        if (b.companionProfile?['full_name'] != null)
                          Text(
                            'Companion: ${b.companionProfile!['full_name']}',
                          ),
                        const Divider(height: 20),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Text(
                              '₹${b.totalAmount?.toStringAsFixed(0) ?? 0} (${b.paymentStatus.toUpperCase()})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _showAssignDialog(b),
                                  child: const Text('Assign'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _showStatusDialog(b),
                                  child: const Text('Status'),
                                ),
                                if (b.paymentStatus != 'paid')
                                  ElevatedButton(
                                    onPressed: () => _showMarkPaidDialog(b),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 42),
                                    ),
                                    child: const Text('Mark Paid'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _AdminCompanionsTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;
  const _AdminCompanionsTab({required this.onRefresh});

  Future<void> _viewDocs(
    BuildContext context,
    WidgetRef ref,
    String companionId,
    String name,
  ) async {
    final docs = await ref
        .read(adminServiceProvider)
        .fetchCompanionDocuments(companionId);
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Documents: $name',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 400,
          height: 280,
          child: docs.isEmpty
              ? const Center(
                  child: Text(
                    'No verification documents uploaded.',
                    style: TextStyle(color: AppColors.cream),
                  ),
                )
              : ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, idx) {
                    final doc = docs[idx];
                    final signedUrl = doc['signed_url'] as String?;
                    return ListTile(
                      title: Text(
                        (doc['doc_type'] as String? ?? 'doc')
                            .toUpperCase()
                            .replaceAll('_', ' '),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        doc['status'] as String? ?? 'submitted',
                        style: const TextStyle(color: AppColors.cream),
                      ),
                      trailing: signedUrl != null
                          ? IconButton(
                              icon: const Icon(
                                Icons.open_in_new,
                                color: AppColors.secondary,
                              ),
                              onPressed: () => launchUrl(
                                Uri.parse(signedUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                            )
                          : const Text(
                              'Unavailable',
                              style: TextStyle(color: AppColors.error),
                            ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compsAsync = ref.watch(adminCompanionsProvider);

    return compsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (companions) {
        if (companions.isEmpty) {
          return const SectionCard(
            child: Text('No companions registered yet.'),
          );
        }
        return Column(
          children: companions.map((c) {
            final profile = c['profile'] as Map? ?? {};
            final name = profile['full_name'] as String? ?? 'Companion';
            final status = c['verification_status'] as String? ?? 'pending';
            final companionId = c['user_id'] as String;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusChip(status: status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'City: ${c['city'] ?? 'N/A'} • Languages: ${(c['languages'] as List?)?.join(', ') ?? 'N/A'}',
                      style: const TextStyle(color: AppColors.greyText),
                    ),
                    const Divider(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () =>
                              _viewDocs(context, ref, companionId, name),
                          icon: const Icon(Icons.folder_shared, size: 16),
                          label: const Text('Review Docs'),
                        ),
                        if (status != 'approved')
                          ElevatedButton(
                            onPressed: () async {
                              await ref
                                  .read(adminServiceProvider)
                                  .adminSetCompanionStatus(
                                    companionId,
                                    'approved',
                                  );
                              onRefresh();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 42),
                            ),
                            child: const Text('Approve'),
                          ),
                        if (status != 'rejected')
                          ElevatedButton(
                            onPressed: () async {
                              await ref
                                  .read(adminServiceProvider)
                                  .adminSetCompanionStatus(
                                    companionId,
                                    'rejected',
                                  );
                              onRefresh();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 42),
                            ),
                            child: const Text('Reject'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _AdminUsersTab extends ConsumerStatefulWidget {
  final Future<void> Function() onRefresh;
  const _AdminUsersTab({required this.onRefresh});

  @override
  ConsumerState<_AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends ConsumerState<_AdminUsersTab> {
  String _roleFilter = 'all';

  Future<void> _sendNotificationDialog(String userId, String name) async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Notify $name',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: titleController,
              label: 'Title',
              hintText: 'Account update',
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: bodyController,
              label: 'Message',
              hintText: 'Write message...',
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(adminServiceProvider)
                  .adminSendNotification(
                    userId: userId,
                    title: titleController.text,
                    body: bodyController.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(adminUsersProvider);

    return usersAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (users) {
        final filtered = _roleFilter == 'all'
            ? users
            : users.where((u) => u['role'] == _roleFilter).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['all', 'family', 'companion', 'admin'].map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r.toUpperCase()),
                      selected: _roleFilter == r,
                      selectedColor: AppColors.secondary,
                      backgroundColor: AppColors.cream,
                      onSelected: (_) => setState(() => _roleFilter = r),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            ...filtered.map((u) {
              final id = u['id'] as String;
              final name = u['full_name'] as String? ?? 'Unnamed User';
              final role = u['role'] as String? ?? 'family';
              final phone = u['phone'] as String? ?? 'No phone';
              final suspended = u['is_suspended'] as bool? ?? false;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Phone: $phone',
                                  style: const TextStyle(
                                    color: AppColors.greyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            children: [
                              if (suspended)
                                const StatusChip(status: 'suspended'),
                              StatusChip(status: role),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _sendNotificationDialog(id, name),
                            icon: const Icon(
                              Icons.notifications_none,
                              size: 16,
                            ),
                            label: const Text('Notify'),
                          ),
                          if (role != 'admin')
                            OutlinedButton(
                              onPressed: () async {
                                await ref
                                    .read(adminServiceProvider)
                                    .adminToggleUserSuspension(id, !suspended);
                                widget.onRefresh();
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: suspended
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                              child: Text(suspended ? 'Reactivate' : 'Suspend'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _AdminServicesTab extends ConsumerStatefulWidget {
  final Future<void> Function() onRefresh;
  const _AdminServicesTab({required this.onRefresh});

  @override
  ConsumerState<_AdminServicesTab> createState() => _AdminServicesTabState();
}

class _AdminServicesTabState extends ConsumerState<_AdminServicesTab> {
  Future<void> _showEditServiceDialog(ServiceModel service) async {
    final priceController = TextEditingController(
      text: service.pricePerHour.toString(),
    );
    bool activeFlag = service.active;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Edit: ${service.name}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: priceController,
                label: 'Price per Hour (₹)',
                hintText: '350',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text(
                  'Active',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                value: activeFlag,
                activeThumbColor: AppColors.secondary,
                onChanged: (val) => setDialogState(() => activeFlag = val),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.cream),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final price =
                    double.tryParse(priceController.text) ??
                    service.pricePerHour;
                await ref
                    .read(adminServiceProvider)
                    .adminUpdateService(service.id, price, activeFlag);
                widget.onRefresh();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(adminServicesProvider);

    return servicesAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (services) {
        return Column(
          children: services.map((s) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '₹${s.pricePerHour.toStringAsFixed(0)} / hour',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(status: s.active ? 'active' : 'inactive'),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => _showEditServiceDialog(s),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _AdminReviewsTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;
  const _AdminReviewsTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(adminReviewsProvider);
    return reviewsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (reviews) {
        if (reviews.isEmpty) {
          return const SectionCard(child: Text('No reviews submitted yet.'));
        }
        return Column(
          children: reviews.map((r) {
            final hidden = r['is_hidden'] as bool? ?? false;
            final familyName =
                (r['family_profile'] as Map?)?['full_name'] ?? 'Family';
            final compName =
                (r['companion_profile'] as Map?)?['full_name'] ?? 'Companion';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$familyName → $compName (★ ${r['rating']})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        StatusChip(status: hidden ? 'inactive' : 'active'),
                      ],
                    ),
                    if (r['comment'] != null) ...[
                      const SizedBox(height: 6),
                      Text(r['comment'].toString()),
                    ],
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(adminServiceProvider)
                            .adminModerateReview(r['id'] as String, !hidden);
                        onRefresh();
                      },
                      child: Text(hidden ? 'Restore Review' : 'Hide Review'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _AdminComplaintsTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;
  const _AdminComplaintsTab({required this.onRefresh});

  Future<void> _resolveDialog(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> c,
  ) async {
    String status = c['status'] as String? ?? 'open';
    final notesCtrl = TextEditingController(
      text: c['admin_notes'] as String? ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Update Complaint',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: status,
                dropdownColor: Colors.white,
                items: ['open', 'in_review', 'resolved', 'dismissed']
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.toUpperCase().replaceAll('_', ' ')),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => status = v);
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: notesCtrl,
                label: 'Admin Notes',
                hintText: 'Resolution notes...',
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.cream),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(adminServiceProvider)
                    .adminUpdateComplaint(
                      complaintId: c['id'] as String,
                      status: status,
                      adminNotes: notesCtrl.text,
                    );
                onRefresh();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaintsAsync = ref.watch(adminComplaintsProvider);
    return complaintsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (complaints) {
        if (complaints.isEmpty) {
          return const SectionCard(child: Text('No support complaints filed.'));
        }
        return Column(
          children: complaints.map((c) {
            final reporter =
                (c['reporter'] as Map?)?['full_name'] as String? ?? 'User';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            c['subject'] as String? ?? 'Ticket',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatusChip(status: c['status'] as String? ?? 'open'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From: $reporter',
                      style: const TextStyle(color: AppColors.greyText),
                    ),
                    const SizedBox(height: 8),
                    Text(c['description'] as String? ?? ''),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => _resolveDialog(context, ref, c),
                      child: const Text('Manage Ticket'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _AdminActivityTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(adminAuditLogsProvider);
    return logsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
      error: (e, _) => SectionCard(child: Text('Error: $e')),
      data: (logs) {
        if (logs.isEmpty) {
          return const SectionCard(
            child: Text('No platform activity logged yet.'),
          );
        }
        return Column(
          children: logs.map((log) {
            final ts = log['created_at'] != null
                ? DateFormat('d MMM, h:mm a')
                      .format(DateTime.parse(log['created_at']).toLocal())
                : '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${log['action']} • ${log['entity']} (${log['entity_id'] ?? '-'})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      ts,
                      style: const TextStyle(
                        color: AppColors.greyText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
