import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/screens/profile_screen.dart';
import '../bloc/product_bloc.dart';
import '../widgets/product_tab_widget.dart';

// SCROLL ARCHITECTURE
//
// Single owner: NestedScrollView coordinates two phases —
//   1. Header collapse (SliverAppBar scrolls away)
//   2. List scroll (inner CustomScrollView takes over via NestedScrollController)
//
// RefreshIndicator wraps NestedScrollView body (not individual tabs) so
// pull-to-refresh works regardless of which tab is active.
//
// Horizontal swipe: TabBarView uses PageView internally. Flutter's gesture
// arena disambiguates — horizontal → PageView, vertical → NestedScrollView.
// No custom gesture code needed.
//
// Tab scroll preserved via AutomaticKeepAliveClientMixin (wantKeepAlive: true).
//
// Trade-offs:
//   - Header collapse offset is shared across all tabs (NestedScrollView design)
//   - wantKeepAlive keeps all tab subtrees in memory (negligible for 3 tabs)
//   - Category filtering is client-side (Fakestore has no server filter)

/// Tab definitions — adding a new tab is a one-line change here.
const _tabs = [
  _TabDef(label: 'All',         filter: null),
  _TabDef(label: 'Electronics', filter: 'electronics'),
  _TabDef(label: 'Jewelery',    filter: 'jewelery'),
];

class _TabDef {
  final String label;
  final String? filter;
  const _TabDef({required this.label, required this.filter});
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: const _HomeScaffold(),
    );
  }
}

class _HomeScaffold extends StatelessWidget {
  const _HomeScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: const Color(0xFFE2231A),
        onRefresh: _handleRefresh(context),
        child: NestedScrollView(
          floatHeaderSlivers: true,
          headerSliverBuilder: _buildHeader,
          body: TabBarView(
            children: _tabs
                .map((t) => ProductTab(
              key: PageStorageKey(t.label),
              filter: t.filter,
            ))
                .toList(),
          ),
        ),
      ),
    );
  }
  AsyncCallback _handleRefresh(BuildContext context) {
    return () async {
      final bloc = context.read<ProductBloc>();
      bloc.add(const ProductEvent.refresh());
      await bloc.stream.firstWhere((s) => s.maybeWhen(
        loaded: (_) => true,
        refreshError: (_, __) => true,
        orElse: () => false,
      ));
    };
  }

  List<Widget> _buildHeader(BuildContext context, bool innerBoxIsScrolled) {
    return [
      // Collapsible banner + search bar
      SliverAppBar(
        expandedHeight: 140,
        floating: true,
        pinned: true,
        snap: false,
        backgroundColor: const Color(0xFFE2231A),
        foregroundColor: Colors.white,
        title: innerBoxIsScrolled
            ? const Text('Daraz', style: TextStyle(fontWeight: FontWeight.bold))
            : null,
        actions: const [_ProfileAvatar()],
        flexibleSpace: const FlexibleSpaceBar(
          collapseMode: CollapseMode.pin,
          background: _BannerContent(),
        ),
      ),

      // Sticky tab bar
      // pinned: true → stays visible once the AppBar scrolls away
      SliverPersistentHeader(
        pinned: true,
        delegate: _StickyTabBarDelegate(
          TabBar(
            labelColor: const Color(0xFFE2231A),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFFE2231A),
            indicatorWeight: 2.5,
            tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
          ),
        ),
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _StickyTabBarDelegate
//
// minExtent == maxExtent → fixed height, never shrinks.
// shouldRebuild returns false because the TabBar instance never changes.
// ─────────────────────────────────────────────────────────────────────────────
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  const _StickyTabBarDelegate(this._tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  bool shouldRebuild(_StickyTabBarDelegate old) => false;
}

// Banner widgets
class _BannerContent extends StatelessWidget {
  const _BannerContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE2231A), Color(0xFFFF6B35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final name = state.maybeWhen(
                authenticated: (u) => u.firstName,
                orElse: () => '',
              );
              return Text(
                name.isNotEmpty ? 'Hi, $name 👋' : 'Welcome to Daraz',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          _SearchBar(),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, color: Colors.grey.shade500, size: 20),
          const SizedBox(width: 8),
          Text(
            'Search products...',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.maybeWhen(
          authenticated: (u) => u,
          orElse: () => null,
        );
        return GestureDetector(
          onTap: () => _openProfile(context),
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: Text(
                _initial(user),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _initial(UserModel? user) {
    if (user == null) return '?';
    if (user.firstName.isNotEmpty) return user.firstName[0].toUpperCase();
    return user.username.isNotEmpty ? user.username[0].toUpperCase() : '?';
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }
}