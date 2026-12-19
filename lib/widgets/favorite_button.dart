import 'package:flutter/material.dart';

import '../state/app_state.dart';

// The heart button. Tap it to add or remove a destination from favorites.
class FavoriteButton extends StatelessWidget {
  final String destinationId;

  const FavoriteButton({super.key, required this.destinationId});

  @override
  Widget build(BuildContext context) {
    // Rebuild the heart when the favorites change.
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        bool isFavorite = appState.isFavorite(destinationId);
        return IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
          onPressed: () {
            appState.toggleFavorite(destinationId);
          },
        );
      },
    );
  }
}
