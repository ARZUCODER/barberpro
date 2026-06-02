import 'dart:async';
import 'dart:ui' as ui;
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/barber_profile/presentation/screens/barber_profile_screen.dart';
import 'package:barberpro/features/home_client/presentation/providers/home_provider.dart';
import 'package:barberpro/features/salon/presentation/screens/salon_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ClientMapPage extends ConsumerStatefulWidget {
  const ClientMapPage({super.key});

  @override
  ConsumerState<ClientMapPage> createState() => _ClientMapPageState();
}

class _ClientMapPageState extends ConsumerState<ClientMapPage> {
  final Completer<GoogleMapController> _ctrl = Completer();
  String? _darkStyle;
  String? _lightStyle;
  bool _moved = false;
  final Map<String, BitmapDescriptor> _markerIcons = {};
  bool _buildingIcons = false;

  @override
  void initState() {
    super.initState();
    _loadStyles();
  }

  void _scheduleIconBuild(List<UserModel> barbers) {
    if (_buildingIcons) return;
    final pending = barbers
        .where((b) => b.location != null && !_markerIcons.containsKey(b.uid))
        .toList();
    if (pending.isEmpty) return;
    _buildingIcons = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final b in pending) {
        final label = b.shopName ?? b.name ?? '...';
        final color = b.isSalon ? const Color(0xFFFF6B00) : AppColors.gold;
        _markerIcons[b.uid] = await _createMarkerBitmap(label, color);
      }
      _buildingIcons = false;
      if (mounted) setState(() {});
    });
  }

  Future<BitmapDescriptor> _createMarkerBitmap(String text, Color color) async {
    const scale = 3.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 13 * scale,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 150 * scale);

    const padH = 12.0 * scale;
    const padV = 7.0 * scale;
    const pointerH = 8.0 * scale;
    final pillW = tp.width + padH * 2;
    final pillH = tp.height + padV * 2;
    final totalW = pillW.ceil();
    final totalH = (pillH + pointerH).ceil();

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, pillW, pillH),
      Radius.circular(pillH / 2),
    );
    canvas.drawRRect(
      rrect.shift(const Offset(0, 2 * scale)),
      Paint()
        ..color = Colors.black26
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );
    final fill = Paint()..color = color;
    canvas.drawRRect(rrect, fill);

    final pointer = Path()
      ..moveTo(pillW / 2 - 6 * scale, pillH - 1)
      ..lineTo(pillW / 2 + 6 * scale, pillH - 1)
      ..lineTo(pillW / 2, pillH + pointerH)
      ..close();
    canvas.drawPath(pointer, fill);

    tp.paint(canvas, const Offset(padH, padV));

    final image = await recorder.endRecording().toImage(totalW, totalH);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  Future<void> _loadStyles() async {
    try {
      _darkStyle = await rootBundle.loadString('assets/map_styles/dark_theme.json');
      _lightStyle = await rootBundle.loadString('assets/map_styles/light_theme.json');
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _goTo(Position? pos) async {
    if (pos == null || !_ctrl.isCompleted) return;
    final c = await _ctrl.future;
    c.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(pos.latitude, pos.longitude), zoom: 14),
    ));
  }

  void _showBarberSheet(UserModel barber) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _BarberMapSheet(barber: barber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final barbersState = ref.watch(barbersProvider);
    final locationAsync = ref.watch(userLocationProvider);

    ref.listen<AsyncValue<Position?>>(userLocationProvider, (_, s) {
      if (s.hasValue && s.value != null && !_moved) {
        _goTo(s.value);
        setState(() => _moved = true);
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          barbersState.barbers.when(
            data: (barbers) {
              _scheduleIconBuild(barbers);
              final markers = barbers
                  .where((b) => b.location != null)
                  .map((b) => Marker(
                        markerId: MarkerId(b.uid),
                        position: LatLng(
                            b.location!.latitude, b.location!.longitude),
                        icon: _markerIcons[b.uid] ??
                            BitmapDescriptor.defaultMarkerWithHue(
                              b.isSalon
                                  ? BitmapDescriptor.hueOrange
                                  : BitmapDescriptor.hueYellow,
                            ),
                        anchor: const Offset(0.5, 1.0),
                        onTap: () => _showBarberSheet(b),
                      ))
                  .toSet();

              return GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(41.2995, 69.2401),
                  zoom: 12,
                ),
                onMapCreated: (c) {
                  if (!_ctrl.isCompleted) _ctrl.complete(c);
                  final style = isDark ? _darkStyle : _lightStyle;
                  if (style != null) c.setMapStyle(style);
                },
                markers: markers,
                myLocationEnabled: locationAsync.value != null,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                padding: const EdgeInsets.only(bottom: 110, top: 100),
                gestureRecognizers: {
                  Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer()),
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.map_outlined,
                      size: 64, color: AppColors.darkTextTertiary),
                  const SizedBox(height: 12),
                  Text('common_error'.tr(),
                      style: const TextStyle(
                          color: AppColors.darkTextTertiary)),
                ],
              ),
            ),
          ),

          // Top glass search bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.black.withOpacity(0.7)
                        : Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.08),
                      width: 0.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(Icons.search_rounded,
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.lightTextTertiary,
                          size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'clientDashboard_searchBarbers'.tr(),
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Location button
          Positioned(
            bottom: 120,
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
                    color:
                        isDark ? AppColors.darkBorder : AppColors.lightBorder,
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
                child:
                    Icon(Icons.my_location_rounded, color: primary, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Barber / Salon bottom sheet ─────────────────────────────────────────────

class _BarberMapSheet extends StatelessWidget {
  final UserModel barber;
  const _BarberMapSheet({required this.barber});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Avatar + info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: isDark
                        ? AppColors.darkCardSecondary
                        : AppColors.lightCardSecondary,
                    border: Border.all(
                      color: primary.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: barber.photoUrl != null
                        ? CachedNetworkImage(
                            imageUrl: barber.photoUrl!,
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            barber.isSalon
                                ? Icons.store_rounded
                                : Icons.content_cut_rounded,
                            size: 32,
                            color: primary,
                          ),
                  ),
                ),
                const SizedBox(width: 16),

                // Name / shop / rating
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              barber.shopName ?? barber.name ?? '',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (barber.isSalon)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B00).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Salon',
                                style: TextStyle(
                                  color: Color(0xFFFF6B00),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (barber.name != null && barber.shopName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          barber.name!,
                          style: TextStyle(fontSize: 13, color: subColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 6),
                      // Rating
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 16, color: Color(0xFFFFB800)),
                          const SizedBox(width: 4),
                          Text(
                            '${barber.averageRating.toStringAsFixed(1)} (${barber.reviewCount})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Address
          if (barber.address != null && barber.address!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 16, color: subColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      barber.address!,
                      style: TextStyle(fontSize: 13, color: subColor),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          Divider(
              height: 1,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          const SizedBox(height: 16),

          // Action buttons
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: Row(
              children: [
                // Profile button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => barber.isSalon
                              ? SalonDetailsScreen(salon: barber)
                              : BarberProfileScreen(barber: barber),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_outline_rounded, size: 18),
                    label: Text('map_viewProfile'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: BorderSide(color: primary.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Book button
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => barber.isSalon
                              ? SalonDetailsScreen(salon: barber)
                              : BarberProfileScreen(barber: barber),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: Text('map_bookNow'.tr()),
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
