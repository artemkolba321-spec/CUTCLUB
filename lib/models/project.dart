import 'timeline_clip.dart';
class CutProject {
 CutProject({required this.id,required this.name,required this.format,required this.createdAt,required this.updatedAt,List<String>? mediaPaths,List<TimelineClip>? clips}):mediaPaths=mediaPaths??[],clips=clips??[];
 final String id,format; String name; final DateTime createdAt; DateTime updatedAt; final List<String> mediaPaths; final List<TimelineClip> clips;
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'format':format,'createdAt':createdAt.toIso8601String(),'updatedAt':updatedAt.toIso8601String(),'mediaPaths':mediaPaths,'clips':clips.map((e)=>e.toJson()).toList()};
 factory CutProject.fromJson(Map<String,dynamic> j)=>CutProject(id:j['id'] as String,name:(j['name'] ?? j['title']) as String? ?? 'Untitled',format:j['format'] as String? ?? 'YouTube · 16:9',createdAt:DateTime.tryParse(j['createdAt'] as String? ?? '')??DateTime.now(),updatedAt:DateTime.tryParse(j['updatedAt'] as String? ?? '')??DateTime.now(),mediaPaths:(j['mediaPaths'] as List<dynamic>? ?? []).whereType<String>().toList(),clips:(j['clips'] as List<dynamic>? ?? []).whereType<Map<String,dynamic>>().map(TimelineClip.fromJson).toList());
}