import 'dart:async';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/barber_profile/presentation/screens/barber_profile_screen.dart';
import 'package:barberpro/features/home_client/presentation/providers/home_provider.dart';
import 'package:barberpro/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:barberpro/features/salon/presentation/screens/salon_details_screen.dart';
import 'package:barberpro/features/salon/presentation/widgets/salon_card.dart';
import 'package:barberpro/features/smart_scheduling/presentation/widgets/smart_rebook_card.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shimmer/shimmer.dart';

class ClientHomePage extends ConsumerStatefulWidget {
  const ClientHomePage({super.key});

  @override
  ConsumerState<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends ConsumerState<ClientHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  int _viewIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    ref.read(userLocationProvider);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final clientAsync = ref.watch(clientUserProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider).value ?? 0;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: IndexedStack(
        index: _viewIndex,
        children: [
          _ListView(
            tabController: _tabController,
            searchController: _searchController,
            headerWidget: _buildHeader(context, clientAsync, unreadCount, isDark, primary),
          ),
          _MapView(
            headerWidget: _buildHeader(context, clientAsync, unreadCount, isDark, primary),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AsyncValue clientAsync,
    int unreadCount,
    bool isDark,
    Color primary,
  ) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: clientAsync.when(
                data: (client) {
                  final name = (client as UserModel?)?.name?.split(' ').first ?? 'Mijoz';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'clientDashboard_hello'.tr(namedArgs: {'name': name}),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'clientDashboard_todayStyle'.tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox(height: 46),
                error: (_, __) => const Text('Barber Pro'),
              ),
            ),
            const SizedBox(width: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  _ViewToggle(
                    icon: Icons.list_rounded,
                    isSelected: _viewIndex == 0,
                    onTap: () => setState(() => _viewIndex = 0),
                    primary: primary,
                    isDark: isDark,
                  ),
                  Container(width: 0.5, height: 28, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  _ViewToggle(
                    icon: Icons.map_outlined,
                    isSelected: _viewIndex == 1,
                    onTap: () => setState(() => _viewIndex = 1),
                    primary: primary,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
              child: Stack(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        width: 0.5,
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 22,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primary;
  final bool isDark;

  const _ViewToggle({
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected
              ? primary
              : isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
        ),
      ),
    );
  }
}

class _ListView extends ConsumerWidget {
  final TabController tabController;
  final TextEditingController searchController;
  final Widget headerWidget;

  const _ListView({
    required this.tabController,
    required this.searchController,
    required this.headerWidget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headerWidget,
        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: TabBar(
              controller: tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.black,
              unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
              padding: const EdgeInsets.all(4),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.content_cut_rounded, size: 15),
                      const SizedBox(width: 6),
                      Text("home_barbers".tr()),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.store_rounded, size: 15),
                      const SizedBox(width: 6),
                      Text("home_salons".tr()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              _BarbersList(searchController: searchController),
              _SalonsList(searchController: searchController),
            ],
          ),
        ),
      ],
    );
  }
}

class _BarbersList extends ConsumerStatefulWidget {
  final TextEditingController searchController;

  const _BarbersList({required this.searchController});

  @override
  ConsumerState<_BarbersList> createState() => _BarbersListState();
}

class _BarbersListState extends ConsumerState<_BarbersList> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(barbersProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final barbersState = ref.watch(barbersProvider);
    final userLocation = ref.watch(userLocationProvider).value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return RefreshIndicator(
      color: primary,
      onRefresh: () => ref.refresh(barbersProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: SmartRebookCard(),
            ),
          ),
          SliverAppBar(
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            elevation: 0,
            toolbarHeight: 64,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                            width: 0.5,
                          ),
                        ),
                        child: TextField(
                          controller: widget.searchController,
                          style: TextStyle(
                            color:
                                isDark ? AppColors.darkText : AppColors.lightText,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            hintText: "clientDashboard_searchBarbers".tr(),
                            hintStyle: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.lightTextTertiary,
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              size: 20,
                            ),
                          ),
                          onChanged: (val) => ref
                              .read(barbersProvider.notifier)
                              .setSearchQuery(val),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const _SortButton(),
                  ],
                ),
              ),
            ),
          ),
          barbersState.barbers.when(
            data: (barbers) {
              final masters = barbers.where((u) => !u.isSalon).toList();
              if (masters.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_search_rounded,
                            size: 56,
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary),
                        const SizedBox(height: 16),
                        Text("home_noBarbers".tr(),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text("home_noBarbersSub".tr(),
                            style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) =>
                        _BarberCard(barber: masters[i], userLocation: userLocation),
                    childCount: masters.length,
                  ),
                ),
              );
            },
            loading: () => const _ShimmerBarbers(),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Xatolik: $e')),
            ),
          ),
          // Pagination footer
          SliverToBoxAdapter(
            child: _PaginationFooter(
              hasMore: barbersState.hasMore,
              isLoadingMore: barbersState.isLoadingMore,
              onLoadMore: () =>
                  ref.read(barbersProvider.notifier).loadMore(),
              primary: primary,
              isDark: isDark,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }
}

