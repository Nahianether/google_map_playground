import 'package:flutter/material.dart';
import '../services/google_maps_service.dart';

class PlaceDetailsSheet extends StatelessWidget {
  final PlaceDetails placeDetails;

  const PlaceDetailsSheet({
    super.key,
    required this.placeDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            placeDetails.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            placeDetails.formattedAddress,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          if (placeDetails.rating != null)
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${placeDetails.rating}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          if (placeDetails.rating != null) const SizedBox(height: 8),
          if (placeDetails.phoneNumber != null)
            Row(
              children: [
                const Icon(Icons.phone, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Text(placeDetails.phoneNumber!),
              ],
            ),
          if (placeDetails.phoneNumber != null) const SizedBox(height: 8),
          if (placeDetails.website != null)
            Row(
              children: [
                const Icon(Icons.web, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    placeDetails.website!,
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          if (placeDetails.website != null) const SizedBox(height: 8),
          if (placeDetails.openNow != null)
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: placeDetails.openNow! ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  placeDetails.openNow! ? 'Open now' : 'Closed',
                  style: TextStyle(
                    color: placeDetails.openNow! ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop('directions');
              },
              icon: const Icon(Icons.directions),
              label: const Text('Get Directions'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop('nearby');
              },
              icon: const Icon(Icons.near_me),
              label: const Text('Find Nearby Places'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<String?> show(
    BuildContext context,
    PlaceDetails placeDetails,
  ) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PlaceDetailsSheet(placeDetails: placeDetails),
    );
  }
}