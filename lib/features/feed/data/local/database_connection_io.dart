import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

QueryExecutor openAppConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'campus_lost.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

QueryExecutor openMemoryConnection() => NativeDatabase.memory();

QueryExecutor openFileConnection(File file) =>
    NativeDatabase.createInBackground(file);
