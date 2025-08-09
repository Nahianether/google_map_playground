import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/google_maps_service.dart';
import 'google_maps_provider.dart';

class ToolsState {
  final String elevationResult;
  final String timeZoneResult;
  final String distanceMatrixResult;
  final List<LatLng> pathPoints;
  final List<LatLng> snappedPoints;
  final bool isLoading;

  const ToolsState({
    this.elevationResult = '',
    this.timeZoneResult = '',
    this.distanceMatrixResult = '',
    this.pathPoints = const [],
    this.snappedPoints = const [],
    this.isLoading = false,
  });

  ToolsState copyWith({
    String? elevationResult,
    String? timeZoneResult,
    String? distanceMatrixResult,
    List<LatLng>? pathPoints,
    List<LatLng>? snappedPoints,
    bool? isLoading,
  }) {
    return ToolsState(
      elevationResult: elevationResult ?? this.elevationResult,
      timeZoneResult: timeZoneResult ?? this.timeZoneResult,
      distanceMatrixResult: distanceMatrixResult ?? this.distanceMatrixResult,
      pathPoints: pathPoints ?? this.pathPoints,
      snappedPoints: snappedPoints ?? this.snappedPoints,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ToolsStateNotifier extends StateNotifier<ToolsState> {
  ToolsStateNotifier(this._ref) : super(const ToolsState());

  final Ref _ref;

  GoogleMapsService get _googleMapsService => _ref.read(googleMapsServiceProvider);

  Future<void> getElevation(LatLng location) async {
    state = state.copyWith(isLoading: true, elevationResult: '');

    try {
      final elevationResults = await _googleMapsService.getElevation([location]);
      
      if (elevationResults.isNotEmpty) {
        final result = elevationResults.first;
        state = state.copyWith(
          elevationResult: 'Elevation: ${result.elevation.toStringAsFixed(2)}m\n'
                          'Resolution: ${result.resolution.toStringAsFixed(2)}m',
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          elevationResult: 'No elevation data available',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        elevationResult: 'Error: $e',
        isLoading: false,
      );
    }
  }

  Future<void> getTimeZone(LatLng location) async {
    state = state.copyWith(isLoading: true, timeZoneResult: '');

    try {
      final timeZoneResult = await _googleMapsService.getTimeZone(location);
      
      if (timeZoneResult != null) {
        state = state.copyWith(
          timeZoneResult: 'Time Zone: ${timeZoneResult.timeZoneName}\n'
                        'Time Zone ID: ${timeZoneResult.timeZoneId}\n'
                        'Local Time: ${timeZoneResult.getLocalTime().toString()}',
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          timeZoneResult: 'No timezone data available',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        timeZoneResult: 'Error: $e',
        isLoading: false,
      );
    }
  }

  Future<void> getDistanceMatrix(LatLng origin) async {
    state = state.copyWith(isLoading: true, distanceMatrixResult: '');

    try {
      const googlePlex = LatLng(37.42796133580664, -122.085749655962);
      final distanceMatrixResult = await _googleMapsService.getDistanceMatrix(
        [origin],
        [googlePlex],
      );
      
      if (distanceMatrixResult != null && distanceMatrixResult.rows.isNotEmpty) {
        final element = distanceMatrixResult.rows.first.elements.first;
        state = state.copyWith(
          distanceMatrixResult: 'Distance to Google Plex:\n'
                               'Distance: ${element.distance}\n'
                               'Duration: ${element.duration}\n'
                               'Status: ${element.status}',
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          distanceMatrixResult: 'No distance data available',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        distanceMatrixResult: 'Error: $e',
        isLoading: false,
      );
    }
  }

  void addPointToPath(LatLng location) {
    final newPath = [...state.pathPoints, location];
    state = state.copyWith(pathPoints: newPath);
  }

  Future<void> snapToRoads() async {
    if (state.pathPoints.isEmpty) return;

    state = state.copyWith(isLoading: true);

    try {
      final snappedPoints = await _googleMapsService.snapToRoads(state.pathPoints);
      
      state = state.copyWith(
        snappedPoints: snappedPoints,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  void clearPath() {
    state = state.copyWith(
      pathPoints: const [],
      snappedPoints: const [],
    );
  }
}

final toolsStateProvider = StateNotifierProvider<ToolsStateNotifier, ToolsState>((ref) {
  return ToolsStateNotifier(ref);
});