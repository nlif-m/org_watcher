import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:org_watcher/database.dart';
import 'package:org_watcher/utils/logger.dart' show Log;
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrgFilesService {
  final AppDatabase db;
  final SharedPreferencesWithCache prefs;

  static String _orgFilesFolderKey = "orgFilesFolder";
  OrgFilesService({required this.db, required this.prefs});

  String? get orgDirectory => prefs.getString(_orgFilesFolderKey);
  Future<void> setOrgDirectory(String folder) async {
    Log.i.i("Changing org directory to ${folder}");
    prefs.setString(_orgFilesFolderKey, folder);
  }

  Future<void> clearDatabase() async {
    Log.i.i("Starting clearing database.");
    final delete = await (db.delete(db.orgFiles).go());
    Log.i.i("Stopped clearing database: ${delete}");
  }

  Future recacheOrgFolder() async {
    if (orgDirectory == null) return;
    if (Platform.isAndroid) {
      final status = await Permission.manageExternalStorage.request();

      if (!status.isGranted) {
        Log.i.i("Don't have access to storage, so can't recache orgFolder");
        return;
      }
    }

    await clearDatabase();

    final dir = Directory(orgDirectory!);
    final queue = <Future>[];
    Log.i.i("Start reading dir ${dir} for .org files");
    final dirStream = dir.list();
    await for (final entry in dirStream) {
      if (p.extension(entry.path) == ".org") {
        final f = File(entry.path);

        queue.add(Future(() async {
          final content = await f.readAsString();
          await db.addOrgFile(p.basename(f.path), content);
        }));
        if (queue.length == 200) {
          await Future.wait(queue);
          queue.clear();
          Log.i.d("Clear orgFile read queue");
        }
      }
    }
    await Future.wait(queue);
  }
}
