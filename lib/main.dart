import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OSM Location Tracker',
      theme: ThemeData(useMaterial3: true, primarySwatch: Colors.green),
      home: const MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // ตัวควบคุมแผนที่ OSM
  final MapController _mapController = MapController();
  
  // พิกัดเริ่มต้น (กรุงเทพฯ)
  LatLng _currentPosition = const LatLng(13.7563, 100.5018);
  
  double _accuracyMeters = 0.0;

  bool _useAltLayer = false;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  /// ฟังก์ชันสำหรับขอสิทธิ์และดึงตำแหน่งปัจจุบัน
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition();
    
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
      _accuracyMeters = position.accuracy;
      _isLoading = false;
    });

    // เลื่อนแผนที่ไปยังตำแหน่งปัจจุบัน
    _mapController.move(_currentPosition, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OpenStreetMap & GPS')),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _currentPosition,
          initialZoom: 13.0,
        ),
        children: [
          // ชั้นของแผนที่ (ดึงจาก OSM)
          TileLayer(
            urlTemplate: _useAltLayer
                ? 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png'
                : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: _useAltLayer ? const ['a', 'b', 'c'] : const [],
            userAgentPackageName: 'com.example.app',
          ),
          // à¸§à¸‡à¸à¸¥à¸¡à¹à¸ªà¸”à¸‡à¸£à¸±à¸¨à¸¡à¸µ accuracy
          if (_accuracyMeters > 0)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: _currentPosition,
                  radius: _accuracyMeters,
                  useRadiusInMeter: true,
                  color: Colors.blue.withOpacity(0.15),
                  borderStrokeWidth: 2,
                  borderColor: Colors.blue.withOpacity(0.6),
                ),
              ],
            ),
          // ชั้นของหมุด (Markers)
          MarkerLayer(
            markers: [
              Marker(
                point: _currentPosition,
                width: 80,
                height: 80,
                child: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'locate',
            onPressed: _determinePosition,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'layer',
            onPressed: () {
              setState(() {
                _useAltLayer = !_useAltLayer;
              });
            },
            child: const Icon(Icons.layers),
          ),
        ],
      ),
    );
  }
}
