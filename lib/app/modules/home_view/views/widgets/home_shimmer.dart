import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Full-page shimmer shown while all home futures are loading.
class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  static const Color _base = Color(0xFFE0E0E0);
  static const Color _highlight = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _base,
      highlightColor: _highlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              height: 48,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            ),
            BannerShimmer(),
            _CategoryRowShimmer(),
            _BusinessUsersShimmer(),
            _ProductsShimmer(),
          ],
        ),
      ),
    );
  }
}

// ── Banner ────────────────────────────────────────────────────────────────────
class BannerShimmer extends StatelessWidget {
  const BannerShimmer({super.key});

  static const Color _base = Color(0xFFE0E0E0);
  static const Color _highlight = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _base,
      highlightColor: _highlight,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        height: 190,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

// ── Category row ─────────────────────────────────────────────────────────────
class _CategoryRowShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
          child: Container(width: 160, height: 20, decoration: _pill()),
        ),
        const SizedBox(height: 118, child: CategoryShimmer()),
      ],
    );
  }
}

/// Standalone shimmer for the category pills row – used inside BusinessCategoryView.
class CategoryShimmer extends StatelessWidget {
  const CategoryShimmer({super.key});

  static const Color _base = Color(0xFFE0E0E0);
  static const Color _highlight = Color(0xFFF5F5F5);

  // varying text-bar widths to mimic real labels
  static const List<double> _textWidths = [60, 80, 55, 90, 70, 65];

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _base,
      highlightColor: _highlight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: _textWidths.length,
        itemBuilder: (_, i) => SizedBox(
          width: 84,
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Container(
                width: _textWidths[i] * 0.7,
                height: 10,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Business users carousel ───────────────────────────────────────────────────
class BusinessUsersShimmer extends StatelessWidget {
  const BusinessUsersShimmer({super.key});

  static const Color _base = Color(0xFFE0E0E0);
  static const Color _highlight = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _base,
      highlightColor: _highlight,
      child: _BusinessUsersShimmer(),
    );
  }
}

class _BusinessUsersShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const double height = 224;
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // section title placeholder
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(width: 180, height: 18, decoration: _pill()),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => Container(
                width: 168,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Products grid ─────────────────────────────────────────────────────────────
class _ProductsShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(2, (_) => _productSection()),
      ),
    );
  }

  Widget _productSection() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // section title
          Container(width: 120, height: 18, decoration: _pill()),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              2,
              (i) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i == 0 ? 8 : 0),
                  height: i == 0 ? 230 : 200,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

BoxDecoration _pill() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
    );
