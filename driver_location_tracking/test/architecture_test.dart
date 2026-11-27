import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the dependency rule: domain depends on nothing outside itself and
/// presentation never reaches into data.
void main() {
  List<String> imports(String directory) => Directory(directory)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .expand((f) => f.readAsLinesSync())
      .where((line) => line.startsWith('import '))
      .toList();

  test('domain has no framework or outer layer imports', () {
    final forbidden = RegExp(
      'package:flutter|package:sqflite|package:http|package:connectivity_plus|'
      'package:uuid|package:geolocator|/data/|/presentation/',
    );
    expect(
      imports('lib/features/tracking/domain').where(forbidden.hasMatch),
      isEmpty,
    );
  });

  test('presentation does not import the data layer', () {
    expect(
      imports('lib/features/tracking/presentation')
          .where((line) => line.contains('/data/')),
      isEmpty,
    );
  });
}
