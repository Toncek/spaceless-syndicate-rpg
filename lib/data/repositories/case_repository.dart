import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/case_models.dart';

class CaseRepository {
  final AssetBundle? bundle;

  CaseRepository({this.bundle});

  /// Loads a CaseFile from JSON string directly (useful for tests or custom loaders).
  CaseFile loadFromString(String jsonString) {
    final Map<String, dynamic> data = json.decode(jsonString) as Map<String, dynamic>;
    return CaseFile.fromJson(data);
  }

  /// Loads a CaseFile from assets.
  Future<CaseFile> loadCase(String assetPath) async {
    final activeBundle = bundle ?? rootBundle;
    final jsonString = await activeBundle.loadString(assetPath);
    return loadFromString(jsonString);
  }

  /// Helper to load Act 1 Night Market default case.
  Future<CaseFile> loadAct1NightMarket() async {
    return loadCase('assets/cases/act1_night_market.json');
  }

  /// Helper to load Act 2 Neon Transit case.
  Future<CaseFile> loadAct2NeonTransit() async {
    return loadCase('assets/cases/act2_neon_transit.json');
  }

  /// Helper to load Act 3 Broadcast Tower case.
  Future<CaseFile> loadAct3BroadcastTower() async {
    return loadCase('assets/cases/act3_broadcast_tower.json');
  }

  /// Helper to load Act 4 Wat Molilok case.
  Future<CaseFile> loadAct4WatMolilok() async {
    return loadCase('assets/cases/act4_wat_molilok.json');
  }
}
