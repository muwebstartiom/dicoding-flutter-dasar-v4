import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:s2/data/api/api_services.dart';
import 'package:s2/static/resto_detail_result_state.dart';

class RestoDetailProvider extends ChangeNotifier {
  final ApiServices _apiServices;

  RestoDetailProvider(this._apiServices);

  RestoDetailResultState _resultState = RestoDetailNoneState();
  RestoDetailResultState get resultState => _resultState;

  Future<void> fetchRestoDetail(String id) async {
    _resultState = RestoDetailLoadingState();
    notifyListeners();
    try {
      final result = await _apiServices
          .getRestoDetail(id)
          .timeout(const Duration(seconds: 15));

      if (result.error) {
        _resultState = RestoDetailErrorState(
          result.message.isNotEmpty
              ? result.message
              : 'Terjadi kesalahan saat memuat detail restoran.',
        );
      } else if (result.resto == null) {
        _resultState = RestoDetailErrorState('Data restoran tidak tersedia.');
      } else {
        _resultState = RestoDetailLoadedState(result.resto!);
      }
    } on SocketException {
      _resultState = RestoDetailErrorState(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } catch (_) {
      _resultState = RestoDetailErrorState(
        'Terjadi kesalahan yang tidak terduga. Coba lagi.',
      );
    }
    notifyListeners();
  }
}
