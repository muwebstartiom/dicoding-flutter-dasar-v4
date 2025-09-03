// lib/provider/home/resto_search_provider.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:s2/data/api/api_services.dart';
import 'package:s2/data/model/resto.dart';
import 'package:s2/static/resto_search_result_state.dart';

class RestoSearchProvider extends ChangeNotifier {
  final ApiServices apiService;

  RestoSearchState _state = RestoSearchInitial();
  RestoSearchState get state => _state;

  RestoSearchProvider(this.apiService);

  Future<void> searchResto(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      _state = RestoSearchInitial();
      notifyListeners();
      return;
    }

    _state = RestoSearchLoading();
    notifyListeners();

    try {
      final response = await apiService
          .searchResto(q)
          .timeout(Duration(seconds: 15));
      _state = RestoSearchLoaded(result: response.resto);
    } on SocketException {
      _state = RestoSearchError(
        message: 'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    } on TimeoutException {
      _state = RestoSearchError(message: 'Pencarian terlalu lama. Coba lagi.');
    } catch (_) {
      _state = RestoSearchError(message: 'Terjadi kesalahan saat memuat data.');
    }
    notifyListeners();
  }
}
