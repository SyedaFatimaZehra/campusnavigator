import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OutdoorMapScreen extends StatefulWidget {
  @override
  _OutdoorMapScreenState createState() => _OutdoorMapScreenState();
}

class _OutdoorMapScreenState extends State<OutdoorMapScreen> {
  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  LatLng _currentLocation = LatLng(24.8607, 67.0011); // Default Karachi
  final TextEditingController _searchController = TextEditingController();
  double _currentZoom = 15.0;
  String _selectedStyle = 'Light';

  Map<String, String> _tileStyles = {
    'Light': 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
    'Dark': 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
    'Satellite':
        'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
  };

  @override
  void initState() {
    super.initState();
    _loadMapState();
    _getCurrentLocation();
  }

  Future<void> _loadMapState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    double? lat = prefs.getDouble('latitude');
    double? lon = prefs.getDouble('longitude');
    double? zoom = prefs.getDouble('zoom');

    if (lat != null && lon != null && zoom != null) {
      setState(() {
        _currentLocation = LatLng(lat, lon);
        _currentZoom = zoom;
        _mapController.move(_currentLocation, _currentZoom);
      });
    }
  }

  Future<void> _saveMapState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble('latitude', _currentLocation.latitude);
    prefs.setDouble('longitude', _currentLocation.longitude);
    prefs.setDouble('zoom', _currentZoom);
  }

  Future<void> _getCurrentLocation() async {
    try {
      final Location location = Location();

      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
      }

      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
      }

      if (permissionGranted == PermissionStatus.granted) {
        final LocationData locationData = await location.getLocation();
        setState(() {
          _currentLocation =
              LatLng(locationData.latitude!, locationData.longitude!);
        });

        _markers.add(
          Marker(
            point: _currentLocation,
            width: 30,
            height: 30,
            child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
          ),
        );

        _mapController.move(_currentLocation, _currentZoom);
        _saveMapState(); // Save the updated location and zoom state
      }
    } catch (e) {
      print("Error getting current location: $e");
    }
  }

  Future<void> _searchLocation(String query) async {
    try {
      final String apiUrl =
          "https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=1";
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> apiResponse = json.decode(response.body);

        if (apiResponse.isNotEmpty) {
          final double latitude = double.parse(apiResponse[0]['lat']);
          final double longitude = double.parse(apiResponse[0]['lon']);
          final LatLng searchedLocation = LatLng(latitude, longitude);

          setState(() {
            _markers.clear();
            _markers.add(
              Marker(
                point: searchedLocation,
                width: 30.0,
                height: 30.0,
                child: const Icon(Icons.location_pin, color: Colors.red, size: 30),
              ),
            );
            _mapController.move(searchedLocation, _currentZoom);
            _currentLocation = searchedLocation;
            _saveMapState(); // Save the new search location and zoom state
          });
        } else {
          print("No results found for query: $query");
        }
      } else {
        print("Failed to fetch location: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching location: $e");
    }
  }

  void _zoomIn() {
    setState(() {
      _currentZoom += 1;
      _mapController.move(_mapController.camera.center, _currentZoom);
      _saveMapState(); // Save the updated zoom state
    });
  }

  void _zoomOut() {
    setState(() {
      _currentZoom -= 1;
      _mapController.move(_mapController.camera.center, _currentZoom);
      _saveMapState(); // Save the updated zoom state
    });
  }

  // Method to move the map to the current location
  void _goToCurrentLocation() {
    _getCurrentLocation(); // Re-fetch and move to the current location
  }

  @override
  void dispose() {
    super.dispose();
    _saveMapState(); // Ensure map state is saved when leaving screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Outdoor Navigation"),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: _currentZoom,
              onTap: (tapPosition, latLng) {
                print("Map tapped at: $latLng");
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileStyles[_selectedStyle]! ,
                subdomains: _selectedStyle == 'Satellite' ? [] : ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.app',
              ),
              MarkerLayer(markers: _markers),
            ],
          ),

          // 🔍 Search Bar
          Positioned(
            top: 10,
            left: 15,
            right: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search location...",
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      _searchLocation(_searchController.text);
                    },
                  ),
                ),
                onSubmitted: _searchLocation,
              ),
            ),
          ),

          // 🎨 Theme Dropdown
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStyle,
                  items: _tileStyles.keys.map((style) {
                    return DropdownMenuItem(
                      value: style,
                      child: Text(style),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStyle = value!;
                    });
                  },
                ),
              ),
            ),
          ),

          // ➕➖ Zoom buttons
          Positioned(
            bottom: 20,
            right: 10,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "zoomIn",
                  mini: true,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: "zoomOut",
                  mini: true,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          // 🧭 Current Location Button
          Positioned(
            bottom: 100,
            right: 10,
            child: FloatingActionButton(
              heroTag: "currentLocation",
              onPressed: _goToCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }
}
