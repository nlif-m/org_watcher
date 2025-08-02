import 'package:flutter/material.dart';
import 'package:org_watcher/database.dart';
import 'package:org_watcher/pages/home.dart';
import 'package:org_watcher/pages/models/home_page_model.dart';
import 'package:org_watcher/services/org_files.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final prefs = await SharedPreferencesWithCache.create(cacheOptions: SharedPreferencesWithCacheOptions(allowList: null));

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => db),
        Provider(create: (_) => OrgFilesService(db: db, prefs: prefs))
      ],
      child: OrgWatcher(),
    ),
  );
}

class OrgWatcher extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChangeNotifierProvider(
        create: (_) => HomePageModel(db: context.read(), orgFilesService: context.read()),
        child: HomePage(),
      ),
    );
  }
}
