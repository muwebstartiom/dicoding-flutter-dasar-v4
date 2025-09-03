import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:s2/provider/bookmark/local_database_provider.dart';
import 'package:s2/screen/home/resto_card_widget.dart';
import 'package:s2/static/navigation_route.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<LocalDatabaseProvider>().loadAllRestoValue();
    });
    _checkConnection(); // cek sekali saat masuk
  }

  Future<void> _checkConnection() async {
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        setState(() => _isOffline = false);
      } else {
        setState(() => _isOffline = true);
      }
    } catch (_) {
      setState(() => _isOffline = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Favorite List")),
      body: Column(
        children: [
          if (_isOffline)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                'Kamu sedang offline. Beberapa gambar mungkin tidak tampil.',
              ),
            ),

          Expanded(
            child: Consumer<LocalDatabaseProvider>(
              builder: (context, value, child) {
                final favoriteList = value.restoList ?? [];
                return switch (favoriteList.isNotEmpty) {
                  true => ListView.builder(
                    itemCount: favoriteList.length,
                    itemBuilder: (context, index) {
                      final resto = favoriteList[index];
                      return RestoCard(
                        resto: resto,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            NavigationRoute.detailRoute.name,
                            arguments: resto.id,
                          );
                        },
                      );
                    },
                  ),
                  _ => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.favorite_border, size: 40),
                        SizedBox(height: 8),
                        Text(
                          "Belum ada favorit",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 4),
                        Text("Simpan restoran kesukaanmu di sini."),
                      ],
                    ),
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
