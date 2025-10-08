import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const String envFileName = String.fromEnvironment(
  "ENV_FILE_NAME",
  defaultValue: '.env.dev',
);

// 2. La ruta completa del archivo, ahora es dinamica
// Asumimos que todos los archivos .env, estan en 'assets:'
final String _currentEnv = 'assets/$envFileName';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print("naty $_currentEnv");
  await dotenv.load(fileName: _currentEnv);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mapa Android',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MapaPage(),
    );
  }
}

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  late GoogleMapController mapController;
  int _markerCounter = 0; 

  final double cameraLat = double.tryParse(dotenv.env['CAMERA_LATITUDE'] ?? '') ?? 0;
  final double cameraLng = double.tryParse(dotenv.env['CAMERA_LONGITUDE'] ?? '') ?? 0;

  late final CameraPosition _initialPosition = CameraPosition(
    target: LatLng(cameraLat, cameraLng),
    zoom: 5,
  );

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();

    double homeLat = double.tryParse(dotenv.env['HOME_LATITUDE'] ?? '') ?? 0;
    double homeLng = double.tryParse(dotenv.env['HOME_LONGITUDE'] ?? '') ?? 0;
    double workLat = double.tryParse(dotenv.env['WORK_LATITUDE'] ?? '') ?? 0;
    double workLng = double.tryParse(dotenv.env['WORK_LONGITUDE'] ?? '') ?? 0;

    _markers.add(
      Marker(
        markerId: const MarkerId('lapaz'),
        position: LatLng(homeLat, homeLng),
        infoWindow: const InfoWindow(title: 'La Paz'),
      ),
    );

    _markers.add(
      Marker(
        markerId: const MarkerId('lima'),
        position: LatLng(workLat, workLng),
        infoWindow: const InfoWindow(title: 'Lima'),
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _onMapTapped(LatLng position) {
    setState(() {
      _markerCounter++;
      _markers.add(
        Marker(
          markerId: MarkerId('user_marker_$_markerCounter'),
          position: position,
          infoWindow: InfoWindow(
            title: 'Marcador $_markerCounter',
            snippet: '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    });

    // Opcional: Mostrar coordenadas en consola
    print('Nuevo marcador en: ${position.latitude}, ${position.longitude}');
  }

  // Método para limpiar todos los marcadores agregados por el usuario
  void _clearUserMarkers() {
    setState(() {
      _markers.removeWhere((marker) => marker.markerId.value.startsWith('user_marker_'));
      _markerCounter = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa con Google Maps'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _clearUserMarkers,
            tooltip: 'Limpiar marcadores',
          ),
        ],
      ),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: _initialPosition,
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        onTap: _onMapTapped, // ← Aquí se agrega la funcionalidad
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _clearUserMarkers,
        child: const Icon(Icons.delete),
        tooltip: 'Limpiar marcadores',
      ),
    );
  }
}