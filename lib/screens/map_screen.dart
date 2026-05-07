import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../models/food.dart';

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

  // 🔍 SEARCH BAR
  final TextEditingController searchController =
      TextEditingController();

  String searchText = '';

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // ================= GET LOCATION =================

  Future<void> getLocation() async {

    try {

      setState(() {
        isLoading = true;
        error = '';
      });

      LocationPermission permission =
          await Geolocator.requestPermission();

      if (permission ==
              LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {

        throw Exception(
          "Location permission denied",
        );
      }

      Position position =
          await Geolocator.getCurrentPosition(
        desiredAccuracy:
            LocationAccuracy.high,
      ).timeout(
        const Duration(seconds: 8),
      );

      currentLocation = LatLng(
        position.latitude,
        position.longitude,
      );

    } catch (e) {

      currentLocation =
          const LatLng(6.1254, 102.2386);

      error = "Using default location";
    }

    await loadVendors();

    setState(() {
      isLoading = false;
    });
  }

  // ================= LOAD VENDORS =================

  Future<void> loadVendors() async {

    try {

      final snapshot =
          await FirebaseFirestore.instance
              .collection('vendors')
              .get();

      Set<Marker> newMarkers = {};

      for (var doc in snapshot.docs) {

        final data = doc.data();

        final double latitude =
            (data['latitude'] as num)
                .toDouble();

        final double longitude =
            (data['longitude'] as num)
                .toDouble();

        newMarkers.add(

          Marker(

            markerId:
                MarkerId(doc.id),

            position: LatLng(
              latitude,
              longitude,
            ),

            infoWindow: InfoWindow(
              title: data['name'],
            ),
          ),
        );
      }

      // USER LOCATION
      if (currentLocation != null) {

        newMarkers.add(

          Marker(

            markerId:
                const MarkerId("me"),

            position:
                currentLocation!,

            infoWindow:
                const InfoWindow(
              title: "You are here",
            ),

            icon: BitmapDescriptor
                .defaultMarkerWithHue(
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
        error =
            "Failed to load vendors";
      });
    }
  }

  // ================= SHOW MENUS =================

  void showVendorMenus({

    required String vendorId,

    required String vendorName,

  }) async {

    final snapshot =
        await FirebaseFirestore.instance
            .collection('vendors')
            .doc(vendorId)
            .collection('menus')
            .get();

    final menus = snapshot.docs;

    if (!mounted) return;

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      builder: (context) {

        if (menus.isEmpty) {

          return const SizedBox(

            height: 200,

            child: Center(
              child: Text(
                "No menus available",
              ),
            ),
          );
        }

        return Container(

          height: 500,

          padding:
              const EdgeInsets.all(15),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              Text(

                vendorName,

                style: const TextStyle(

                  fontSize: 22,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 15,
              ),

              Expanded(

                child: ListView.builder(

                  itemCount:
                      menus.length,

                  itemBuilder:
                      (context, index) {

                    final menu =
                        menus[index];

                    final data =
                        menu.data()
                            as Map<String,
                                dynamic>;

                    return Card(

                      margin:
                          const EdgeInsets.only(
                        bottom: 10,
                      ),

                      child: ListTile(

                        title: Text(
                          data['name'] ?? '',
                        ),

                        subtitle: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(
                              data['description'] ??
                                  '',
                            ),

                            const SizedBox(
                              height: 5,
                            ),

                            Text(

                              "RM ${data['price']}",

                              style:
                                  const TextStyle(

                                color:
                                    Colors.green,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ],
                        ),

                        trailing:
                            ElevatedButton(

                          style:
                              ElevatedButton
                                  .styleFrom(

                            backgroundColor:
                                Colors.orange,
                          ),

                          onPressed:
                              () async {

                            int quantity = 1;

                            await showDialog(

                              context: context,

                              builder: (context) {

                                return StatefulBuilder(

                                  builder: (
                                    context,
                                    setStateDialog,
                                  ) {

                                    return AlertDialog(

                                      title: Text(
                                        data['name'] ??
                                            '',
                                      ),

                                      content: Column(

                                        mainAxisSize:
                                            MainAxisSize
                                                .min,

                                        children: [

                                          const Text(
                                            "Select Quantity",
                                          ),

                                          const SizedBox(
                                            height: 20,
                                          ),

                                          Row(

                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .center,

                                            children: [

                                              IconButton(

                                                onPressed:
                                                    () {

                                                  if (quantity >
                                                      1) {

                                                    setStateDialog(
                                                        () {

                                                      quantity--;
                                                    });
                                                  }
                                                },

                                                icon:
                                                    const Icon(

                                                  Icons
                                                      .remove_circle,

                                                  color:
                                                      Colors.red,

                                                  size:
                                                      35,
                                                ),
                                              ),

                                              Text(

                                                quantity
                                                    .toString(),

                                                style:
                                                    const TextStyle(

                                                  fontSize:
                                                      22,

                                                  fontWeight:
                                                      FontWeight
                                                          .bold,
                                                ),
                                              ),

                                              IconButton(

                                                onPressed:
                                                    () {

                                                  setStateDialog(
                                                      () {

                                                    quantity++;
                                                  });
                                                },

                                                icon:
                                                    const Icon(

                                                  Icons
                                                      .add_circle,

                                                  color:
                                                      Colors.green,

                                                  size:
                                                      35,
                                                ),
                                              ),
                                            ],
                                          ),

                                          const SizedBox(
                                            height: 20,
                                          ),

                                          Text(

                                            "Total: RM ${(data['price'] * quantity).toStringAsFixed(2)}",

                                            style:
                                                const TextStyle(

                                              fontSize:
                                                  18,

                                              fontWeight:
                                                  FontWeight
                                                      .bold,

                                              color:
                                                  Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),

                                      actions: [

                                        TextButton(

                                          onPressed:
                                              () {

                                            Navigator.pop(
                                                context);
                                          },

                                          child:
                                              const Text(
                                            "Cancel",
                                          ),
                                        ),

                                        ElevatedButton(

                                          style:
                                              ElevatedButton
                                                  .styleFrom(

                                            backgroundColor:
                                                Colors.orange,
                                          ),

                                          onPressed:
                                              () {

                                            final appState =
                                                Provider.of<AppState>(
                                              context,
                                              listen:
                                                  false,
                                            );

                                            final food = Food(

                                              id:
                                                  menu.id,

                                              name:
                                                  "${vendorName} - ${data['name']}",

                                              price:
                                                  (data['price']
                                                          as num)
                                                      .toDouble(),

                                              calories:
                                                  0,

                                              imageUrl:
                                                  '',

                                              quantity:
                                                  1,
                                            );

                                            for (
                                              int i = 0;
                                              i < quantity;
                                              i++
                                            ) {

                                              appState
                                                  .increaseQuantity(
                                                food,
                                              );
                                            }

                                            Navigator.pop(
                                                context);

                                            ScaffoldMessenger.of(
                                                    context)
                                                .showSnackBar(

                                              SnackBar(

                                                content:
                                                    Text(

                                                  '${data['name']} added to cart',
                                                ),
                                              ),
                                            );
                                          },

                                          child:
                                              const Text(
                                            "Add",
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            );
                          },

                          child:
                              const Text("Buy"),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    if (isLoading) {

      return const Scaffold(

        body: Center(

          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Nearby Vendors 📍",
        ),

        backgroundColor:
            Colors.green,
      ),

      floatingActionButton:
          FloatingActionButton(

        backgroundColor:
            Colors.orange,

        onPressed: getLocation,

        child:
            const Icon(Icons.refresh),
      ),

      body: Stack(

        children: [

          GoogleMap(

            initialCameraPosition:
                CameraPosition(

              target:
                  currentLocation!,

              zoom: 13,
            ),

            myLocationEnabled:
                true,

            myLocationButtonEnabled:
                true,

            markers: markers,

            onMapCreated:
                (controller) {

              mapController =
                  controller;
            },
          ),

          // 🔍 SEARCH BAR
          Positioned(

            top: 15,
            left: 15,
            right: 15,

            child: Material(

              elevation: 5,

              borderRadius:
                  BorderRadius.circular(15),

              child: TextField(

                controller:
                    searchController,

                onChanged: (value) {

                  setState(() {

                    searchText =
                        value.toLowerCase();
                  });
                },

                decoration:
                    InputDecoration(

                  hintText:
                      "Search vendor...",

                  prefixIcon:
                      const Icon(Icons.search),

                  suffixIcon:
                      searchText.isNotEmpty

                          ? IconButton(

                              icon:
                                  const Icon(
                                Icons.clear,
                              ),

                              onPressed: () {

                                searchController
                                    .clear();

                                setState(() {

                                  searchText = '';
                                });
                              },
                            )

                          : null,

                  filled: true,

                  fillColor:
                      Colors.white,

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                            15),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          Positioned(

            bottom: 0,
            left: 0,
            right: 0,

            child: Container(

              height: 180,

              decoration:
                  const BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.vertical(

                  top: Radius.circular(20),
                ),
              ),

              child:
                  StreamBuilder<QuerySnapshot>(

                stream:
                    FirebaseFirestore.instance
                        .collection('vendors')
                        .snapshots(),

                builder:
                    (context, snapshot) {

                  if (!snapshot.hasData) {

                    return const Center(

                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  // 🔍 SEARCH FILTER
                  final vendors =
                      snapshot.data!.docs.where(
                    (vendor) {

                      final data =
                          vendor.data()
                              as Map<String,
                                  dynamic>;

                      final name =
                          (data['name'] ?? '')
                              .toString()
                              .toLowerCase();

                      return name.contains(
                        searchText,
                      );
                    },
                  ).toList();

                  return ListView.builder(

                    scrollDirection:
                        Axis.horizontal,

                    itemCount:
                        vendors.length,

                    itemBuilder:
                        (context, index) {

                      final vendor =
                          vendors[index];

                      final data =
                          vendor.data()
                              as Map<String,
                                  dynamic>;

                      final double latitude =
                          (data['latitude']
                                  as num)
                              .toDouble();

                      final double longitude =
                          (data['longitude']
                                  as num)
                              .toDouble();

                      return GestureDetector(

                        onTap: () {

                          mapController
                              ?.animateCamera(

                            CameraUpdate
                                .newLatLngZoom(

                              LatLng(
                                latitude,
                                longitude,
                              ),

                              16,
                            ),
                          );

                          showVendorMenus(

                            vendorId:
                                vendor.id,

                            vendorName:
                                data['name'],
                          );
                        },

                        child: Container(

                          width: 220,

                          margin:
                              const EdgeInsets.all(
                            10,
                          ),

                          padding:
                              const EdgeInsets.all(
                            15,
                          ),

                          decoration:
                              BoxDecoration(

                            color:
                                Colors.green
                                    .shade50,

                            borderRadius:
                                BorderRadius
                                    .circular(15),
                          ),

                          child: Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Text(

                                data['name'] ?? '',

                                style:
                                    const TextStyle(

                                  fontSize: 18,

                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Text(
                                data['description'] ??
                                    '',
                              ),

                              const Spacer(),

                              const Row(

                                children: [

                                  Icon(
                                    Icons.restaurant,

                                    color: Colors.red,
                                  ),

                                  SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    "Tap to view menus",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}