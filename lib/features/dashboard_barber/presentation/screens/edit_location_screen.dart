import 'dart:async';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/map_style_service.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/features/home_client/presentation/providers/home_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class EditLocationScreen extends ConsumerStatefulWidget {
  const EditLocationScreen({super.key});

  @override
  ConsumerState<EditLocationScreen> createState() => _EditLocationScreenState();
}

class _EditLocationScreenState extends ConsumerState<EditLocationScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? _selectedLocation;
  bool _isLoading = false;
  String _currentAddress = "barberSetup_dragMarker".tr();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialPosition();
    });
  }

  Future<void> _loadInitialPosition() async {
    final barber = ref.read(barberUserProvider).value;
    LatLng initialLatLng;

    if (barber != null && barber.location != null) {
      initialLatLng =
          LatLng(barber.location!.latitude, barber.location!.longitude);
      setState(() {
        _currentAddress = barber.address ?? "Manzil topilmadi";
      });
    } else {
      try {
        final position = await Geolocator.getCurrentPosition();
        initialLatLng = LatLng(position.latitude, position.longitude);
      } catch (e) {
        initialLatLng = const LatLng(41.2995, 69.2401);
      }
    }

    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: initialLatLng, zoom: 15),
    ));
    setState(() {
      _selectedLocation = initialLatLng;
    });
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      setState(() {
        _currentAddress = "barberSetup_determiningAddress".tr();
      });
      List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks[0];
      setState(() {
        _currentAddress = "${place.street ?? ''}, ${place.locality ?? ''}"
            .trim()
            .replaceAll(RegExp(r'^, |,$'), '');
      });
    } catch (e) {
      setState(() {
        _currentAddress = "barberSetup_addressNotFound".tr();
      });
    }
  }

  Future<void> _updateLocation() async {
    if (_selectedLocation == null) return;
    setState(() => _isLoading = true);

    final barberId = ref.read(barberUserProvider).value?.uid;
    if (barberId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_error".tr())));
      }
      setState(() => _isLoading = false);
      return;
    }

    try {
      await ref.read(firestoreServiceProvider).updateUserLocation(
        uid: barberId,
        location: GeoPoint(
            _selectedLocation!.latitude, _selectedLocation!.longitude),
        address: _currentAddress,
      );
      ref.invalidate(barberUserProvider);
      ref.invalidate(barbersProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_success".tr())));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_error".tr())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("barberProfile_edit_address".tr())),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
                target: LatLng(41.2995, 69.2401), zoom: 12),
            onMapCreated: (controller) {
              if (!_controller.isCompleted) {
                _controller.complete(controller);
              }
              MapStyleService.apply(controller,
                  isDark: Theme.of(context).brightness == Brightness.dark);
            },
            onCameraMove: (position) => _selectedLocation = position.target,
            onCameraIdle: () {
              if (_selectedLocation != null) {
                _getAddressFromLatLng(_selectedLocation!);
              }
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          const Center(
              child: IgnorePointer(
                  child:
                  Icon(Icons.location_pin, size: 50, color: Colors.red))),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _currentAddress,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateLocation,
                child: _isLoading
                    ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(color: Colors.black))
                    : Text("common_save".tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}