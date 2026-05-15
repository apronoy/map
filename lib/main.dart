import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/state_manager.dart';
import 'package:latlong2/latlong.dart';
import 'package:map/map_controler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Map',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  MyHomePage({super.key});

  final MapControlerProvider controller = Get.put(MapControlerProvider());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Obx(
            () => FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: LatLng(23.8103, 90.4125),
                initialZoom: 14,
                onTap: (tapPosition, point) {
                  controller.showAreaDetails(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  // subdomains: ['a', 'b', 'c'],
                  userAgentPackageName: 'com.example.map',
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution(' © OpenStreetMap contributors'),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      height: 80,
                      width: 80,
                      point: controller.currentLocation.value,
                      // child: Builder(
                      //   builder: (ctx) => const Icon(
                      //     Icons.location_pin,
                      //     color: Colors.green,
                      //     size: 38,
                      //   ),
                      // ),
                      child: Builder(
                        builder: (ctx) => GestureDetector(
                          onTap: () {
                            controller.showAreaDetails(
                              controller.currentLocation.value,
                            );
                          },
                          child: Icon(
                            Icons.location_pin,
                            color: Colors.green,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: 50,
                  right: 35,
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    onPressed: () async {
                      await controller.goToCurrentLocation();
                    },

                    child: Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 60,
            left: 25,
            right: 25,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: TextField(
                controller: controller.searchControler,
                onSubmitted: (value) {
                  controller.searchLocation(value);
                  controller.searchControler.clear();
                },

                decoration: InputDecoration(
                  hintText: "Search your Location",
                  icon: Icon(Icons.search),
                  border: InputBorder.none,

                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
