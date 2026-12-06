import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/remote/prayer_api.dart';
import '../../../providers/prayer_provider.dart';
import '../../../theme/colors.dart';

/// كارت مواقيت الصلاة: GPS + API + كاش في الـ DB.
class PrayerCard extends StatefulWidget {
  const PrayerCard({super.key});

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<PrayerCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PrayerProvider>();
      if (provider.times == null && !provider.loading) {
        provider.load();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PrayerProvider>(
      builder: (context, provider, _) {
        final times = provider.times;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage("assets/images/ic_sebha.png"),
              opacity: 0.05,
              fit: BoxFit.cover,
            ),
          ),
          child: times == null
              ? _buildLoading(provider)
              : _buildTimes(provider, times),
        );
      },
    );
  }

  Widget _buildLoading(PrayerProvider provider) {
    return Column(
      children: [
        const SizedBox(height: 8),
        if (provider.loading)
          const CircularProgressIndicator(color: AppColors.black)
        else
          const Icon(Icons.location_off, color: AppColors.black, size: 32),
        const SizedBox(height: 12),
        Text(
          provider.error ?? 'بجيب مواقيت الصلاة...',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => provider.load(forceRefresh: true),
          icon: const Icon(Icons.refresh, color: AppColors.black, size: 18),
          label: const Text(
            'تحديث',
            style: TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimes(PrayerProvider provider, PrayerTimes times) {
    return Column(
      children: [
        // Expanded + FittedBox عشان التواريخ ما تعملش overflow على الشاشات الضيقة.
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  times.gregorianDate,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Pray Time',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: AppColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  times.hijriReadable,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          times.weekdayAr,
          style: const TextStyle(
            color: AppColors.black,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final name in PrayerTimes.names) ...[
                _buildPrayerTime(
                  PrayerProvider.arabicName(name),
                  formatTime(times.timeOf(name)),
                ),
                const SizedBox(width: 10),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'الجاية: ${provider.nextPrayerLabel()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.refresh, color: AppColors.black, size: 18),
              onPressed: () => provider.load(forceRefresh: true),
            ),
          ],
        ),
        if (provider.locationApproximate)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.location_off, color: AppColors.black, size: 14),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'الموقع تقريبي (الجيزة) - المواقيت محسوبة على إحداثيات الجيزة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (provider.qiblaBearing != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'القبلة: ${provider.qiblaBearing!.round()}° من الشمال',
              style: const TextStyle(
                color: AppColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPrayerTime(String name, String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// 05:06 -> 5:06 AM
  static String formatTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    var hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];
    final suffix = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $suffix';
  }
}
