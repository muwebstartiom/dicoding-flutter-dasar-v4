import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:s2/provider/home/resto_list_provider.dart';
import 'package:s2/provider/theme/theme_provider.dart';
import 'package:s2/screen/home/resto_card_widget.dart';
import 'package:s2/static/navigation_route.dart';
import 'package:s2/static/resto_list_result_state.dart';
import 'package:s2/provider/home/resto_search_provider.dart' as search_provider;
import '../../static/resto_search_result_state.dart';
import 'package:s2/screen/settings/setting_screen.dart';

class SearchQueryProvider extends ChangeNotifier {
  String _query = '';
  String get query => _query;
  bool get hasQuery => _query.isNotEmpty;

  void setQuery(String value) {
    final q = value.trim();
    if (q == _query) return;
    _query = q;
    notifyListeners();
  }

  void clear() {
    if (_query.isEmpty) return;
    _query = '';
    notifyListeners();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // load list awal
    Future.microtask(() {
      context.read<RestoListProvider>().fetchRestoList();
    });
  }

  void toSetting() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingScreen()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) => SearchQueryProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Resto List'),
          actions: [
            Consumer<ThemeProvider>(
              builder: (context, provider, _) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: SizedBox(
                    width: 64,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Switch.adaptive(
                        value: provider.isDarkMode,
                        onChanged: (val) => provider.saveThemeSetting(val),
                      ),
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
              color: colorScheme.secondary,
              onPressed: toSetting,
            ),
          ],
        ),

        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer<SearchQueryProvider>(
                builder: (context, qProv, _) {
                  return TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Cari restoran di sini',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: qProv.hasQuery
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                qProv.clear();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    onChanged: (query) {
                      qProv.setQuery(query);
                      if (query.trim().isNotEmpty) {
                        context
                            .read<search_provider.RestoSearchProvider>()
                            .searchResto(query.trim());
                      }
                    },
                  );
                },
              ),
            ),

            Expanded(
              child: Selector<SearchQueryProvider, bool>(
                selector: (_, q) => q.hasQuery,
                builder: (context, hasQuery, _) {
                  if (hasQuery) {
                    return Consumer<search_provider.RestoSearchProvider>(
                      builder: (context, provider, _) {
                        final state = provider.state;
                        switch (state) {
                          case RestoSearchInitial():
                            return const Center(
                              child: Text(
                                'Masukkan kata kunci untuk menemukan restoran anda.',
                              ),
                            );
                          case RestoSearchLoading():
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          case RestoSearchLoaded(result: final restos):
                            if (restos.isEmpty) {
                              return const Center(
                                child: Text(
                                  'Tidak ada restoran yang ditemukan.',
                                ),
                              );
                            }
                            return ListView.builder(
                              itemCount: restos.length,
                              itemBuilder: (context, index) {
                                final resto = restos[index];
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
                            );
                          case RestoSearchError(message: final error):
                            return Center(child: Text(error));
                        }
                      },
                    );
                  }

                  return Consumer<RestoListProvider>(
                    builder: (context, value, _) {
                      switch (value.resultState) {
                        case RestoListLoadingState():
                          return const Center(
                            child: CircularProgressIndicator(),
                          );

                        case RestoListLoadedState(data: final restoList):
                          return ListView.builder(
                            itemCount: restoList.length,
                            itemBuilder: (context, index) {
                              final resto = restoList[index];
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
                          );

                        case RestoListErrorState(error: final message):
                          return Center(child: Text(message));

                        case RestoListNoneState():
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
