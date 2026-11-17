import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/fitness_data.dart';

/// Sursa de date a aplicației. Abstractă ca să o putem înlocui în teste.
abstract class FitnessRepository {
  Future<FitnessData> loadFitnessData();
}

/// Încarcă asincron fișierul JSON din assets.
class AssetFitnessRepository implements FitnessRepository {
  AssetFitnessRepository({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/fitness_data.json',
    this.delay = const Duration(milliseconds: 800),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  /// Întârziere artificială, ca să se vadă starea de Loading.
  final Duration delay;

  @override
  Future<FitnessData> loadFitnessData() async {
    await Future<void>.delayed(delay);
    final raw = await _bundle.loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return FitnessData.fromJson(json);
  }
}
