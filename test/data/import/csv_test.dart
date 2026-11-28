import 'package:aawara_run/data/import/csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plain rows and CRLF line ends', () {
    expect(parseCsv('a,b,c\r\n1,2,3\r\n'), [
      ['a', 'b', 'c'],
      ['1', '2', '3'],
    ]);
  });

  test('quoted fields keep commas, doubled quotes and newlines', () {
    expect(parseCsv('id,desc\n1,"Hills, then ""fast""\nfinish"\n2,'), [
      ['id', 'desc'],
      ['1', 'Hills, then "fast"\nfinish'],
      ['2', ''],
    ]);
  });

  test('a byte-order mark is ignored', () {
    expect(parseCsv('﻿x,y\n1,2').first, ['x', 'y']);
  });
}
