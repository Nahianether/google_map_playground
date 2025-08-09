import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api';
  static String get _apiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  final Dio _dio = Dio();

  // Places API - Autocomplete
  Future<List<PlacePrediction>> getPlaceAutocomplete(String query) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/place/autocomplete/json',
        queryParameters: {'input': query, 'key': _apiKey},
      );

      if (response.data['status'] == 'OK') {
        final predictions = response.data['predictions'] as List;
        return predictions.map((prediction) => PlacePrediction.fromJson(prediction)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error in getPlaceAutocomplete: $e');
      return [];
    }
  }

  // Places API - Place Details
  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/place/details/json',
        queryParameters: {
          'place_id': placeId,
          'fields': 'name,formatted_address,geometry,rating,opening_hours,formatted_phone_number,website,photos',
          'key': _apiKey,
        },
      );

      if (response.data['status'] == 'OK') {
        return PlaceDetails.fromJson(response.data['result']);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Error in getPlaceDetails: $e');
      return null;
    }
  }

  // Places API - Nearby Search
  Future<List<NearbyPlace>> getNearbyPlaces(LatLng location, String type, {int radius = 1500}) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/place/nearbysearch/json',
        queryParameters: {
          'location': '${location.latitude},${location.longitude}',
          'radius': radius,
          'type': type,
          'key': _apiKey,
        },
      );

      if (response.data['status'] == 'OK') {
        final results = response.data['results'] as List;
        return results.map((result) => NearbyPlace.fromJson(result)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error in getNearbyPlaces: $e');
      return [];
    }
  }

  // Directions API
  Future<DirectionsResult?> getDirections(
    LatLng origin,
    LatLng destination, {
    String travelMode = 'driving',
    List<LatLng>? waypoints,
  }) async {
    try {
      final waypointsStr = waypoints?.map((wp) => '${wp.latitude},${wp.longitude}').join('|');

      final response = await _dio.get(
        '$_baseUrl/directions/json',
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': travelMode,
          if (waypointsStr != null) 'waypoints': waypointsStr,
          'key': _apiKey,
        },
      );

      if (response.data['status'] == 'OK') {
        return DirectionsResult.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Error in getDirections: $e');
      return null;
    }
  }

  // Distance Matrix API
  Future<DistanceMatrixResult?> getDistanceMatrix(
    List<LatLng> origins,
    List<LatLng> destinations, {
    String travelMode = 'driving',
    String units = 'metric',
  }) async {
    try {
      final originsStr = origins.map((origin) => '${origin.latitude},${origin.longitude}').join('|');
      final destinationsStr = destinations.map((dest) => '${dest.latitude},${dest.longitude}').join('|');

      final response = await _dio.get(
        '$_baseUrl/distancematrix/json',
        queryParameters: {
          'origins': originsStr,
          'destinations': destinationsStr,
          'mode': travelMode,
          'units': units,
          'key': _apiKey,
        },
      );

      if (response.data['status'] == 'OK') {
        return DistanceMatrixResult.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Error in getDistanceMatrix: $e');
      return null;
    }
  }

  // Roads API - Snap to Roads
  Future<List<LatLng>> snapToRoads(List<LatLng> path) async {
    try {
      final pathStr = path.map((point) => '${point.latitude},${point.longitude}').join('|');

      final response = await _dio.get(
        '$_baseUrl/roads/snapToRoads',
        queryParameters: {'path': pathStr, 'interpolate': true, 'key': _apiKey},
      );

      if (response.data['snappedPoints'] != null) {
        final points = response.data['snappedPoints'] as List;
        return points.map((point) => LatLng(point['location']['latitude'], point['location']['longitude'])).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error in snapToRoads: $e');
      return [];
    }
  }

  // Elevation API
  Future<List<ElevationResult>> getElevation(List<LatLng> locations) async {
    try {
      final locationsStr = locations.map((loc) => '${loc.latitude},${loc.longitude}').join('|');

      final response = await _dio.get(
        '$_baseUrl/elevation/json',
        queryParameters: {'locations': locationsStr, 'key': _apiKey},
      );

      if (response.data['status'] == 'OK') {
        final results = response.data['results'] as List;
        return results.map((result) => ElevationResult.fromJson(result)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error in getElevation: $e');
      return [];
    }
  }

  // Time Zone API
  Future<TimeZoneResult?> getTimeZone(LatLng location) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch / 1000;

      final response = await _dio.get(
        '$_baseUrl/timezone/json',
        queryParameters: {
          'location': '${location.latitude},${location.longitude}',
          'timestamp': timestamp.toInt(),
          'key': _apiKey,
        },
      );

      if (response.data['status'] == 'OK') {
        return TimeZoneResult.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Error in getTimeZone: $e');
      return null;
    }
  }

  // Static Map URL Generator
  String getStaticMapUrl(
    LatLng center,
    int zoom, {
    int width = 400,
    int height = 400,
    String mapType = 'roadmap',
    List<Marker>? markers,
  }) {
    var url =
        '$_baseUrl/staticmap'
        '?center=${center.latitude},${center.longitude}'
        '&zoom=$zoom'
        '&size=${width}x$height'
        '&maptype=$mapType'
        '&key=$_apiKey';

    if (markers != null && markers.isNotEmpty) {
      for (var marker in markers) {
        final pos = marker.position;
        url += '&markers=color:red|${pos.latitude},${pos.longitude}';
      }
    }

    return url;
  }
}

// Data Models
class PlacePrediction {
  final String description;
  final String placeId;
  final List<String> types;

  PlacePrediction({required this.description, required this.placeId, required this.types});

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      description: json['description'] ?? '',
      placeId: json['place_id'] ?? '',
      types: List<String>.from(json['types'] ?? []),
    );
  }
}