class _SalonsList extends ConsumerStatefulWidget {
  final TextEditingController searchController;

  const _SalonsList({required this.searchController});

  @override
  ConsumerState<_SalonsList> createState() => _SalonsListState();
}

class _SalonsListState extends ConsumerState<_SalonsList> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(barbersProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final barbersState = ref.watch(barbersProvider);
    final userLocation = ref.watch(userLocationProvider).value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return RefreshIndicator(
      color: primary,
      onRefresh: () => ref.refresh(barbersProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            elevation: 0,
            toolbarHeight: 64,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                            width: 0.5,
                          ),
                        ),
                        child: TextField(
                          style: TextStyle(
                            color:
                                isDark ? AppColors.darkText : AppColors.lightText,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            hintText: "clientDashboard_searchSalons".tr(),
                            hintStyle: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.lightTextTertiary,
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.store_rounded,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              size: 20,
                            ),
                          ),
                          onChanged: (val) => ref
                              .read(barbersProvider.notifier)
                              .setSearchQuery(val),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const _SortButton(),
                  ],
                ),
              ),
            ),
          ),
          barbersState.barbers.when(
            data: (users) {
              final salons = users.where((u) => u.isSalon).toList();
              if (salons.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.store_mall_directory_outlined,
                            size: 56,
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary),
                        const SizedBox(height: 16),
                        Text("home_noSalons".tr(),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text("home_noSalonsSub".tr(),
                            style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SalonCard(salon: salons[i], userLocation: userLocation),
                    ),
                    childCount: salons.length,
                  ),
                ),
              );
            },
            loading: () => const _ShimmerBarbers(),
            error: (e, _) =>
                const SliverFillRemaining(child: Center(child: Text('Xatolik'))),
          ),
          // Pagination footer
          SliverToBoxAdapter(
            child: _PaginationFooter(
              hasMore: barbersState.hasMore,
              isLoadingMore: barbersState.isLoadingMore,
              onLoadMore: () =>
                  ref.read(barbersProvider.notifier).loadMore(),
              primary: primary,
              isDark: isDark,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final Color primary;
  final bool isDark;

  const _PaginationFooter({
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMore && !isLoadingMore) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: isLoadingMore
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primary,
                ),
              )
            : OutlinedButton.icon(
                onPressed: onLoadMore,
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                label: Text("home_loadMore".tr()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                ),
              ),
      ),
    );
  }
}

