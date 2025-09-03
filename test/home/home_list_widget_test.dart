// test/home/home_list_widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:network_image_mock/network_image_mock.dart';

// ===== app imports =====
import 'package:s2/screen/home/home_screen.dart';
import 'package:s2/provider/home/resto_list_provider.dart';
import 'package:s2/static/resto_list_result_state.dart';
import 'package:s2/static/navigation_route.dart';
import 'package:s2/data/api/api_services.dart';
import 'package:s2/data/model/resto.dart';
import 'package:s2/data/local/shared_preferences_service.dart';
import 'package:s2/provider/theme/theme_provider.dart';
// =======================

class TestRestoListProvider extends RestoListProvider {
  TestRestoListProvider(ApiServices api) : super(api);

  RestoListResultState _overrideState = RestoListNoneState();
  bool fetchCalled = false;

  void setStateForTest(RestoListResultState state) {
    _overrideState = state;
    notifyListeners();
  }

  @override
  RestoListResultState get resultState => _overrideState;

  @override
  Future<void> fetchRestoList() async {
    fetchCalled = true;
  }
}

class _DummyDetailPage extends StatelessWidget {
  const _DummyDetailPage({super.key});
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Dummy')),
      body: Center(child: Text('Resto ID: $args')),
    );
  }
}

// Sesuaikan dengan konstruktor Resto kamu
Resto _sampleResto({
  String id = 'r1',
  String name = 'Resto Enak',
  String city = 'Jakarta',
  String pictureId = '14',
  double rating = 4.5,
}) {
  return Resto(
    id: id,
    name: name,
    description: 'desc',
    city: city,
    pictureId: pictureId,
    rating: rating,
  );
}

Future<Widget> _buildAppWithProviders(
  TestRestoListProvider listProvider,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final spService = SharedPreferencesService(prefs);

  return MultiProvider(
    providers: [
      Provider.value(value: spService),
      ChangeNotifierProvider(create: (_) => ThemeProvider(spService)),
      ChangeNotifierProvider<RestoListProvider>.value(value: listProvider),
    ],
    child: MaterialApp(
      home: const HomeScreen(),
      routes: {
        NavigationRoute.detailRoute.name: (_) => const _DummyDetailPage(),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeScreen - Resto list', () {
    late TestRestoListProvider testProvider;

    setUp(() {
      testProvider = TestRestoListProvider(ApiServices());
    });

    testWidgets('1) Loading → spinner muncul', (tester) async {
      final app = await _buildAppWithProviders(testProvider);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(app);
        testProvider.setStateForTest(RestoListLoadingState());
        await tester.pump();
      });
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('2) Loaded → list tampil & tap item ke detail', (tester) async {
      final app = await _buildAppWithProviders(testProvider);
      await mockNetworkImagesFor(() async {
        // Nonaktifkan Hero animation di test
        await tester.pumpWidget(HeroControllerScope.none(child: app));

        final restos = [
          _sampleResto(id: 'a', name: 'Resto A', city: 'Bandung', rating: 4.2),
          _sampleResto(id: 'b', name: 'Resto B', city: 'Surabaya', rating: 4.8),
        ];
        testProvider.setStateForTest(RestoListLoadedState(restos));
        await tester.pump();

        expect(find.text('Resto A'), findsOneWidget);
        expect(find.text('Resto B'), findsOneWidget);

        await tester.tap(find.text('Resto A'));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        expect(find.text('Detail Dummy'), findsOneWidget);
        expect(find.textContaining('Resto ID: a'), findsOneWidget);
      });
    });

    testWidgets('3) Error → tampil pesan error', (tester) async {
      final app = await _buildAppWithProviders(testProvider);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(app);
        testProvider.setStateForTest(RestoListErrorState('Gagal memuat'));
        await tester.pump();
      });
      expect(find.text('Gagal memuat'), findsOneWidget);
    });

    testWidgets('4) NoneState → tidak ada list/error/loading', (tester) async {
      final app = await _buildAppWithProviders(testProvider);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(app);
        testProvider.setStateForTest(RestoListNoneState());
        await tester.pump();
      });
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(ListView), findsNothing);
      expect(find.text('Tidak ada restoran yang ditemukan.'), findsNothing);
    });

    testWidgets('5) initState → fetchRestoList() dipanggil', (tester) async {
      final app = await _buildAppWithProviders(testProvider);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(app);
        await tester.pump(); // tangkap Future.microtask di initState
      });
      expect(testProvider.fetchCalled, isTrue);
    });
  });
}
