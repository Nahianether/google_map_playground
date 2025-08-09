import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/google_maps_service.dart';
import '../widgets/place_search_widget.dart';
import '../widgets/place_details_sheet.dart';
import '../widgets/directions_info_panel.dart';
import '../widgets/floating_panel.dart';
import '../providers/map_state_provider.dart';
import '../providers/google_maps_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  
  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCurrentLocation();
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      await ref.read(mapStateProvider.notifier).getCurrentLocation();
      
      final mapState = ref.read(mapStateProvider);
      if (mapState.currentPosition != null) {
        final GoogleMapController controller = await _controller.future;
        await controller.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(
                mapState.currentPosition!.latitude, 
                mapState.currentPosition!.longitude
              ),
              zoom: 16,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> _onPlaceSelected(PlacePrediction prediction) async {
    try {
      final placeDetails = await ref.read(mapStateProvider.notifier).selectPlace(prediction);
      if (placeDetails != null) {
        final GoogleMapController controller = await _controller.future;
        await controller.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: placeDetails.location,
              zoom: 16,
            ),
          ),
        );
        
        await _showPlaceDetails(placeDetails);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading place details: $e')),
        );
      }
    }
  }

  Future<void> _showPlaceDetails(PlaceDetails placeDetails) async {
    final result = await PlaceDetailsSheet.show(context, placeDetails);
    
    final mapState = ref.read(mapStateProvider);
    if (result == 'directions' && mapState.currentPosition != null) {
      await _getDirections(
        LatLng(mapState.currentPosition!.latitude, mapState.currentPosition!.longitude),
        placeDetails.location,
      );
    } else if (result == 'nearby') {
      await _findNearbyPlaces(placeDetails.location, 'restaurant');
    }
  }

  Future<void> _getDirections(LatLng origin, LatLng destination) async {
    try {
      await ref.read(mapStateProvider.notifier).getDirections(origin, destination);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting directions: $e')),
        );
      }
    }
  }

  Future<void> _findNearbyPlaces(LatLng location, String type) async {
    try {
      await ref.read(mapStateProvider.notifier).findNearbyPlaces(location, type);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error finding nearby places: $e')),
        );
      }
    }
  }

  void _onMapTapped(LatLng position) async {
    try {
      await ref.read(mapStateProvider.notifier).addMarkerFromTap(position);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting address: $e')),
        );
      }
    }
  }

  void _clearMarkers() {
    ref.read(mapStateProvider.notifier).clearMarkers();
  }

  void _clearRoute() {
    ref.read(mapStateProvider.notifier).clearRoute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Maps Playground'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'clear_markers':
                  _clearMarkers();
                  break;
                case 'clear_route':
                  _clearRoute();
                  break;
                case 'find_gas_stations':
                  final mapState = ref.read(mapStateProvider);
                  if (mapState.currentPosition != null) {
                    _findNearbyPlaces(
                      LatLng(mapState.currentPosition!.latitude, mapState.currentPosition!.longitude),
                      'gas_station',
                    );
                  }
                  break;
                case 'find_restaurants':
                  final mapState = ref.read(mapStateProvider);
                  if (mapState.currentPosition != null) {
                    _findNearbyPlaces(
                      LatLng(mapState.currentPosition!.latitude, mapState.currentPosition!.longitude),
                      'restaurant',
                    );
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_markers',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 8),
                    Text('Clear Markers'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_route',
                child: Row(
                  children: [
                    Icon(Icons.route),
                    SizedBox(width: 8),
                    Text('Clear Route'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'find_restaurants',
                child: Row(
                  children: [
                    Icon(Icons.restaurant),
                    SizedBox(width: 8),
                    Text('Find Restaurants'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'find_gas_stations',
                child: Row(
                  children: [
                    Icon(Icons.local_gas_station),
                    SizedBox(width: 8),
                    Text('Find Gas Stations'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          FloatingPanel(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: PlaceSearchWidget(
              onPlaceSelected: _onPlaceSelected,
              googleMapsService: ref.read(googleMapsServiceProvider),
            ),
          ),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final mapState = ref.watch(mapStateProvider);
                
                return Stack(
                  children: [
                    GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: _kGooglePlex,
                      onMapCreated: (GoogleMapController controller) {
                        _controller.complete(controller);
                      },
                      markers: mapState.markers,
                      polylines: mapState.polylines,
                      onTap: _onMapTapped,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      compassEnabled: true,
                      mapToolbarEnabled: true,
                    ),
                    if (mapState.isLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                    if (mapState.currentRoute != null)
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: DirectionsInfoPanel(
                          route: mapState.currentRoute!,
                          onClear: _clearRoute,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _getCurrentLocation,
            tooltip: 'Get current location',
            heroTag: 'location',
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () async {
              final GoogleMapController controller = await _controller.future;
              await controller.animateCamera(
                CameraUpdate.newCameraPosition(_kGooglePlex),
              );
            },
            tooltip: 'Go to Google Plex',
            heroTag: 'google_plex',
            child: const Icon(Icons.home),
          ),
        ],
      ),
    );
  }
}