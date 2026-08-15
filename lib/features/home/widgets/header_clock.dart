import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';

/// Modern header clock with date
class HeaderClock extends ConsumerStatefulWidget {
  const HeaderClock({super.key});

  @override
  ConsumerState<HeaderClock> createState() => _HeaderClockState();
}

class _HeaderClockState extends ConsumerState<HeaderClock> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeString = DateFormat('HH:mm').format(now);
    final dateString = DateFormat('EEE, d MMM').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeString,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 42,
            fontWeight: FontWeight.w300,
            letterSpacing: -1,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          dateString.toUpperCase(),
          style: TextStyle(
            color: AppColors.text.withValues(alpha: 0.35),
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }
}