import 'dart:io';

import 'package:drift/drift.dart';

QueryExecutor openAppConnection() =>
    throw UnsupportedError('No local database on web');

QueryExecutor openMemoryConnection() =>
    throw UnsupportedError('No local database on web');

QueryExecutor openFileConnection(File file) =>
    throw UnsupportedError('No local database on web');
