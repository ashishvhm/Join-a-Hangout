import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/hangout_providers.dart';
import '../widgets/create_hangout_sheet.dart';
import '../widgets/hangout_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hangoutsAsync = ref.watch(hangoutsProvider);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.bolt, color: AppTheme.lime),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'PRAiGO',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                            letterSpacing: 1.1,
                            color: AppTheme.ink,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 15, color: AppTheme.green),
                              SizedBox(width: 4),
                              Text('Your campus', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Good things happen\nwhen you show up.',
                      style: TextStyle(
                        fontSize: 31,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.1,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Find your people. Make a plan. Keep it spontaneous.',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Text('Happening soon', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text(DateFormat('EEE, d MMM').format(now),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            hangoutsAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Could not load hangouts: $error'),
                  ),
                ),
              ),
              data: (items) {
                final upcoming = items
                    .where((item) => item.startsAt.isAfter(now.subtract(const Duration(minutes: 5))))
                    .where((item) => item.startsAt.isBefore(now.add(const Duration(hours: 6))))
                    .toList();
                if (upcoming.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('No hangouts yet. Start one with your people!')),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                  sliver: SliverList.separated(
                    itemCount: upcoming.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => HangoutCard(hangout: upcoming[index]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const CreateHangoutSheet(),
        ),
        backgroundColor: AppTheme.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Start a hangout', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