class PlaceDetails {
  final String name;
  final String formattedAddress;
  final LatLng location;
  final double? rating;
  final String? phoneNumber;
  final String? website;
  final bool? openNow;

  PlaceDetails({
    required this.name,
    required this.formattedAddress,
    required this.location,
    this.rating,
    this.phoneNumber,
    this.website,
    this.openNow,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'];
    final location = geometry['location'];

    return PlaceDetails(
      name: json['name'] ?? '',
      formattedAddress: json['formatted_address'] ?? '',
      location: LatLng(location['lat'], location['lng']),
      rating: json['rating']?.toDouble(),
      phoneNumber: json['formatted_phone_number'],
      website: json['website'],
      openNow: json['opening_hours']?['open_now'],
    );
  }
}

class NearbyPlace {
  final String name;
  final String placeId;
  final LatLng location;
  final double? rating;
  final List<String> types;
  final String vicinity;

  NearbyPlace({
    required this.name,
    required this.placeId,
    required this.location,
    this.rating,
    required this.types,
    required this.vicinity,
  });

  factory NearbyPlace.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'];
    final location = geometry['location'];

    return NearbyPlace(
      name: json['name'] ?? '',
      placeId: json['place_id'] ?? '',
      location: LatLng(location['lat'], location['lng']),
      rating: json['rating']?.toDouble(),
      types: List<String>.from(json['types'] ?? []),
      vicinity: json['vicinity'] ?? '',
    );
  }
}

class DirectionsResult {
  final List<DirectionsRoute> routes;
  final String status;

  DirectionsResult({required this.routes, required this.status});

  factory DirectionsResult.fromJson(Map<String, dynamic> json) {
    final routes = (json['routes'] as List).map((route) => DirectionsRoute.fromJson(route)).toList();

    return DirectionsResult(routes: routes, status: json['status'] ?? '');
  }
}

class DirectionsRoute {
  final String summary;
  final List<LatLng> polylinePoints;
  final String distance;
  final String duration;
  final LatLng startLocation;
  final LatLng endLocation;

  DirectionsRoute({
    required this.summary,
    required this.polylinePoints,
    required this.distance,
    required this.duration,
    required this.startLocation,
    required this.endLocation,
  });

  factory DirectionsRoute.fromJson(Map<String, dynamic> json) {
    final leg = json['legs'][0];
    final polyline = json['overview_polyline']['points'];

    return DirectionsRoute(
      summary: json['summary'] ?? '',
      polylinePoints: _decodePolyline(polyline),
      distance: leg['distance']['text'] ?? '',
      duration: leg['duration']['text'] ?? '',
      startLocation: LatLng(leg['start_location']['lat'], leg['start_location']['lng']),
      endLocation: LatLng(leg['end_location']['lat'], leg['end_location']['lng']),
    );
  }

  static List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }
}

class DistanceMatrixResult {
  final List<DistanceMatrixRow> rows;
  final String status;

  DistanceMatrixResult({required this.rows, required this.status});

  factory DistanceMatrixResult.fromJson(Map<String, dynamic> json) {
    final rows = (json['rows'] as List).map((row) => DistanceMatrixRow.fromJson(row)).toList();

    return DistanceMatrixResult(rows: rows, status: json['status'] ?? '');
  }
}

class DistanceMatrixRow {
  final List<DistanceMatrixElement> elements;

  DistanceMatrixRow({required this.elements});

  factory DistanceMatrixRow.fromJson(Map<String, dynamic> json) {
    final elements = (json['elements'] as List).map((element) => DistanceMatrixElement.fromJson(element)).toList();

    return DistanceMatrixRow(elements: elements);
  }
}

class DistanceMatrixElement {
  final String distance;
  final String duration;
  final String status;

  DistanceMatrixElement({required this.distance, required this.duration, required this.status});

  factory DistanceMatrixElement.fromJson(Map<String, dynamic> json) {
    return DistanceMatrixElement(
      distance: json['distance']?['text'] ?? 'N/A',
      duration: json['duration']?['text'] ?? 'N/A',
      status: json['status'] ?? '',
    );
  }
}

class ElevationResult {
  final double elevation;
  final LatLng location;
  final double resolution;

  ElevationResult({required this.elevation, required this.location, required this.resolution});

  factory ElevationResult.fromJson(Map<String, dynamic> json) {
    final location = json['location'];

    return ElevationResult(
      elevation: json['elevation']?.toDouble() ?? 0.0,
      location: LatLng(location['lat'], location['lng']),
      resolution: json['resolution']?.toDouble() ?? 0.0,
    );
  }
}

class TimeZoneResult {
  final int dstOffset;
  final int rawOffset;
  final String timeZoneId;
  final String timeZoneName;
  final String status;

  TimeZoneResult({
    required this.dstOffset,
    required this.rawOffset,
    required this.timeZoneId,
    required this.timeZoneName,
    required this.status,
  });

  factory TimeZoneResult.fromJson(Map<String, dynamic> json) {
    return TimeZoneResult(
      dstOffset: json['dstOffset'] ?? 0,
      rawOffset: json['rawOffset'] ?? 0,
      timeZoneId: json['timeZoneId'] ?? '',
      timeZoneName: json['timeZoneName'] ?? '',
      status: json['status'] ?? '',
    );
  }

  DateTime getLocalTime() {
    final utc = DateTime.now().toUtc();
    final offset = dstOffset + rawOffset;
    return utc.add(Duration(seconds: offset));
  }
}
