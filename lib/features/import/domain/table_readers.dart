/// Reads spreadsheet-like files into rows of text: CSV and Excel (.xlsx).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'statement.dart';

/// A sheet: rows of cell text, ragged rows allowed.
typedef Sheet = List<List<String>>;

/// RFC 4180 CSV, with a BOM, `;` or tab separators, and CRLF tolerated.
Sheet readCsv(String text) {
  if (text.startsWith('﻿')) text = text.substring(1);
  final firstLine = text.split('\n').first;
  final sep = [',', ';', '\t'].reduce(
    (a, b) => firstLine.split(b).length > firstLine.split(a).length ? b : a,
  );
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"' && cell.isEmpty) {
      quoted = true;
    } else if (c == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}

/// Decodes text files that may be UTF-8 (with or without BOM) or Latin-1.
String decodeText(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Every sheet of an .xlsx workbook, in workbook order. Dates come out as
/// the spreadsheet's serial numbers when the cell holds a number; the
/// statement parser understands those.
List<Sheet> readXlsx(Uint8List bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const StatementFormatException(
      'This Excel file can\'t be opened. If it is an old .xls file, open it and save it as .xlsx first.',
    );
  }
  String? text(String name) {
    final f = zip.findFile(name);
    final b = f?.readBytes();
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  final shared = <String>[];
  final sst = text('xl/sharedStrings.xml');
  if (sst != null) {
    for (final si in XmlDocument.parse(sst).findAllElements('si')) {
      shared.add(si.findAllElements('t').map((t) => t.innerText).join());
    }
  }

  // Sheet order from workbook.xml + its relationships.
  final paths = <String>[];
  final wb = text('xl/workbook.xml');
  final rels = text('xl/_rels/workbook.xml.rels');
  if (wb != null && rels != null) {
    final targets = {
      for (final r in XmlDocument.parse(rels).findAllElements('Relationship'))
        r.getAttribute('Id'): r.getAttribute('Target'),
    };
    for (final s in XmlDocument.parse(wb).findAllElements('sheet')) {
      final id = s.attributes.where((a) => a.name.local == 'id').firstOrNull?.value;
      var t = targets[id];
      if (t == null) continue;
      t = t.startsWith('/') ? t.substring(1) : 'xl/$t';
      paths.add(t);
    }
  }
  if (paths.isEmpty) {
    paths.addAll(
      zip.files.map((f) => f.name).where((n) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(n)).toList()..sort(),
    );
  }
  if (paths.isEmpty) throw const StatementFormatException('This Excel file has no sheets.');

  final sheets = <Sheet>[];
  for (final path in paths) {
    final xml = text(path);
    if (xml == null) continue;
    final rows = <List<String>>[];
    for (final r in XmlDocument.parse(xml).findAllElements('row')) {
      final row = <String>[];
      for (final c in r.findElements('c')) {
        final col = _column(c.getAttribute('r'));
        while (col != null && row.length < col) {
          row.add('');
        }
        final type = c.getAttribute('t');
        String value;
        if (type == 'inlineStr') {
          value = c.findAllElements('t').map((t) => t.innerText).join();
        } else {
          final v = c.getElement('v')?.innerText ?? '';
          value = type == 's' ? (int.tryParse(v) != null && int.parse(v) < shared.length ? shared[int.parse(v)] : '') : v;
        }
        row.add(value);
      }
      rows.add(row);
    }
    sheets.add(rows);
  }
  return sheets;
}

/// "C12" → 2.
int? _column(String? ref) {
  if (ref == null) return null;
  final letters = RegExp(r'^[A-Z]+').firstMatch(ref)?.group(0);
  if (letters == null) return null;
  var n = 0;
  for (final ch in letters.codeUnits) {
    n = n * 26 + (ch - 64);
  }
  return n - 1;
}
