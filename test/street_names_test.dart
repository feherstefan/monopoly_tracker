import 'dart:convert';
import 'dart:io';

import 'package:carnet/data/game_storage.dart';
import 'package:carnet/state/game_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  final names = Map<String, String>.from(jsonDecode(
      File('assets/boards/carnet-names.json').readAsStringSync()) as Map);
  final carnet = classic.renamed(names);

  test('Carnet names cover every deed and keep the money identical', () {
    expect(names.keys.toSet(), classic.properties.map((p) => p.id).toSet());
    for (final p in classic.properties) {
      final r = carnet[p.id];
      expect(r.name, isNot(p.name));
      expect(r.price, p.price);
      expect(r.rentTable, p.rentTable);
      expect(r.houseCost, p.houseCost);
      expect(r.group, p.group);
    }
  });

  test('Carnet names by default; the switch shows classic names and sticks',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() => ProviderContainer(overrides: [
          boardVariantsProvider
              .overrideWithValue((carnet: carnet, classic: classic)),
          storageProvider.overrideWithValue(GameStorage(prefs)),
        ]);

    final c = make();
    expect(c.read(boardProvider)['boardwalk'].name, 'Faleza Mării');
    c.read(classicNamesProvider.notifier).set(true);
    expect(c.read(boardProvider)['boardwalk'].name, 'Boardwalk');
    c.dispose();

    final again = make();
    expect(again.read(boardProvider)['boardwalk'].name, 'Boardwalk');
    again.dispose();
  });
}
