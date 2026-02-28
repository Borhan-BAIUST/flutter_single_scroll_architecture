import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_bloc.dart';
import '../../data/models/product_model.dart';
import '../widgets/product_card.dart';
import '../widgets/product_skeleton.dart';

// SCROLL ARCHITECTURE — ProductTab
//
// Uses CustomScrollView + SliverList (not shrinkWrap ListView).
//   - shrinkWrap: true measures the full list height every build — O(n)
//   - SliverList is lazy, only builds visible items — O(visible)
//
// CustomScrollView(primary: true) connects to NestedScrollView's
// NestedScrollController automatically — no conflicts, no custom physics.
//
// AutomaticKeepAliveClientMixin preserves scroll offset on tab switch.


class ProductTab extends StatefulWidget {
  final String? filter;

  const ProductTab({super.key, this.filter});

  @override
  State<ProductTab> createState() => _ProductTabState();
}

class _ProductTabState extends State<ProductTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Product> _applyFilter(List<Product> all) {
    if (widget.filter == null) return all;
    return all.where((p) => p.category == widget.filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin

    return BlocConsumer<ProductBloc, ProductState>(
      listenWhen: (_, current) => current.maybeWhen(
        refreshError: (_, _) => true,
        orElse: () => false,
      ),
      listener: (context, state) {
        state.maybeWhen(
          refreshError: (_, message) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.red.shade700,
                  duration: const Duration(seconds: 3),
                ),
              );
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        return state.when(
          initial: () => _buildEmpty(),
          loading: () => _buildLoading(),
          error: (msg) => _buildError(context, msg),
          loaded: (products) => _buildList(_applyFilter(products)),
          // refreshError: list is still available — show it, snackbar handles error msg
          refreshError: (products, _) => _buildList(_applyFilter(products)),
        );
      },
    );
  }

  Widget _buildLoading() {
    return const CustomScrollView(
      slivers: [ProductSkeletonList()],
    );
  }

  Widget _buildList(List<Product> products) {
    if (products.isEmpty) {
      return _buildEmpty(message: 'No products in this category.');
    }

    return CustomScrollView(
      // PRIMARY = true, this is the primary scroll view in the slot, so it participates in NestedScrollView's coordination chain.
      primary: true,
      slivers: [
        // ── SliverList (replaces shrinkWrap ListView) ──────────────────
        // Lazy: only builds items near the viewport.
        // No O(n) full-height measurement on every build.
        SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              if (index.isOdd) {
                return const Divider(height: 1, indent: 72);
              }
              final productIndex = index ~/ 2;
              return ProductCard(product: products[productIndex]);
            },
            childCount: (products.length * 2) - 1,
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 16),
        ),
      ],
    );
  }

  Widget _buildEmpty({String message = ''}) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          child: Center(
            child: message.isEmpty
                ? const SizedBox.shrink()
                : Text(message, style: const TextStyle(color: Colors.grey)),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  onPressed: () =>
                      context.read<ProductBloc>().add(const ProductEvent.load()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}