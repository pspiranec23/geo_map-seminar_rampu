# Mape i geolokacijske usluge u Flutteru

Seminarski rad iz kolegija Razvoj aplikacija za mobilne i pametne uređaje.

Autor: Pavo Špiranec

Aplikacija prikazuje kako u Flutteru dodati interaktivnu kartu, točke interesa (POI) i grafičke elemente te kako od korisnika zatražiti dozvolu za korištenje lokacije.

## Pokretanje

Potreban je Flutter SDK i Android emulator (ili mobitel) s uključenom lokacijom. Zahtjev za dozvolu lokacije najbolje je isprobati na Androidu, jer u web pregledniku dozvolu traži sam preglednik.

Kloniraj repozitorij, otvori njegovu glavnu mapu u Android Studiju i u terminalu pokreni:

```
flutter pub get
flutter run
```

`flutter pub get` dohvaća ovisnosti iz `pubspec.yaml`, a `flutter run` pokreće aplikaciju na odabranom uređaju.

## Primjeri

| # | Primjer | Što prikazuje | Glavne datoteke | Commit |
|---|---------|---------------|-----------------|--------|
| 1 | Prikaz karte | Karta s OpenStreetMap pločicama i atribucijom | `main.dart`, `AndroidManifest.xml` | [Pogledaj korak 1](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/3d241885648e312b0499ec5c84e31e7fcc8055da) |
| 2 | Točke interesa | Model `Poi` i markeri na karti | `main.dart` | [Pogledaj korak 2](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/49b7b4f818ac36a65fdebaa088ff0a9d1f21680b) |
| 3 | Korisničke akcije | Klik na marker (detalji) i klik na kartu (novi marker) | `main.dart` | [Pogledaj korak 3](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/34f0379682b5bfb8ed57d79064f1dd6cdb960900) |
| 4 | Grafički elementi | Linija i krug na karti | `main.dart` | [Pogledaj korak 4](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/9539105f604ba0e4878511c90b5ec5d82b15697d) |
| 5 | Zumiranje | Gumbi za približavanje i udaljavanje | `main.dart` | [Pogledaj korak 5](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/59c2f262715bdd9b61be1ae7adbde4fd8f374506) |
| 6 | Dozvola za lokaciju | Zahtjev za dozvolu i prikaz položaja korisnika | `main.dart`, `AndroidManifest.xml`, `pubspec.yaml` | [Pogledaj korak 6](https://github.com/pspiranec23/geo_map-seminar_rampu/commit/c5398b41e872d600990b5584b3515e10d269f8cb) |


### 1. Prikaz karte

U `pubspec.yaml` dodaj pakete `flutter_map` i `latlong2` (`flutter pub add flutter_map latlong2`). U `android/app/src/main/AndroidManifest.xml` iznad taga `<application>` dodaj dozvolu za internet, jer se pločice karte dohvaćaju s mreže:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Widget `FlutterMap` prima početno središte i zoom u `MapOptions`, a sadržaj se slaže u slojevima (`children`). `TileLayer` crta podlogu karte. Parametar `userAgentPackageName` identificira aplikaciju prema OpenStreetMap poslužitelju. Atribucija je obavezna prema licenci OpenStreetMapa.

```dart
FlutterMap(
  options: const MapOptions(
    initialCenter: LatLng(45.8131, 15.9772),
    initialZoom: 12,
  ),
  children: [
    TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.example.rampu',
    ),
    ExpandableAttributionLayer(
      expandedBuilder: (context) =>
          const Text('© OpenStreetMap contributors'),
    ),
  ],
)
```

<img src="https://github.com/user-attachments/assets/64c72275-032b-43b9-979e-6c5c10b70e89" width="250"/>


### 2. Točke interesa

Točka interesa opisana je klasom `Poi` s nazivom, opisom i koordinatama. Popis točaka čuva se u stanju widgeta (`StatefulWidget`), a `MarkerLayer` za svaki `Poi` crta jedan `Marker` na njegovim koordinatama.

```dart
class Poi {
  final String name;
  final String description;
  final LatLng position;

  Poi(this.name, this.description, this.position);
}
```

```dart
MarkerLayer(
  markers: [
    for (final poi in _pois)
      Marker(
        point: poi.position,
        width: 44,
        height: 44,
        child: const Icon(Icons.location_on, size: 44, color: Colors.red),
      ),
  ],
)
```

Redoslijed slojeva u `children` je bitan: sloj koji je kasnije na popisu crta se iznad prethodnih.

<img src="https://github.com/user-attachments/assets/d76efcc3-084c-4cf1-a6b7-9654ac7a2de8" width="250"/>


### 3. Korisničke akcije: klik na marker i na kartu

Klasi `Poi` dodaj polje `custom` kojim se razlikuju ugrađeni i korisnikovi markeri. Klik na kartu hvata `MapOptions.onTap` i dodaje novi `Poi` na dodirnutu točku. Klik na marker hvata `GestureDetector` oko ikone i otvara donji prozor (`showModalBottomSheet`) s nazivom i opisom točke. Gumb Zumiraj pomiče kartu pomoću `MapController`, a Obriši se prikazuje samo za korisnikove markere.

```dart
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
```

```dart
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
)
```

| Klik na kartu | Klik na marker |
|----------------|---------------|
| <img src="https://github.com/user-attachments/assets/3a5b3e46-e105-4b0d-9427-d289c068d1cf" width="250"/>| <img src="https://github.com/user-attachments/assets/4098050c-518d-494b-b41f-f16c5d3c530b" width="250"/> |

### 4. Grafički elementi: linija i krug

Na kartu se uz markere mogu crtati i drugi elementi, svaki kao zaseban sloj. `PolylineLayer` crta liniju kroz popis točaka (npr. rutu), a `CircleLayer` krug. Kad je `useRadiusInMeter` uključen, radijus je u stvarnim metrima pa krug prati zoom karte. Linija spaja samo ugrađene točke.

```dart
PolylineLayer(
  polylines: [
    Polyline(
      points: _pois.where((p) => !p.custom).map((p) => p.position).toList(),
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
```

Slojeve treba postaviti ispod `MarkerLayer`-a, da markeri ostanu klikabilni.

### 5. Zumiranje

Zumiranje gumbima koristi isti `MapController` kao i gumb Zumiraj iz koraka 3. `camera` vraća trenutno stanje karte (središte i zoom), a `move` pomiče kameru. Svaki gumb mora imati jedinstveni `heroTag`.

```dart
FloatingActionButton.small(
  heroTag: 'zoomIn',
  onPressed: () => _mapController.move(
    _mapController.camera.center,
    _mapController.camera.zoom + 1,
  ),
  child: const Icon(Icons.add),
),
```
<img src="https://github.com/user-attachments/assets/0a6e3adc-8dcf-40a9-a048-c5ab48ae423e" width="90"/>


### 6. Dozvola za lokaciju

Dodaj paket `geolocator` (`flutter pub add geolocator`). U `AndroidManifest.xml` dodaj dozvole za preciznu i približnu lokaciju:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

Metoda `_locateUser` radi redom: provjerava je li servis lokacije uključen, čita status dozvole, po potrebi prikazuje sistemski dijalog i obrađuje odbijanje. Ako je dozvola trajno odbijena (`deniedForever`), dijalog se više ne prikazuje pa se korisnika upućuje u postavke aplikacije. Kad je dozvola odobrena, dohvaća se položaj, pomiče se karta te se crtaju plavi marker i krug radijusa 200 m.

```dart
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
```

| Gumb za lokaciju | Zahtjev za dozvolu |
|------------------|--------------------|
| <img src="https://github.com/user-attachments/assets/62e92435-9c56-4348-8b9b-672faae56e92" alt="Gumb za lokaciju" width="90"> | <img src="https://github.com/user-attachments/assets/f823fcd2-2d26-4505-9d53-6e6ad6ee7c92" alt="Dijalog za dozvolu" width="250"> |

## Korišteni paketi i izvori

- [flutter_map – dokumentacija](https://docs.fleaflet.dev)
- [flutter_map – pub.dev](https://pub.dev/packages/flutter_map)
- [latlong2 – pub.dev](https://pub.dev/packages/latlong2)
- [geolocator – pub.dev](https://pub.dev/packages/geolocator)
- [OpenStreetMap – Tile Usage Policy](https://operations.osmfoundation.org/policies/tiles/)
- [OpenStreetMap – autorska prava i atribucija](https://www.openstreetmap.org/copyright)
- [Android – Request location permissions](https://developer.android.com/develop/sensors-and-location/location/permissions)
- [Flutter dokumentacija](https://docs.flutter.dev)

Podaci karte: © OpenStreetMap contributors.
