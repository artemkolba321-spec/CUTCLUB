import 'dart:convert'; import 'dart:io'; import 'package:path_provider/path_provider.dart'; import '../models/project.dart';
class ProjectStore {
 Future<File> get _file async {final d=await getApplicationSupportDirectory();await d.create(recursive:true);return File('${d.path}/cut_club_projects.json');}
 Future<List<CutProject>> load() async {final f=await _file;if(!await f.exists())return [];try{final v=jsonDecode(await f.readAsString()) as List<dynamic>;final p=v.whereType<Map<String,dynamic>>().map(CutProject.fromJson).toList();p.sort((a,b)=>b.updatedAt.compareTo(a.updatedAt));return p;}catch(_){return [];}}
 Future<void> save(List<CutProject> p) async {final f=await _file;await f.writeAsString(const JsonEncoder.withIndent('  ').convert(p.map((e)=>e.toJson()).toList()));}
}