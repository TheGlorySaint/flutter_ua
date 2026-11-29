// Checks the iOS device name table in DeviceNames.swift without needing Xcode.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _sourcePath = 'ios/flutter_ua/Sources/flutter_ua/DeviceNames.swift';

/// One parsed `"identifier": "name",` line.
typedef Entry = ({String identifier, String name, int line});

List<Entry> parseEntries(List<String> lines) => [
  for (final (index, line) in lines.indexed)
    if (RegExp(r'^\s*"([^"]+)": "([^"]+)",\s*$').firstMatch(line)
        case final match?)
      (identifier: match.group(1)!, name: match.group(2)!, line: index + 1),
];

void main() {
  final lines = File(_sourcePath).readAsLinesSync();
  final entries = parseEntries(lines);
  final names = {for (final e in entries) e.identifier: e.name};

  test('every dictionary line is a parsable entry', () {
    final candidateLines = lines
        .where((l) => !l.trimLeft().startsWith('//') && l.contains('": "'))
        .length;

    expect(entries, isNotEmpty);
    expect(entries.length, candidateLines);
  });

  test('has no duplicate identifiers (would crash at runtime)', () {
    final seen = <String, int>{};
    final duplicates = [
      for (final e in entries)
        if (seen.putIfAbsent(e.identifier, () => e.line) != e.line)
          '${e.identifier} (lines ${seen[e.identifier]} and ${e.line})',
    ];

    expect(duplicates, isEmpty);
  });

  test('identifiers and names are well formed', () {
    final identifierPattern = RegExp(r'^(iPhone|iPad|iPod|AppleTV)\d+,\d+$');
    for (final e in entries) {
      expect(
        e.identifier,
        matches(identifierPattern),
        reason: 'line ${e.line}',
      );
      expect(e.name.trim(), e.name, reason: 'line ${e.line}');
      // The 1.x format used `/` and `_` (for example `iPhone/16_Pro`).
      expect(e.name, isNot(contains('/')), reason: 'line ${e.line}');
      expect(e.name, isNot(contains('_')), reason: 'line ${e.line}');
    }
  });

  test('contains the devices released up to November 2026', () {
    expect(names, containsPair('iPhone17,5', 'iPhone 16e'));
    expect(names, containsPair('iPhone18,4', 'iPhone Air'));
    expect(names, containsPair('iPhone18,5', 'iPhone 17e'));
    expect(names, containsPair('iPhone19,2', 'iPhone 18 Pro'));
    expect(names, containsPair('iPhone19,3', 'iPhone 18 Pro Max'));
    expect(names, containsPair('iPhone19,7', 'iPhone 18 Pro Max'));
    expect(names, containsPair('iPhone19,4', 'iPhone Duo'));
    expect(names, containsPair('iPad16,8', 'iPad Air 11-inch (M4)'));
    expect(names, containsPair('iPad16,11', 'iPad Air 13-inch (M4)'));
    expect(names, containsPair('iPad17,1', 'iPad Pro 11-inch (M5)'));
    expect(names, containsPair('iPad17,4', 'iPad Pro 13-inch (M5)'));
    expect(names, containsPair('iPad19,1', 'iPad mini (A20 Pro)'));
    expect(names, containsPair('AppleTV18,1', 'Apple TV 4K (4th generation)'));
  });

  test('uses the corrected iPad Pro generations and sizes', () {
    expect(names['iPad8,1'], 'iPad Pro 11-inch (1st generation)');
    expect(names['iPad8,4'], 'iPad Pro 11-inch (1st generation)');
    expect(names['iPad8,9'], 'iPad Pro 11-inch (2nd generation)');
    expect(names['iPad8,10'], 'iPad Pro 11-inch (2nd generation)');
    expect(names['iPad13,4'], 'iPad Pro 11-inch (3rd generation)');
    expect(names['iPad13,7'], 'iPad Pro 11-inch (3rd generation)');
    expect(names['iPad14,10'], 'iPad Air 13-inch (M2)');
    expect(names['iPad16,5'], 'iPad Pro 13-inch (M4)');
    expect(names['iPad16,6'], 'iPad Pro 13-inch (M4)');
  });

  test('omits identifiers without reliable sources', () {
    expect(names, isNot(contains('iPad1,2')));
    expect(names, isNot(contains('iPhone19,1')));
    expect(names, isNot(contains('iPhone19,6')));
  });
}
