// lib/screen/home/resto_card_widget.dart
import 'package:flutter/material.dart';
import 'package:s2/data/model/resto.dart';

class RestoCard extends StatelessWidget {
  final Resto resto;
  final Function() onTap;

  const RestoCard({super.key, required this.resto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      key: ValueKey('resto-card-${resto.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'restaurant_hero_${resto.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  'https://restaurant-api.dicoding.dev/images/small/${resto.pictureId}',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  // tampilkan shimmer ringkas / placeholder saat load
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      width: 100,
                      height: 100,
                      color: cs.surfaceVariant,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  // fallback saat offline / gagal fetch
                  errorBuilder: (context, error, stack) {
                    return Container(
                      width: 100,
                      height: 100,
                      color: cs.surfaceVariant,
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image, color: cs.outline),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resto.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox.square(dimension: 6),
                  Row(
                    children: [
                      const Icon(Icons.pin_drop),
                      const SizedBox.square(dimension: 4),
                      Expanded(
                        child: Text(
                          resto.city,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox.square(dimension: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.yellow),
                      const SizedBox.square(dimension: 4),
                      Text(
                        resto.rating.toString(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
