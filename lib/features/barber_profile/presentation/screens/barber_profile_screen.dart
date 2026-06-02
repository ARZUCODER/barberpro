import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/barber_portfolio/presentation/widgets/portfolio_grid.dart';
import 'package:barberpro/features/barber_profile/presentation/providers/barber_profile_provider.dart';
import 'package:barberpro/features/booking/presentation/screens/booking_screen.dart';
import 'package:barberpro/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final colleaguesProvider = FutureProvider.family<List<UserModel>, String>((ref, salonId) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .where('salonId', isEqualTo: salonId)
      .where('role', isEqualTo: 'barber')
      .get();
  return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
});

class BarberProfileScreen extends ConsumerStatefulWidget {
  final UserModel barber;
  const BarberProfileScreen({super.key, required this.barber});

  @override
  ConsumerState<BarberProfileScreen> createState() => _BarberProfileScreenState();
}

class _BarberProfileScreenState extends ConsumerState<BarberProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late bool _hasSalon;

  @override
  void initState() {
    super.initState();
    _hasSalon = widget.barber.salonId != null && widget.barber.salonId!.isNotEmpty;
    _tabController = TabController(length: _hasSalon ? 4 : 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final selectedServices = ref.watch(selectedServicesProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
                  ),
                  child: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    final name = widget.barber.name ?? "Usta";
                    Share.share(
                      'Barber Pro ilovasida $name profilini ko\'ring!',
                      subject: '$name - Barber Pro',
                    );
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5),
                    ),
                    child: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background image
                    CachedNetworkImage(
                      imageUrl: widget.barber.profileBackgroundUrl ?? '',
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => CachedNetworkImage(
                        imageUrl: widget.barber.photoUrl ?? '',
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF1C1C1E), Color(0xFF2C2C2E)],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.4),
                            Colors.black.withOpacity(0.85),
                          ],
                          stops: const [0.3, 0.6, 1.0],
                        ),
                      ),
                    ),
                    // Profile info at bottom
                    Positioned(
                      bottom: 52,
                      left: 20,
                      right: 20,
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.goldGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withOpacity(0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(2.5),
                              child: CircleAvatar(
                                backgroundColor: Colors.grey.shade800,
                                backgroundImage: widget.barber.photoUrl != null
                                    ? CachedNetworkImageProvider(widget.barber.photoUrl!)
                                    : null,
                                child: widget.barber.photoUrl == null
                                    ? const Icon(Icons.person_rounded,
                                        color: Colors.white54, size: 34)
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.barber.name ?? "barberProfile_unknown".tr(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (widget.barber.selectedBadge != null &&
                                        widget.barber.selectedBadge!.isNotEmpty) ...[
                                      const SizedBox(width: 6),
                                      Text(widget.barber.selectedBadge!,
                                          style: const TextStyle(fontSize: 18)),
                                    ],
                                  ],
                                ),
                                if (widget.barber.shopName != null &&
                                    widget.barber.shopName!.isNotEmpty)
                                  Text(
                                    widget.barber.shopName!,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 13),
                                  ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded,
                                        color: AppColors.gold, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.barber.averageRating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: const BoxDecoration(
                                        color: Colors.white54,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.content_cut_rounded,
                                        color: Colors.white54, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${widget.barber.reviewCount} ${"barberProfile_bookings".tr()}",
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(46),
                child: Container(
                  color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: primary,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorWeight: 3,
                    labelColor: Colors.black,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    unselectedLabelColor: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    isScrollable: true,
                    tabs: [
                      Tab(text: "Xizmatlar".tr()),
                      Tab(text: "Portfolio".tr()),
                      Tab(text: "Izohlar".tr()),
                      if (_hasSalon) Tab(text: "barberProfile_colleagues".tr()),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _ServicesList(barberId: widget.barber.uid, isDark: isDark),
            PortfolioGrid(barberId: widget.barber.uid),
            _ReviewsList(barberId: widget.barber.uid, isDark: isDark),
            if (_hasSalon)
              _ColleaguesList(
                salonId: widget.barber.salonId!,
                currentBarberId: widget.barber.uid,
                isDark: isDark,
              ),
          ],
        ),
      ),
      // Booking button
      bottomNavigationBar: selectedServices.isNotEmpty
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${selectedServices.length} ${"barberProfile_selectedServices".tr()}",
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Money.fmt
                            .format(selectedServices.fold<int>(0, (s, i) => s + i.price)),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      text: "barberProfile_book".tr(),
                      icon: Icons.calendar_today_rounded,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(
                            barber: widget.barber,
                            selectedServices: selectedServices,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _ServicesList extends ConsumerWidget {
  final String barberId;
  final bool isDark;
  const _ServicesList({required this.barberId, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(barberServicesProvider(barberId));
    final selectedServices = ref.watch(selectedServicesProvider);
    final primary = Theme.of(context).primaryColor;

    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return Center(
            child: Text(
              "barberProfile_noServicesAvailable".tr(),
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: services.length,
          itemBuilder: (context, index) {
            final service = services[index];
            final isSelected = selectedServices.any((s) => s.id == service.id);

            return GestureDetector(
              onTap: () {
                final notifier = ref.read(selectedServicesProvider.notifier);
                if (isSelected) {
                  notifier.state = notifier.state.where((s) => s.id != service.id).toList();
                } else {
                  notifier.state = [...notifier.state, service];
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primary.withOpacity(0.08)
                      : (isDark ? AppColors.darkCard : AppColors.lightCard),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: isSelected ? 1.5 : 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isSelected ? primary : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          width: 1.5,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded, color: Colors.black, size: 14)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded, size: 12,
                                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                              const SizedBox(width: 4),
                              Text(
                                "${service.durationInMinutes} ${"common_minutes".tr()}",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Money.fmt
                          .format(service.price),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text("common_error".tr())),
    );
  }
}

class _ReviewsList extends ConsumerWidget {
  final String barberId;
  final bool isDark;
  const _ReviewsList({required this.barberId, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(reviewsProvider(barberId));
    return reviewsAsync.when(
      data: (reviews) {
        if (reviews.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_border_rounded,
                  size: 48,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                ),
                const SizedBox(height: 12),
                Text(
                  "barberProfile_noReviews".tr(),
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: reviews.length,
          itemBuilder: (context, index) {
            final review = reviews[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
                        backgroundImage: review.clientPhotoUrl != null
                            ? NetworkImage(review.clientPhotoUrl!)
                            : null,
                        child: review.clientPhotoUrl == null
                            ? Icon(Icons.person_rounded, size: 18,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review.clientName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: isDark ? AppColors.darkText : AppColors.lightText,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy').format(review.createdAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      RatingBarIndicator(
                        rating: review.rating,
                        itemBuilder: (_, __) =>
                            const Icon(Icons.star_rounded, color: AppColors.gold),
                        itemCount: 5,
                        itemSize: 16,
                      ),
                    ],
                  ),
                  if (review.comment != null && review.comment!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      review.comment!,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(child: Text("common_error".tr())),
    );
  }
}

class _ColleaguesList extends ConsumerWidget {
  final String salonId;
  final String currentBarberId;
  final bool isDark;

  const _ColleaguesList({
    required this.salonId,
    required this.currentBarberId,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colleaguesAsync = ref.watch(colleaguesProvider(salonId));

    return colleaguesAsync.when(
      data: (users) {
        final colleagues = users.where((u) => u.uid != currentBarberId).toList();
        if (colleagues.isEmpty) {
          return Center(
            child: Text(
              "barberProfile_noColleagues".tr(),
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: colleagues.length,
          itemBuilder: (context, index) {
            final barber = colleagues[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    ref.read(selectedServicesProvider.notifier).state = [];
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BarberProfileScreen(barber: barber)),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
                          backgroundImage: barber.photoUrl != null
                              ? CachedNetworkImageProvider(barber.photoUrl!)
                              : null,
                          child: barber.photoUrl == null
                              ? const Icon(Icons.person_rounded)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                barber.name ?? "barberProfile_unknown".tr(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: isDark ? AppColors.darkText : AppColors.lightText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      color: AppColors.gold, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    barber.averageRating.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(child: Text("common_error".tr())),
    );
  }
}
