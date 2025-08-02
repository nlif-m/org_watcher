import 'package:flutter/material.dart';
import 'package:org_watcher/database.dart';
import 'package:org_watcher/services/org_files.dart';

class HomePageModel extends ChangeNotifier {
  final AppDatabase db;
  final OrgFilesService orgFilesService;

  bool _isReloadingCache = false;

  HomePageModel({required this.db, required this.orgFilesService});
  bool get isReloadingCache => _isReloadingCache;

  Future<void> changeOrgDirectory(String orgDirectory) async {
    await orgFilesService.setOrgDirectory(orgDirectory);
    await reloadCache();
  }

  String? orgDirectory() {
    return orgFilesService.orgDirectory;
  }

  Future<void> reloadCache() async {
    if (isReloadingCache) {
      return;
    }
    
    _isReloadingCache = true;
    notifyListeners();
    await orgFilesService.recacheOrgFolder();
    _isReloadingCache = false;
    notifyListeners();
  }

  Future<List<OrgFilesWithFts5SnippetResult>> search(String query) async {
    return db.OrgFilesWithFts5Snippet(query).get();
  }
}
