import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class MapControlerProvider extends GetxController {
  final MapController mapController = MapController();
  final searchControler = TextEditingController();
  var currentLocation = LatLng(23.8103, 90.4125).obs;
  // move map to current location
  Future<void> goToCurrentLocation() async {
    bool serviceEnabled;

    // check location service are enable
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error', 'Location service are disabled');
      return;
    }
    // check permission ..
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Error', 'Location permission are permanently denied');
      return;
    }

    // get current location ...
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    // get update the current loc ...

    currentLocation.value = LatLng(position.latitude, position.longitude);
    mapController.move(currentLocation.value, 17);
  }

  // for search location ....
  Future<void> searchLocation(String query) async {
    if (query.isEmpty) return;
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1',
    );
    final response = await http.get(
      url,
      headers: {'User-Agent': 'com.example.map'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.isNotEmpty) {
        final lat = double.parse(data[0]['lat']);
        final lon = double.parse(data[0]['lon']);

        final Newlocation = LatLng(lat, lon);
        currentLocation.value = Newlocation;
        mapController.move(Newlocation, 16);
      } else {
        Get.snackbar('Not Found ', 'Location not found');
      }
    } else {
      Get.snackbar('Error !!', 'Failed to fetch location');
    }
  }

  // for pin drop locatoin information ...
  Future<void> showAreaDetails(LatLng latlng) async {
    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/reverse?lat=${latlng.latitude}&lon=${latlng.longitude}&format=json",
    );
    final response = await http.get(
      url,
      headers: {'User-Agent': 'com.example.map'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint('...........This is my map data ..........');
      debugPrint(data.toString());
      final displayName = data['display_name'] ?? 'Unknown area';

      Get.bottomSheet(
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                " Area Details",
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 15),
              Text(displayName, style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 10),
              ElevatedButton(
                child: Icon(Icons.close),
                onPressed: () {
                  Get.back();
                },
              ),
            ],
          ),
        ),
      );
    } else {
      Get.snackbar('Error', 'Failed to fetch area details ');
    }
  }
}
