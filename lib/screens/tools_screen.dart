import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../widgets/floating_panel.dart';
import '../providers/tools_state_provider.dart';
import '../providers/google_maps_provider.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Maps API Tools'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final toolsState = ref.watch(toolsStateProvider);
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // Location Input
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Location Input',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _latController,
                          decoration: const InputDecoration(
                            labelText: 'Latitude',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _lngController,
                          decoration: const InputDecoration(
                            labelText: 'Longitude',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _getCurrentLocation,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Current Location'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _setGooglePlex,
                        icon: const Icon(Icons.business),
                        label: const Text('Google Plex'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Elevation API
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Elevation API',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: toolsState.isLoading ? null : _getElevation,
                    icon: const Icon(Icons.terrain),
                    label: const Text('Get Elevation'),
                  ),
                  if (toolsState.elevationResult.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(toolsState.elevationResult),
                    ),
                  ],
                ],
              ),
            ),

            // Time Zone API
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Time Zone API',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: toolsState.isLoading ? null : _getTimeZone,
                    icon: const Icon(Icons.access_time),
                    label: const Text('Get Time Zone'),
                  ),
                  if (toolsState.timeZoneResult.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(toolsState.timeZoneResult),
                    ),
                  ],
                ],
              ),
            ),

            // Distance Matrix API
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Distance Matrix API',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: toolsState.isLoading ? null : _getDistanceMatrix,
                    icon: const Icon(Icons.straighten),
                    label: const Text('Calculate Distance to Google Plex'),
                  ),
                  if (toolsState.distanceMatrixResult.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(toolsState.distanceMatrixResult),
                    ),
                  ],
                ],
              ),
            ),

            // Roads API
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Roads API - Snap to Roads',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Path points: ${toolsState.pathPoints.length}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _addCurrentLocationToPath,
                        icon: const Icon(Icons.add_location),
                        label: const Text('Add Point'),
                      ),
                      ElevatedButton.icon(
                        onPressed: toolsState.pathPoints.isEmpty || toolsState.isLoading ? null : _snapToRoads,
                        icon: const Icon(Icons.alt_route),
                        label: const Text('Snap to Roads'),
                      ),
                      ElevatedButton.icon(
                        onPressed: toolsState.pathPoints.isEmpty ? null : _clearPath,
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear Path'),
                      ),
                    ],
                  ),
                  if (toolsState.snappedPoints.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Snapped ${toolsState.snappedPoints.length} points to roads',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                    ),
                  ],
                ],
              ),
            ),

            // Static Map
            FloatingPanel(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Static Map URL',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _generateStaticMapUrl,
                    icon: const Icon(Icons.image),
                    label: const Text('Generate Static Map URL'),
                  ),
                ],
              ),
            ),

            if (toolsState.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _getCurrentLocation() async {
    try {
      // In a real app, you'd get the actual current location
      // For demo, we'll use San Francisco coordinates
      _latController.text = '37.7749';
      _lngController.text = '-122.4194';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  void _setGooglePlex() {
    _latController.text = '37.42796133580664';
    _lngController.text = '-122.085749655962';
  }

  Future<void> _getElevation() async {
    if (_latController.text.isEmpty || _lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter latitude and longitude')),
      );
      return;
    }

    try {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final location = LatLng(lat, lng);

      await ref.read(toolsStateProvider.notifier).getElevation(location);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _getTimeZone() async {
    if (_latController.text.isEmpty || _lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter latitude and longitude')),
      );
      return;
    }

    try {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final location = LatLng(lat, lng);

      await ref.read(toolsStateProvider.notifier).getTimeZone(location);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _getDistanceMatrix() async {
    if (_latController.text.isEmpty || _lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter latitude and longitude')),
      );
      return;
    }

    try {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final origin = LatLng(lat, lng);

      await ref.read(toolsStateProvider.notifier).getDistanceMatrix(origin);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _addCurrentLocationToPath() {
    if (_latController.text.isEmpty || _lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter latitude and longitude')),
      );
      return;
    }

    try {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final location = LatLng(lat, lng);

      ref.read(toolsStateProvider.notifier).addPointToPath(location);
      final pathLength = ref.read(toolsStateProvider).pathPoints.length;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added point $pathLength to path')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding point: $e')),
      );
    }
  }

  Future<void> _snapToRoads() async {
    final toolsState = ref.read(toolsStateProvider);
    if (toolsState.pathPoints.isEmpty) return;

    try {
      await ref.read(toolsStateProvider.notifier).snapToRoads();
      
      if (mounted) {
        final snappedPoints = ref.read(toolsStateProvider).snappedPoints;
        if (snappedPoints.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Snapped ${snappedPoints.length} points to roads')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error snapping to roads: $e')),
        );
      }
    }
  }

  void _clearPath() {
    ref.read(toolsStateProvider.notifier).clearPath();
  }

  void _generateStaticMapUrl() {
    if (_latController.text.isEmpty || _lngController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter latitude and longitude')),
      );
      return;
    }

    try {
      final lat = double.parse(_latController.text);
      final lng = double.parse(_lngController.text);
      final location = LatLng(lat, lng);

      final googleMapsService = ref.read(googleMapsServiceProvider);
      final staticMapUrl = googleMapsService.getStaticMapUrl(
        location,
        15,
        width: 400,
        height: 300,
      );

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Static Map URL'),
          content: SelectableText(staticMapUrl),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating URL: $e')),
      );
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }
}