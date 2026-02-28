import 'package:flutter/material.dart';

class ProductSkeletonList extends StatelessWidget {
  final int itemCount;
  const ProductSkeletonList({super.key, this.itemCount = 8});

  @override
  Widget build(BuildContext context) {
    // Uses SliverList so it integrates with the CustomScrollView in ProductTab
    // without requiring shrinkWrap or NeverScrollableScrollPhysics.
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (_, _) => const _SkeletonTile(),
        childCount: itemCount,
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          _box(60, 60, radius: 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _box(double.infinity, 12),
                const SizedBox(height: 6),
                _box(100, 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(double w, double h, {double radius = 4}) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}