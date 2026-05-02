import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? currentLocation;
  bool isLoading = true;
  String error = '';

  Set<Marker> markers = {};
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // ================= LOCATION =================

  Future<void> getLocation() async {
    try {
      setState(() {
        isLoading = true;
        error = '';
      });

      LocationPermission permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception("Location permission denied");
      }

      // 🔥 TRY GET REAL LOCATION
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 8));

      currentLocation = LatLng(position.latitude, position.longitude);

    } catch (e) {
      // 🔥 FALLBACK LOCATION (IMPORTANT - PREVENT FREEZE)
      currentLocation = const LatLng(5.4164, 103.4295);

      error = "Using default location";
    }

    // 🔥 ALWAYS LOAD VENDORS (even if location fails)
    await loadVendors();

    setState(() {
      isLoading = false;
    });
  }

  // ================= FIREBASE VENDORS =================

  Future<void> loadVendors() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('vendors')
          .get()
          .timeout(const Duration(seconds: 8));

      Set<Marker> newMarkers = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();

        newMarkers.add(
          Marker(
            markerId: MarkerId(doc.id),
            position: LatLng(data['lat'], data['lng']),
            infoWindow: InfoWindow(title: data['name']),

            // 🔥 CLICK MARKER
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Selected: ${data['name']}")),
              );
            },
          ),
        );
      }

      // 📍 USER LOCATION MARKER
      if (currentLocation != null) {
        newMarkers.add(
          Marker(
            markerId: const MarkerId("me"),
            position: currentLocation!,
            infoWindow: const InfoWindow(title: "You are here"),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
          ),
        );
      }

      setState(() {
        markers = newMarkers;
      });
    } catch (e) {
      setState(() {
        error = "Failed to load vendors";
      });
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    // 🔄 LOADING
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ❌ ERROR (ONLY SHOW IF CRITICAL)
    if (error.isNotEmpty && currentLocation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Nearby Vendors 📍")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(error),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: getLocation,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ MAP
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Vendors 📍"),
        backgroundColor: Colors.green,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: getLocation,
        child: const Icon(Icons.refresh),
      ),

      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: currentLocation!,
          zoom: 15,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: markers,
        onMapCreated: (controller) {
          mapController = controller;
        },
      ),
    );
  }
}