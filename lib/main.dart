import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Karta')),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: LatLng(45.8131, 15.9772),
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
          MarkerLayer(
            markers: [
              for (final poi in _pois)
                Marker(
                  point: poi.position,
                  width: 44,
                  height: 44,
                  child:GestureDetector(
                    onTap: () => onMarkerTap(poi),
                    child: Icon(
                      Icons.location_on,
                      size: 44,
                      color: poi.custom ? Colors.orange : Colors.red,
                    ),
                  ),
                  )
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