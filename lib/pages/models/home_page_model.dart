import 'package:flutter/material.dart';
import 'package:org_watcher/database.dart';
import 'package:org_watcher/services/org_files.dart';

class HomePageModel extends ChangeNotifier {
  final AppDatabase _db;
  final OrgFilesService _orgFilesService;

  bool _isReloadingCache = false;

  HomePageModel(
      {required AppDatabase db, required OrgFilesService orgFilesService})
      : _db = db,
        _orgFilesService = orgFilesService;
  bool get isReloadingCache => _isReloadingCache;

  Future<void> changeOrgDirectory(String orgDirectory) async {
    await _orgFilesService.setOrgDirectory(orgDirectory);
    await reloadCache();
  }

  String? orgDirectory() {
    return _orgFilesService.orgDirectory;
  }

  Future<void> reloadCache() async {
    if (isReloadingCache) {
      return;
    }

    _isReloadingCache = true;
    notifyListeners();
    await _orgFilesService.recacheOrgFolder();
    _isReloadingCache = false;
    notifyListeners();
  }

  Future<List<OrgFilesWithFts5SnippetResult>> search(String query) async {
    return _db.OrgFilesWithFts5Snippet(query).get();
  }
}
