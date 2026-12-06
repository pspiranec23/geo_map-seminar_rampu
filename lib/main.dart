import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geo seminar',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const MapScreen(),
    );
  }
}

class Poi {
  final String name;
  final String description;
  final LatLng position;
  final bool custom;

  Poi(this.name, this.description, this.position, {this.custom = false});
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _userPosition; // null dok korisnik ne odobri lokaciju
  final List<Poi> _pois = [
    Poi('Trg bana Jelačića', 'Glavni gradski trg u Zagrebu.',
        const LatLng(45.8131, 15.9772)),
    Poi('Katedrala', 'Zagrebačka katedrala, Kaptol.',
        const LatLng(45.8147, 15.9792)),
    Poi('Arena Centar', 'Trgovački centar, Novi Zagreb.',
        const LatLng(45.7790, 15.9440)),
  ];

  void onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _pois.add(Poi(
        'Moja točka ${_pois.where((p) => p.custom).length + 1}',
        'Lat: ${point.latitude.toStringAsFixed(5)}, '
            'Lng: ${point.longitude.toStringAsFixed(5)}',
        point,
        custom: true,
      ));
    });
  }

  void onMarkerTap(Poi poi) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(poi.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(poi.description),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _mapController.move(poi.position, 17);
                  },
                  icon: const Icon(Icons.zoom_in),
                  label: const Text('Zumiraj'),
                ),
                const SizedBox(width: 12),
                if (poi.custom)
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _pois.remove(poi));
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Obriši'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _locateUser() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack('Servis lokacije je isključen.',
          actionLabel: 'Uključi', onAction: Geolocator.openLocationSettings);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnack('Dozvola za lokaciju je odbijena.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnack('Dozvola je trajno odbijena. Omogući je u postavkama.',
          actionLabel: 'Postavke', onAction: Geolocator.openAppSettings);
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    final latLng = LatLng(position.latitude, position.longitude);
    setState(() => _userPosition = latLng);
    _mapController.move(latLng, 15);
  }

  void _showSnack(String text, {String? actionLabel, VoidCallback? onAction}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Karta')),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: const LatLng(45.8131, 15.9772),
          initialZoom: 12,
          onTap: onMapTap,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.rampu',
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: _pois
                    .where((p) => !p.custom)
                    .map((p) => p.position)
                    .toList(),
                strokeWidth: 4,
                color: Colors.teal,
              ),
            ],
          ),
          CircleLayer(
            circles: [
              CircleMarker(
                point: _pois.first.position,
                radius: 500,
                useRadiusInMeter: true,
                color: Colors.blue.withValues(alpha: 0.2),
                borderColor: Colors.blue,
                borderStrokeWidth: 2,
              ),
            ],
          ),
          if (_userPosition != null)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: _userPosition!,
                  radius: 200,
                  useRadiusInMeter: true,
                  color: Colors.green.withValues(alpha: 0.2),
                  borderColor: Colors.green,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
          MarkerLayer(
            markers: [
              for (final poi in _pois)
                Marker(
                  point: poi.position,
                  width: 44,
                  height: 44,
                  child: GestureDetector(
                    onTap: () => onMarkerTap(poi),
                    child: Icon(
                      Icons.location_on,
                      size: 44,
                      color: poi.custom ? Colors.orange : Colors.red,
                    ),
                  ),
                ),
              if (_userPosition != null)
                Marker(
                  point: _userPosition!,
                  width: 24,
                  height: 24,
                  child: const Icon(Icons.my_location, color: Colors.blue),
                ),
            ],
          ),
          ExpandableAttributionLayer(
            expandedBuilder: (context) =>
            const Text('© OpenStreetMap contributors'),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'locate',
            onPressed: _locateUser,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'zoomIn',
            onPressed: () => _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom + 1,
            ),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'zoomOut',
            onPressed: () => _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom - 1,
            ),
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}
