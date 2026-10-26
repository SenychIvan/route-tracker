import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/route_point.dart';
import '../patterns/tracking_state.dart';

class TrackingService {
  final List<RoutePoint> _routePoints = [];

  double _distanceMeters = 0;

  TrackingState _state =
      const IdleTrackingState();

  List<RoutePoint> get routePoints =>
      List.unmodifiable(_routePoints);

  double get distanceMeters =>
      _distanceMeters;

  TrackingState get state =>
      _state;

  bool get isTracking =>
      _state.isTracking;

  bool get isPaused =>
      _state.isPaused;

  String get stateName =>
      _state.name;

  // =========================================================
  // START
  // =========================================================

  void start(
    Position position,
  ) {
    final nextState =
        _state.start();

    // Якщо поточний стан не дозволяє старт,
    // стан не зміниться.
    if (identical(
      nextState,
      _state,
    )) {
      return;
    }

    _routePoints.clear();

    _distanceMeters = 0;

    _routePoints.add(
      _createRoutePoint(
        position,
      ),
    );

    _state =
        nextState;
  }

  // =========================================================
  // ADD POSITION
  // =========================================================

  void addPosition(
    Position position,
  ) {
    // State визначає, чи можна зараз
    // записувати GPS-точки.
    if (!_state.canRecordPosition) {
      return;
    }

    final newPoint =
        _createRoutePoint(
      position,
    );

    if (_routePoints.isNotEmpty) {
      final previousPoint =
          _routePoints.last;

      final distance =
          Geolocator.distanceBetween(
        previousPoint.latitude,
        previousPoint.longitude,
        newPoint.latitude,
        newPoint.longitude,
      );

      _distanceMeters +=
          distance;
    }

    _routePoints.add(
      newPoint,
    );
  }

  // =========================================================
  // PAUSE
  // =========================================================

  void pause() {
    _state =
        _state.pause();
  }

  // =========================================================
  // RESUME
  // =========================================================

  /// Викликається після паузи.
  ///
  /// Поточна позиція стає новою стартовою
  /// точкою, але відстань, пройдена під час
  /// паузи, не додається.
  void resumeAt(
    Position position,
  ) {
    if (!_state.isPaused) {
      return;
    }

    if (_routePoints.isEmpty) {
      _routePoints.add(
        _createRoutePoint(
          position,
        ),
      );

      _state =
          _state.resume();

      return;
    }

    final currentPoint =
        LatLng(
      position.latitude,
      position.longitude,
    );

    final lastPoint =
        _routePoints.last.position;

    if (currentPoint.latitude !=
            lastPoint.latitude ||
        currentPoint.longitude !=
            lastPoint.longitude) {
      _routePoints.add(
        _createRoutePoint(
          position,
        ),
      );
    }

    _state =
        _state.resume();
  }

  // =========================================================
  // FINISH
  // =========================================================

  void finish() {
    _state =
        _state.finish();
  }

  // =========================================================
  // RESET
  // =========================================================

  void reset() {
    _routePoints.clear();

    _distanceMeters = 0;

    _state =
        const IdleTrackingState();
  }

  // =========================================================
  // ROUTE POINT
  // =========================================================

  RoutePoint _createRoutePoint(
    Position position,
  ) {
    return RoutePoint(
      position:
          LatLng(
        position.latitude,
        position.longitude,
      ),
      recordedAt:
          DateTime.now(),
      accuracy:
          position.accuracy,
    );
  }
}
