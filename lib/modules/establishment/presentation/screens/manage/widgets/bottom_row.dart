import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:symmetry_establishment/app/constants/app_config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;



class BottomBarRow extends StatefulWidget {
  const BottomBarRow({super.key});

  @override
  _BottomBarRowState createState() => _BottomBarRowState();
}

class _BottomBarRowState extends State<BottomBarRow> {

  String? _ipAddress;
  bool _isFetchingIp = true;

  @override
  void initState() {
    super.initState();
    _fetchIPAddress();
  }

  Future<void> _fetchIPAddress() async {
    try {
      final ipResponse = await http.get(Uri.parse('https://api.ipify.org?format=json'));
      if (ipResponse.statusCode == 200) {
        _ipAddress = jsonDecode(ipResponse.body)['ip'];
      }
    } catch (e) {
      debugPrint('Error fetching IP: $e');
    }
    if (mounted) setState(() => _isFetchingIp = false);
  }
  /// Fetch live geo Location


  Future<String> getStateFromLatLng(double latitude, double longitude) async {
    try {
      final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json'
              '?latlng=$latitude,$longitude'
              '&key=${AppConfig.googleApiKey}'
      );

      final response = await http.get(url);
      final data = json.decode(response.body);

      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        for (var result in data['results']) {
          for (var component in result['address_components']) {
            if ((component['types'] as List).contains('administrative_area_level_2')) {
              final name = component['long_name'];
              print('Name : $name');
              return name;
            }
          }
        }
        return Future.error('No county in geocode result');
      } else {
        return Future.error('Geocode returned no results');
      }
    } catch (e) {
      print('Error occurred while fetching the state: $e');
      return Future.error(e);
    }
  }

 Future<String> getCurrentLocation() async {
   bool serviceEnabled;
   LocationPermission permission;

   serviceEnabled = await Geolocator.isLocationServiceEnabled();
   if (!serviceEnabled) {
     print('location des');
     return Future.error('Location disabled.');
   }

   permission = await Geolocator.checkPermission();
   if (permission == LocationPermission.denied) {
     permission = await Geolocator.requestPermission();
     if (permission == LocationPermission.denied) {
       print('permission des');
       return Future.error('Location denied');
     }
   }

   if (permission == LocationPermission.deniedForever) {
     return Future.error(
         'Location permissions are permanently denied, we cannot request permissions.');
   }

   // Get the current position
   Position position = await Geolocator.getCurrentPosition(
       desiredAccuracy: LocationAccuracy.high
   );

   print('Current location: ${position.latitude}, ${position.longitude}');

   // Get the address from the current position
   print('Position : ${position}');
   return await getStateFromLatLng(position.latitude,position.longitude);
 }


  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56, // AppSize.s56 or a constant value
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width / 120),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Empty left slot keeps the location centred.
            const Expanded(child: SizedBox()),

            /// Region + IP
            // Fixed region label (was the browser's geolocated district,
            // e.g. "Bangalore Division" for testers outside the US).
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'USA Division',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                    decoration: TextDecoration.none,
                  ),
                ),
                if (_isFetchingIp || _ipAddress != null) ...[
                  const SizedBox(width: 20),
                  Text(
                    _isFetchingIp ? 'Loading IP...' : _ipAddress!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ],
            ),

            /// Logo
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'images/powered_logo.png',
                        width: MediaQuery.of(context).size.width / 60,
                      ),
                      const Text(
                        'Powered by',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
