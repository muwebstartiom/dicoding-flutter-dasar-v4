import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:s2/data/model/resto.dart';
import 'package:s2/provider/bookmark/local_database_provider.dart';
import 'package:s2/provider/home/favorite_icon_provider.dart';

class FavoriteIconWidget extends StatefulWidget {
  final Resto resto;

  const FavoriteIconWidget({super.key, required this.resto});

  @override
  State<FavoriteIconWidget> createState() => _FavoriteIconWidgetState();
}

class _FavoriteIconWidgetState extends State<FavoriteIconWidget> {
  @override
  void initState() {
    super.initState();

    final localDatabaseProvider = context.read<LocalDatabaseProvider>();
    final favoriteIconProvider = context.read<FavoriteIconProvider>();

    Future.microtask(() async {
      await localDatabaseProvider.loadRestoValueById(widget.resto.id);
      final value = localDatabaseProvider.checkItemFavorite(widget.resto.id);
      favoriteIconProvider.setFavorite(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        // todo-03-action-04: change this action using LocalDatabaseProvider
        final localDatabaseProvider = context.read<LocalDatabaseProvider>();
        final favoriteIconProvider = context.read<FavoriteIconProvider>();
        final isFavorite = favoriteIconProvider.isFavorite;

        // todo-03-action-05: change this action using LocalDatabaseProvider
        if (isFavorite) {
          await localDatabaseProvider.removeRestoValueById(widget.resto.id);
        } else {
          await localDatabaseProvider.saveRestoValue(widget.resto);
        }
        favoriteIconProvider.setFavorite(!isFavorite);
        // todo-03-action-06: add this action to load the page
        localDatabaseProvider.loadAllRestoValue();
      },
      icon: Icon(
        context.watch<FavoriteIconProvider>().isFavorite
            ? Icons.favorite
            : Icons.favorite_outline,
      ),
    );
  }
}
