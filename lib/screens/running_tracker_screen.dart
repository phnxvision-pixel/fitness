import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latLng;
import 'package:geolocator/geolocator.dart';
import '../utils/shared_import.dart' hide Position, Marker;

class RunningTrackerScreen extends StatefulWidget {
  static String tag = '/RunningTrackerScreen';

  @override
  _RunningTrackerScreenState createState() => _RunningTrackerScreenState();
}

class _RunningTrackerScreenState extends State<RunningTrackerScreen> {
  MapController mapController = MapController();
  List<latLng.LatLng> routePoints = [];
  bool isRunning = false;
  StreamSubscription<Position>? positionStream;
  double totalDistance = 0.0;
  DateTime? startTime;
  Timer? timer;
  String elapsedTime = "00:00:00";

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      toast('Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        toast('Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      toast(
          'Location permissions are permanently denied, we cannot request permissions.');
      return;
    }

    _getCurrentLocation();
  }

  void _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      mapController.move(
          latLng.LatLng(position.latitude, position.longitude), 15);
    } catch (e) {
      if (kDebugMode) {
        print("Error getting location: $e");
      }
    }
  }

  void startRun() {
    setState(() {
      isRunning = true;
      routePoints.clear();
      totalDistance = 0.0;
      startTime = DateTime.now();
    });

    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        final now = DateTime.now();
        final duration = now.difference(startTime!);
        elapsedTime = _formatDuration(duration);
      });
    });

    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position position) {
      setState(() {
        latLng.LatLng newPoint =
            latLng.LatLng(position.latitude, position.longitude);
        if (routePoints.isNotEmpty) {
          totalDistance += Geolocator.distanceBetween(
            routePoints.last.latitude,
            routePoints.last.longitude,
            newPoint.latitude,
            newPoint.longitude,
          );
        }
        routePoints.add(newPoint);
        mapController.move(newPoint, 16);
      });
    });
  }

  void stopRun() {
    setState(() {
      isRunning = false;
    });
    positionStream?.cancel();
    timer?.cancel();

    showConfirmDialogCustom(context,
        title: "Run Finished",
        subTitle:
            "Distance: ${(totalDistance / 1000).toStringAsFixed(2)} km\nTime: $elapsedTime",
        positiveText: "Save",
        negativeText: "Discard", onAccept: (c) {
      finish(context);
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  void dispose() {
    positionStream?.cancel();
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget("Running Tracker", context: context),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter:
                  latLng.LatLng(51.1657, 10.4515), // Center of Germany
              initialZoom: 6.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.mighty.fitness',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routePoints,
                    strokeWidth: 4.0,
                    color: primaryColor,
                  ),
                ],
              ),
              if (routePoints.isNotEmpty)
                MarkerLayer(markers: [
                  Marker(
                    point: routePoints.last,
                    width: 40,
                    height: 40,
                    child:
                        Icon(Icons.location_on, color: primaryColor, size: 40),
                  )
                ])
            ],
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: boxDecorationWithRoundedCorners(
                backgroundColor:
                    appStore.isDarkMode ? cardDarkColor : whiteColor,
                borderRadius: radius(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text("Distance", style: secondaryTextStyle()),
                          Text(
                              "${(totalDistance / 1000).toStringAsFixed(2)} km",
                              style: boldTextStyle(size: 20)),
                        ],
                      ),
                      Column(
                        children: [
                          Text("Time", style: secondaryTextStyle()),
                          Text(elapsedTime, style: boldTextStyle(size: 20)),
                        ],
                      ),
                    ],
                  ),
                  16.height,
                  AppButton(
                    text: isRunning ? "Stop Run" : "Start Run",
                    width: context.width(),
                    color: isRunning ? Colors.red : primaryColor,
                    onTap: () {
                      if (isRunning) {
                        stopRun();
                      } else {
                        startRun();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
