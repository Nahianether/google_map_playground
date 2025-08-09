import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../services/google_maps_service.dart';

class PlaceSearchWidget extends StatelessWidget {
  final Function(PlacePrediction) onPlaceSelected;
  final String hintText;
  final GoogleMapsService googleMapsService;

  const PlaceSearchWidget({
    super.key,
    required this.onPlaceSelected,
    this.hintText = 'Search for a place...',
    required this.googleMapsService,
  });

  @override
  Widget build(BuildContext context) {
    return TypeAheadField<PlacePrediction>(
      suggestionsCallback: (pattern) async {
        if (pattern.length < 2) return [];
        return await googleMapsService.getPlaceAutocomplete(pattern);
      },
      itemBuilder: (context, suggestion) {
        return ListTile(
          leading: const Icon(Icons.place, color: Colors.grey),
          title: Text(
            suggestion.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            suggestion.types.join(', '),
            style: const TextStyle(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
      onSelected: onPlaceSelected,
      builder: (context, controller, focusNode) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.clear();
                    },
                  )
                : null,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        );
      },
    );
  }
}