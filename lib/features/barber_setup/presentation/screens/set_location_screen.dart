// lib/features/barber_setup/presentation/screens/set_location_screen.dart

import 'dart:async';
import 'package:barberpro/core/services/map_style_service.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/security/presentation/screens/security_setup_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SetLocationScreen extends ConsumerStatefulWidget {
  final String name;
  final String shopName;
  final String experience;
  final List<ServiceModel> services;
  final Map<String, dynamic> workHours;
  final String? salonId;
  final String? salonName;
  final bool isSalonOwner;

  const SetLocationScreen({
    super.key,
    required this.name,
    required this.shopName,
    required this.experience,
    required this.services,
    required this.workHours,
    this.salonId,
    this.salonName,
    required this.isSalonOwner,
  });

  @override
  ConsumerState<SetLocationScreen> createState() => _SetLocationScreenState();
}

class _SetLocationScreenState extends ConsumerState<SetLocationScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? _selectedLocation;
  bool _isLoading = false;
  String _currentAddress = "";

  static const CameraPosition _tashkent = CameraPosition(target: LatLng(41.2995, 69.2401), zoom: 12);

  @override
  void initState() {
    super.initState();
    _currentAddress = "barberSetup_dragMarker".tr();
    _determinePosition();
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      setState(() => _currentAddress = "barberSetup_determiningAddress".tr());
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks[0];
      setState(() {
        _currentAddress = "${place.street ?? ''}, ${place.locality ?? ''}".trim().replaceAll(RegExp(r'^, |,$'), '');
      });
    } catch (e) {
      setState(() => _currentAddress = "barberSetup_addressNotFound".tr());
    }
  }

  Future<void> _determinePosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final currentLatLng = LatLng(position.latitude, position.longitude);
      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: currentLatLng, zoom: 15),
      ));
      setState(() => _selectedLocation = currentLatLng);
      await _getAddressFromLatLng(currentLatLng);
    } catch (e) {
      // If permission is denied or GPS is off, it will just stay on default (Tashkent)
    }
  }

  Future<void> _finishRegistration() async {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("barberSetup_pleaseSelectLocation".tr())));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).createBarber(
        name: widget.name,
        shopName: widget.shopName,
        location: GeoPoint(_selectedLocation!.latitude, _selectedLocation!.longitude),
        address: _currentAddress,
        services: widget.services,
        workHours: widget.workHours,
        salonId: widget.salonId,
        salonName: widget.salonName,
        isSalonOwner: widget.isSalonOwner,
      );
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SecuritySetupScreen()), (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("common_error".tr() + ": $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("barberSetup_step4Title".tr())),
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _tashkent,
            onMapCreated: (GoogleMapController controller) {
              if (!_controller.isCompleted) _controller.complete(controller);
              MapStyleService.apply(controller,
                  isDark: Theme.of(context).brightness == Brightness.dark);
            },
            onCameraMove: (CameraPosition position) => _selectedLocation = position.target,
            onCameraIdle: () {
              if (_selectedLocation != null) _getAddressFromLatLng(_selectedLocation!);
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),
          const Center(child: IgnorePointer(child: Icon(Icons.location_pin, size: 50, color: Colors.red))),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -4))],
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_currentAddress, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : _finishRegistration,
                child: _isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black))
                    : Text("barberSetup_finishRegistration".tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}