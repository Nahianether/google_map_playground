import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/google_maps_service.dart';
import 'google_maps_provider.dart';

class MapState {
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final Position? currentPosition;
  final DirectionsRoute? currentRoute;
  final LatLng? selectedDestination;
  final bool isLoading;

  const MapState({
    this.markers = const {},
    this.polylines = const {},
    this.currentPosition,
    this.currentRoute,
    this.selectedDestination,
    this.isLoading = false,
  });

  MapState copyWith({
    Set<Marker>? markers,
    Set<Polyline>? polylines,
    Position? currentPosition,
    DirectionsRoute? currentRoute,
    LatLng? selectedDestination,
    bool? isLoading,
  }) {
    return MapState(
      markers: markers ?? this.markers,
      polylines: polylines ?? this.polylines,
      currentPosition: currentPosition ?? this.currentPosition,
      currentRoute: currentRoute ?? this.currentRoute,
      selectedDestination: selectedDestination ?? this.selectedDestination,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MapStateNotifier extends StateNotifier<MapState> {
  MapStateNotifier(this._ref) : super(const MapState());

  final Ref _ref;

  GoogleMapsService get _googleMapsService => _ref.read(googleMapsServiceProvider);

  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true);

    try {
      PermissionStatus permission = await Permission.location.status;
      if (permission.isDenied) {
        permission = await Permission.location.request();
      }

      if (permission.isGranted) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        final newMarkers = Set<Marker>.from(state.markers);
        newMarkers.removeWhere((marker) => marker.markerId.value == 'current_location');
        newMarkers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: LatLng(position.latitude, position.longitude),
            infoWindow: const InfoWindow(
              title: 'Current Location',
              snippet: 'You are here',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
          ),
        );

        state = state.copyWith(
          currentPosition: position,
          markers: newMarkers,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<PlaceDetails?> selectPlace(PlacePrediction prediction) async {
    state = state.copyWith(isLoading: true);

    try {
      final placeDetails = await _googleMapsService.getPlaceDetails(prediction.placeId);
      if (placeDetails != null) {
        final newMarkers = Set<Marker>.from(state.markers);
        newMarkers.add(
          Marker(
            markerId: MarkerId('place_${prediction.placeId}'),
            position: placeDetails.location,
            infoWindow: InfoWindow(
              title: placeDetails.name,
              snippet: placeDetails.formattedAddress,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        );

        state = state.copyWith(
          markers: newMarkers,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      
      return placeDetails;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> getDirections(LatLng origin, LatLng destination) async {
    state = state.copyWith(isLoading: true);

    try {
      final directionsResult = await _googleMapsService.getDirections(origin, destination);
      if (directionsResult != null && directionsResult.routes.isNotEmpty) {
        final route = directionsResult.routes.first;
        
        final newPolylines = Set<Polyline>.from(state.polylines);
        newPolylines.removeWhere((polyline) => polyline.polylineId.value == 'route');
        newPolylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: route.polylinePoints,
            color: Colors.blue,
            width: 5,
          ),
        );

        state = state.copyWith(
          currentRoute: route,
          selectedDestination: destination,
          polylines: newPolylines,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> findNearbyPlaces(LatLng location, String type) async {
    state = state.copyWith(isLoading: true);

    try {
      final nearbyPlaces = await _googleMapsService.getNearbyPlaces(location, type);
      
      final newMarkers = Set<Marker>.from(state.markers);
      
      // Remove existing nearby markers
      newMarkers.removeWhere((marker) => marker.markerId.value.startsWith('nearby_'));
      
      for (final place in nearbyPlaces.take(10)) {
        newMarkers.add(
          Marker(
            markerId: MarkerId('nearby_${place.placeId}'),
            position: place.location,
            infoWindow: InfoWindow(
              title: place.name,
              snippet: '${place.rating ?? 'No rating'} ⭐',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueOrange,
            ),
          ),
        );
      }

      state = state.copyWith(
        markers: newMarkers,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> addMarkerFromTap(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String address = placemarks.isNotEmpty
          ? '${placemarks.first.street}, ${placemarks.first.locality}'
          : 'Unknown location';

      final newMarkers = Set<Marker>.from(state.markers);
      newMarkers.add(
        Marker(
          markerId: MarkerId('tap_${DateTime.now().millisecondsSinceEpoch}'),
          position: position,
          infoWindow: InfoWindow(
            title: 'Tapped Location',
            snippet: address,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );

      state = state.copyWith(markers: newMarkers);
    } catch (e) {
      rethrow;
    }
  }

  void clearMarkers() {
    state = state.copyWith(
      markers: const {},
      polylines: const {},
      currentRoute: null,
      selectedDestination: null,
    );
  }

  void clearRoute() {
    state = state.copyWith(
      polylines: const {},
      currentRoute: null,
      selectedDestination: null,
    );
  }
}

final mapStateProvider = StateNotifierProvider<MapStateNotifier, MapState>((ref) {
  return MapStateNotifier(ref);
});