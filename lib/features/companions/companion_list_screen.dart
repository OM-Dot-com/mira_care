import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import 'data/companion_model.dart';
import 'providers/companion_provider.dart';

class CompanionListScreen extends ConsumerStatefulWidget {
  const CompanionListScreen({super.key});

  @override
  ConsumerState<CompanionListScreen> createState() =>
      _CompanionListScreenState();
}

class _CompanionListScreenState extends ConsumerState<CompanionListScreen> {
  String _searchQuery = '';
  String _selectedCity = 'All';

  @override
  Widget build(BuildContext context) {
    final companionsAsync = ref.watch(approvedCompanionsProvider);

    return AppScaffold(
      bannerText: 'Verified Companions • Mitra Care Directory',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verified Companions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Only admin-verified companions appear here. Inspect profiles, experience, languages, and family ratings before booking.',
            style: TextStyle(color: AppColors.cream, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 20),

          // Search bar
          TextField(
            onChanged: (val) =>
                setState(() => _searchQuery = val.trim().toLowerCase()),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Search by name, language, skill, or city...',
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(32),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),

          companionsAsync.when(
            loading: () => const SizedBox(
              height: 260,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              ),
            ),
            error: (err, _) => SectionCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 44,
                  ),
                  const SizedBox(height: 12),
                  Text('Failed to load companions: $err'),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(approvedCompanionsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (companions) {
              final cities = <String>{'All'};
              for (final c in companions) {
                if (c.city != null && c.city!.trim().isNotEmpty) {
                  cities.add(c.city!.trim());
                }
              }

              final filtered = companions.where((c) {
                if (_selectedCity != 'All' &&
                    (c.city?.trim() ?? '') != _selectedCity) {
                  return false;
                }
                if (_searchQuery.isEmpty) return true;
                final haystack = [
                  c.fullName,
                  c.city ?? '',
                  c.bio ?? '',
                  ...c.languages,
                  ...c.skills,
                  ...c.serviceCategories,
                ].join(' ').toLowerCase();
                return haystack.contains(_searchQuery);
              }).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (cities.length > 1) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: cities.map((city) {
                          final selected = _selectedCity == city;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(city),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCity = city),
                              selectedColor: AppColors.secondary,
                              backgroundColor: AppColors.cream,
                              labelStyle: const TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (filtered.isEmpty)
                    SectionCard(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.people_outline,
                            size: 56,
                            color: AppColors.greyText,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No verified companions match your search',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Try clearing your search filter or submit a booking request so our team can assign an available companion.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.greyText),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.go('/book'),
                            child: const Text('Book a Companion'),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 760 ? 2 : 1;
                        const spacing = 16.0;
                        final width =
                            (constraints.maxWidth - spacing * (cols - 1)) /
                            cols;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: filtered.map((comp) {
                            return SizedBox(
                              width: width,
                              child: _CompanionCard(companion: comp),
                            );
                          }).toList(),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CompanionCard extends StatelessWidget {
  final CompanionModel companion;

  const _CompanionCard({required this.companion});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                backgroundImage:
                    companion.avatarUrl != null &&
                        companion.avatarUrl!.isNotEmpty
                    ? NetworkImage(companion.avatarUrl!)
                    : null,
                child:
                    companion.avatarUrl == null || companion.avatarUrl!.isEmpty
                    ? Text(
                        companion.fullName.isNotEmpty
                            ? companion.fullName[0].toUpperCase()
                            : 'C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            companion.fullName,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.verified,
                          color: AppColors.success,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${companion.city ?? 'Service area TBD'} • ${companion.experienceYears} yrs exp',
                      style: const TextStyle(
                        color: AppColors.greyText,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: AppColors.secondary, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${companion.ratingAvg.toStringAsFixed(1)} (${companion.ratingCount} reviews)',
                    style: const TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '• ${companion.completedVisitsCount} visits',
                style: const TextStyle(
                  color: AppColors.greyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (companion.bio != null && companion.bio!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              companion.bio!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.darkText,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          if (companion.languages.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Languages: ${companion.languages.join(', ')}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push('/companions/${companion.userId}'),
                  child: const Text('View Profile'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: companion.available
                      ? () =>
                            context.go('/book?companionId=${companion.userId}')
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(companion.available ? 'Book' : 'Unavailable'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
