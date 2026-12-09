import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:swap_me/core/theming/app_colors.dart';

/// Shimmer placeholder rows shown while a list loads from Firestore.
///
/// One shared skeleton for ads, favorites and notifications so every
/// loading state looks like the list it stands in for.
class AppShimmerList extends StatelessWidget {
  const AppShimmerList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: colors.border,
        highlightColor: colors.background,
        child: Container(
          height: 96,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 14,
                      width: 140,
                      color: colors.background,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      width: 90,
                      color: colors.background,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