class _SortButton extends ConsumerWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final currentSort = ref.watch(barbersProvider).sortOption;

    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: PopupMenuButton<SortOption>(
        icon: Icon(
          Icons.tune_rounded,
          color: isDark ? AppColors.darkText : AppColors.lightText,
          size: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        onSelected: (opt) => ref.read(barbersProvider.notifier).setSortOption(opt),
        itemBuilder: (_) => [
          _sortItem(SortOption.distance, "clientDashboard_nearest".tr(), Icons.near_me_rounded, currentSort, primary),
          _sortItem(SortOption.rating, "clientDashboard_byRating".tr(), Icons.star_rounded, currentSort, primary),
          _sortItem(SortOption.date, "clientDashboard_newAdded".tr(), Icons.fiber_new_rounded, currentSort, primary),
        ],
      ),
    );
  }

  PopupMenuItem<SortOption> _sortItem(
    SortOption opt,
    String label,
    IconData icon,
    SortOption current,
    Color primary,
  ) {
    final isActive = current == opt;
    return PopupMenuItem(
      value: opt,
      child: Row(
        children: [
          Icon(icon, size: 18, color: isActive ? primary : Colors.grey),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color: isActive ? primary : null,
            ),
          ),
          if (isActive) ...[
            const Spacer(),
            Icon(Icons.check_rounded, size: 16, color: primary),
          ],
        ],
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  final UserModel barber;
  final Position? userLocation;

  const _BarberCard({required this.barber, this.userLocation});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    double? distKm;
    if (userLocation != null && barber.location != null) {
      distKm = Geolocator.distanceBetween(
            userLocation!.latitude,
            userLocation!.longitude,
            barber.location!.latitude,
            barber.location!.longitude,
          ) /
          1000;
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BarberProfileScreen(barber: barber)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.5,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: barber.photoUrl ?? '',
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
                  ),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.person_rounded,
                    size: 36,
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
              ),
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
                          barber.name ?? 'Sartarosh',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (barber.isSubscribed)
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                          ).createShader(bounds),
                          child: const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  if (barber.shopName != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      barber.shopName!,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                            const SizedBox(width: 3),
                            Text(
                              '${barber.averageRating.toStringAsFixed(1)} (${barber.reviewCount})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (distKm != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.near_me_rounded, size: 12, color: primary),
                              const SizedBox(width: 3),
                              Text(
                                '${distKm.toStringAsFixed(1)} km',
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBarbers extends StatelessWidget {
  const _ShimmerBarbers();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (ctx, i) => Shimmer.fromColors(
            baseColor: isDark ? const Color(0xFF2C2C2E) : Colors.grey[200]!,
            highlightColor: isDark ? const Color(0xFF3A3A3C) : Colors.grey[100]!,
            child: Container(
              height: 96,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          childCount: 6,
        ),
      ),
    );
  }
}

class _MapView extends ConsumerStatefulWidget {
  final Widget headerWidget;

  const _MapView({required this.headerWidget});

  @override
  ConsumerState<_MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<_MapView> {
  final Completer<GoogleMapController> _ctrl = Completer();
  String? _darkStyle;
  String? _lightStyle;
  bool _moved = false;

  @override
  void initState() {
    super.initState();
    _loadStyles();
  }

  Future<void> _loadStyles() async {
    try {
      _darkStyle = await rootBundle.loadString('assets/map_styles/dark_theme.json');
      _lightStyle = await rootBundle.loadString('assets/map_styles/light_theme.json');
    } catch (_) {}
  }

  Future<void> _goTo(Position? pos) async {
    if (pos == null || !_ctrl.isCompleted) return;
    final c = await _ctrl.future;
    c.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(pos.latitude, pos.longitude), zoom: 14),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barbersState = ref.watch(barbersProvider);
    final locationAsync = ref.watch(userLocationProvider);

    ref.listen<AsyncValue<Position?>>(userLocationProvider, (_, s) {
      if (s.hasValue && s.value != null && !_moved) {
        _goTo(s.value);
        setState(() => _moved = true);
      }
    });

    return Stack(
      children: [
        barbersState.barbers.when(
          data: (barbers) {
            final markers = barbers
                .where((b) => b.location != null)
                .map((b) => Marker(
                      markerId: MarkerId(b.uid),
                      position: LatLng(b.location!.latitude, b.location!.longitude),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        b.isSalon ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueYellow,
                      ),
                      infoWindow: InfoWindow(
                        title: b.shopName ?? b.name,
                        snippet: b.isSalon ? "Salon" : "Sartarosh",
                        onTap: () {
                          if (b.isSalon) {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => SalonDetailsScreen(salon: b)));
                          } else {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => BarberProfileScreen(barber: b)));
                          }
                        },
                      ),
                    ))
                .toSet();

            return GoogleMap(
              initialCameraPosition: const CameraPosition(target: LatLng(41.2995, 69.2401), zoom: 12),
              onMapCreated: (c) {
                if (!_ctrl.isCompleted) _ctrl.complete(c);
                final style = isDark ? _darkStyle : _lightStyle;
                if (style != null) c.setMapStyle(style);
              },
              markers: markers,
              myLocationEnabled: locationAsync.value != null,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              padding: const EdgeInsets.only(bottom: 80),
              gestureRecognizers: {Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer())},
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Icon(Icons.error_outline_rounded)),
        ),

        Positioned(top: 0, left: 0, right: 0, child: widget.headerWidget),

        Positioned(
          bottom: 110,
          right: 16,
          child: GestureDetector(
            onTap: () => _goTo(locationAsync.value),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.my_location_rounded, color: theme.primaryColor, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}
