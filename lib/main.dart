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

  Poi(this.name, this.description, this.position);
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<Poi> _pois = [
    Poi('Trg bana Jelačića', 'Glavni gradski trg u Zagrebu.',
        const LatLng(45.8131, 15.9772)),
    Poi('Katedrala', 'Zagrebačka katedrala, Kaptol.',
        const LatLng(45.8147, 15.9792)),
    Poi('Arena Centar', 'Trgovački centar, Novi Zagreb.',
        const LatLng(45.7790, 15.9440))
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Karta')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(45.8131, 15.9772),
          initialZoom: 12,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.rampu',
          ),
          MarkerLayer(
            markers: [
              for (final poi in _pois)
                Marker(
                  point: poi.position,
                  width: 44,
                  height: 44,
                  child: const Icon(
                    Icons.location_on,
                    size: 44,
                    color: Colors.red,
                  ),
                ),
            ],
          ),

          ExpandableAttributionLayer(
            expandedBuilder: (context) =>
            const Text('© OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }
}