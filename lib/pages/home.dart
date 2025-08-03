import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:org_flutter/org_flutter.dart';
import 'package:org_watcher/database.dart';
import 'package:org_watcher/pages/file.dart';
import 'package:org_watcher/pages/models/home_page_model.dart';
import 'package:org_watcher/utils/logger.dart' show Log;
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  Future<List<OrgFilesWithFts5SnippetResult>>? searchFuture;
  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<HomePageModel>();

    final isCacheReloading = model.isReloadingCache;
    return SafeArea(
      child: Scaffold(
          appBar: AppBar(
            title: Text("Current org folder: ${model.orgDirectory()}", maxLines: 2, style: TextStyle(fontSize: 16),),
            actions: [
              IconButton(
                  icon: Icon(Icons.settings),
                  onPressed: () async {
                    final dir = await FilePicker.platform
                        .getDirectoryPath(dialogTitle: "Select org directory");
                    if (dir != null) {
                      Log.i.i("User select directory $dir");
                      await model.changeOrgDirectory(dir);
                    }
                  }),
              IconButton(
                icon: Icon(Icons.reset_tv),
                onPressed: () async {
                  Log.i.i("Reloading org cache");
                  await model.reloadCache();
                },
              ),
            ],
          ),
          body: isCacheReloading
              ? Center(
                  child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Reloading cache...",
                            style: TextStyle(fontSize: 20)),
                        SizedBox(height: 20),
                        CircularProgressIndicator(),
                      ]),
                )
              : GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.velocity.pixelsPerSecond.dx > 0) {
                      setState(() {
                        searchFuture = null;
                        searchController.clear();
                      });
                    }
                  },
                  child: Center(
                      child: Column(children: [
                    TextField(
                        controller: searchController,
                        onChanged: (v) {
                          if (v.isEmpty) {
                            searchFuture = null;
                          } else {
                            searchFuture = model.search(v);
                          }
                          setState(() {});
                        }),
                    searchFuture == null
                        ? Center(
                            child: Text("Start searching",
                                style: TextStyle(fontSize: 20)))
                        : Expanded(
                            child: FutureBuilder(
                              future: searchFuture,
                              initialData: <OrgFilesWithFts5SnippetResult>[],
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  debugPrintStack(
                                      stackTrace: snapshot.stackTrace);
                                  return Text(snapshot.stackTrace.toString());
                                }

                                if (!snapshot.hasData) {
                                  return CircularProgressIndicator();
                                }

                                final files = snapshot.data ??
                                    <OrgFilesWithFts5SnippetResult>[];
                                return ListView.builder(
                                  itemCount: files.length,
                                  itemBuilder: (context, index) {
                                    final orgFile = files[index];
                                    return ListTile(
                                      contentPadding:
                                          EdgeInsetsGeometry.all(10),
                                      title: Text(
                                        orgFile.filename,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      subtitle:
                                          orgFile.snippetorgFiles163 == null
                                              ? null
                                              : ConstrainedBox(
                                                  constraints: BoxConstraints(
                                                      maxHeight: 1000),
                                                  child: OrgText(
                                                    orgFile.snippetorgFiles163!,
                                                  ),
                                                ),
                                      onTap: () => Navigator.of(context).push(
                                          FilePage.route(FilePage(
                                              filename: orgFile.filename,
                                              content: orgFile.content))),
                                    );
                                  },
                                );
                              },
                            ),
                          )
                  ])),
                )),
    );
  }
}
