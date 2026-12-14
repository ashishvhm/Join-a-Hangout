import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/hangout.dart';
import '../providers/hangout_providers.dart';

class HangoutCard extends ConsumerWidget {
  const HangoutCard({required this.hangout, super.key});

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final joined = hangout.hasJoined('local-user');
    final full = hangout.isFull;
    final time = DateFormat('h:mm a').format(hangout.startsAt);
    final dateLabel = DateUtils.isSameDay(hangout.startsAt, DateTime.now())
        ? 'TODAY'
        : DateFormat('EEE').format(hangout.startsAt).toUpperCase();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9ECE5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.025), blurRadius: 16, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$dateLabel · $time',
                    style: const TextStyle(color: AppTheme.green, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
              const Spacer(),
              Text(full ? 'FULL' : '${hangout.spotsLeft} SPOTS LEFT',
                  style: TextStyle(
                    color: full ? Colors.red.shade700 : AppTheme.green,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          Text(hangout.title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink)),
          const SizedBox(height: 7),
          Row(
            children: [
              Icon(Icons.place_outlined, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 5),
              Expanded(
                child: Text(hangout.place,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _AvatarStack(count: hangout.attendeeIds.length),
              const SizedBox(width: 8),
              Text('${hangout.attendeeIds.length}/${hangout.capacity} going',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
              const Spacer(),
              SizedBox(
                height: 38,
                child: joined
                    ? OutlinedButton(
                        onPressed: () => _leave(context, ref),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.green,
                          side: const BorderSide(color: AppTheme.green),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                        ),
                        child: const Text('Going ✓'),
                      )
                    : FilledButton(
                        onPressed: full ? null : () => _join(context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.green,
                          disabledBackgroundColor: Colors.grey.shade300,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                        ),
                        child: Text(full ? 'Full' : 'Join'),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _join(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(hangoutsProvider.notifier).join(hangout.id);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    await ref.read(hangoutsProvider.notifier).leave(hangout.id);
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.count});
  final int count;

  static const colors = [
    Color(0xFFD8F36A),
    Color(0xFFF5C6A5),
    Color(0xFFB9D8CF),
    Color(0xFFD9C7EF),
  ];

  @override
  Widget build(BuildContext context) {
    final shown = count.clamp(0, 3);
    return SizedBox(
      width: shown == 0 ? 8 : 18.0 + (shown - 1) * 15,
      height: 25,
      child: Stack(
        children: List.generate(shown, (index) {
          return Positioned(
            left: index * 14,
            child: Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                color: colors[index % colors.length],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person, size: 13, color: AppTheme.ink),
            ),
          );
        }),
      ),
    );
  }
}
