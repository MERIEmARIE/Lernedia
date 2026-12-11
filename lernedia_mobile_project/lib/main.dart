import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'app/app.dart';
import 'firebase_options.dart';
import 'data/services/notification_service.dart';
import 'data/services/connectivity_sync_service.dart';
import 'data/services/sync_service.dart';
import 'data/databases/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.instance.initialize();

  if (Platform.isLinux || Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await AppDatabase.instance.db;

  unawaited(SyncService.instance.syncAll());
  unawaited(ConnectivitySyncService.instance.initialize());

  runApp(const LernediaApp());
}
