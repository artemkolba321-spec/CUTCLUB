import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const CutClubApp());

abstract final class P {
  static const bg = Color(0xFF0B0B10), panel = Color(0xFF14141C);
  static const raised = Color(0xFF1B1B26), line = Color(0xFF292936);
  static const ink = Color(0xFFF4F2FA), muted = Color(0xFF92909F);
  static const accent = Color(0xFF9B7BFF), soft = Color(0xFF30264F);
}

class CutClubApp extends StatelessWidget {
  const CutClubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cut Club', debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: P.bg,
      colorScheme: const ColorScheme.dark(primary: P.accent, surface: P.panel),
      useMaterial3: true),
    home: const Hub(),
  );
}

class Project {
  Project({required this.id, required this.name, required this.format,
    required this.created, required this.updated, List<String>? media})
    : media = media ?? [];
  final String id, format;
  String name;
  final DateTime created;
  DateTime updated;
  final List<String> media;
  Map<String, dynamic> toJson() => {'id':id,'name':name,'format':format,
    'created':created.toIso8601String(),'updated':updated.toIso8601String(),'media':media};
  factory Project.fromJson(Map<String,dynamic> j) => Project(
    id:j['id'] as String, name:j['name'] as String? ?? 'Untitled',
    format:j['format'] as String? ?? 'YouTube · 16:9',
    created:DateTime.tryParse(j['created'] as String? ?? '') ?? DateTime.now(),
    updated:DateTime.tryParse(j['updated'] as String? ?? '') ?? DateTime.now(),
    media:(j['media'] as List<dynamic>? ?? []).whereType<String>().toList());
}

class Store {
  Future<File> get file async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive:true);
    return File('\${dir.path}/cut_club_projects.json');
  }
  Future<List<Project>> load() async {
    final f = await file;
    if (!await f.exists()) return [];
    try {
      final raw = jsonDecode(await f.readAsString()) as List<dynamic>;
      final items = raw.whereType<Map<String,dynamic>>().map(Project.fromJson).toList();
      items.sort((a,b)=>b.updated.compareTo(a.updated));
      return items;
    } catch (_) { return []; }
  }
  Future<void> save(List<Project> items) async {
    final f = await file;
    await f.writeAsString(const JsonEncoder.withIndent('  ')
      .convert(items.map((p)=>p.toJson()).toList()));
  }
}

class Hub extends StatefulWidget {
  const Hub({super.key});
  @override State<Hub> createState()=>_HubState();
}
class _HubState extends State<Hub> {
  final store=Store(), search=TextEditingController();
  List<Project> projects=[];
  bool loading=true;
  @override void initState(){super.initState(); _load();}
  @override void dispose(){search.dispose();super.dispose();}
  Future<void> _load() async {
    final result=await store.load();
    if(mounted)setState(() { projects=result; loading=false; });
  }
  Future<void> _save() async {
    try { await store.save(projects); }
    catch(e){if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Save failed: $e')));}
  }
  Future<void> _create() async {
    final details=await showDialog<List<String>>(context:context,builder:(_)=>const CreateDialog());
    if(details==null)return;
    final now=DateTime.now();
    final p=Project(id:now.microsecondsSinceEpoch.toString(),name:details[0],
      format:details[1],created:now,updated:now);
    setState(()=>projects.insert(0,p)); await _save(); if(mounted)_open(p);
  }
  Future<void> _open(Project p) async {
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>Editor(project:p,
      onChanged:() async {p.updated=DateTime.now(); await _save();})));
    if(mounted)setState((){});
  }
  Future<void> _rename(Project p) async {
    final c=TextEditingController(text:p.name);
    final value=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
      backgroundColor:P.raised,title:const Text('Rename project'),
      content:TextField(controller:c,autofocus:true),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,c.text.trim()),child:const Text('Save'))]));
    c.dispose();
    if(value==null||value.isEmpty)return;
    setState(()=>p.name=value); await _save();
  }
  Future<void> _delete(Project p) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      backgroundColor:P.raised,title:const Text('Delete project?'),
      content:Text('Remove "\${p.name}" from Cut Club? Original media files will stay untouched.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));
    if(yes!=true)return;
    setState(()=>projects.removeWhere((x)=>x.id==p.id)); await _save();
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Row(children:[
    if(MediaQuery.sizeOf(context).width>850) Container(width:220,color:const Color(0xFF101017),
      padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Row(children:[Icon(Icons.content_cut,color:P.accent),SizedBox(width:10),
          Text('CUT CLUB',style:TextStyle(fontWeight:FontWeight.w800,letterSpacing:1.4))]),
        const SizedBox(height:44),const Text('WORKSPACE',style:TextStyle(color:P.muted,fontSize:10)),
        const SizedBox(height:12),const Text('Projects',style:TextStyle(color:P.ink)),
        const Spacer(),const Text('LOCAL-FIRST · LINUX',style:TextStyle(color:P.muted,fontSize:9))])),
    Expanded(child:Column(children:[
      Container(height:72,padding:const EdgeInsets.symmetric(horizontal:28),
        decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:P.line))),
        child:Row(children:[const Text('YOUR CREATIVE SPACE',style:TextStyle(color:P.muted,letterSpacing:1)),
          const Spacer(),SizedBox(width:220,child:TextField(controller:search,
            onChanged:(_)=>setState((){}),decoration:const InputDecoration(hintText:'Search projects…',prefixIcon:Icon(Icons.search,size:18)))),
          const SizedBox(width:12),FilledButton.icon(onPressed:_create,
            icon:const Icon(Icons.add),label:const Text('New project'))])),
      Expanded(child:SingleChildScrollView(padding:const EdgeInsets.all(30),
        child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1200),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Make something worth watching.',style:TextStyle(fontSize:29,fontWeight:FontWeight.w700)),
            const SizedBox(height:8),const Text('Your projects are saved on this computer. No account required.',
              style:TextStyle(color:P.muted)),
            const SizedBox(height:26),Container(width:double.infinity,padding:const EdgeInsets.all(24),
              decoration:BoxDecoration(color:P.soft,borderRadius:BorderRadius.circular(14),border:Border.all(color:P.accent)),
              child:Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Start a new edit',style:TextStyle(fontSize:19,fontWeight:FontWeight.w700)),
                SizedBox(height:5),Text('Create a project and bring in your footage.',style:TextStyle(color:P.muted))])),
                FilledButton.icon(onPressed:_create,icon:const Icon(Icons.add),label:const Text('Create project'))])),
            const SizedBox(height:32),Row(children:[const Text('Recent projects',style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
              const Spacer(),if(loading)const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2))]),
            const SizedBox(height:14),
            Builder(builder:(context){
              final shown=projects.where((p)=>p.name.toLowerCase().contains(search.text.toLowerCase())).toList();
              if(!loading&&shown.isEmpty)return Container(width:double.infinity,padding:const EdgeInsets.all(30),
                decoration:BoxDecoration(color:P.panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:P.line)),
                child:Column(children:[const Icon(Icons.video_library_outlined,size:38,color:P.muted),
                  const SizedBox(height:10),const Text('No projects yet'),const SizedBox(height:12),
                  FilledButton(onPressed:_create,child:const Text('Create your first project'))]));
              return LayoutBuilder(builder:(context,b){
                final n=b.maxWidth>850?3:b.maxWidth>560?2:1;
                return Wrap(spacing:16,runSpacing:16,children:shown.map((p)=>SizedBox(
                  width:(b.maxWidth-(n-1)*16)/n,child:Card(color:P.panel,clipBehavior:Clip.antiAlias,
                    child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                      InkWell(onTap:()=>_open(p),child:Container(height:115,color:P.soft,
                        child:const Icon(Icons.movie_creation_outlined,size:42,color:Colors.white70))),
                      Padding(padding:const EdgeInsets.fromLTRB(14,12,8,8),child:Row(children:[
                        Expanded(child:InkWell(onTap:()=>_open(p),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                          Text(p.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w600)),
                          const SizedBox(height:5),Text('\${p.format} · \${p.media.length} files',
                            style:const TextStyle(color:P.muted,fontSize:10))]))),
                        IconButton(tooltip:'Rename',onPressed:()=>_rename(p),icon:const Icon(Icons.edit_outlined,size:17)),
                        PopupMenuButton<String>(onSelected:(v){if(v=='open')_open(p);if(v=='delete')_delete(p);if(v=='rename')_rename(p);},
                          itemBuilder:(_)=>const [PopupMenuItem(value:'open',child:Text('Open')),
                            PopupMenuItem(value:'rename',child:Text('Rename')),PopupMenuItem(value:'delete',child:Text('Delete'))])
                      ]))
                    ])))).toList());
              });
            })
          ]))))),
    ]))
  ]));
}

class CreateDialog extends StatefulWidget {
  const CreateDialog({super.key});
  @override State<CreateDialog> createState()=>_CreateDialogState();
}
class _CreateDialogState extends State<CreateDialog>{
  final name=TextEditingController(text:'Untitled project');
  String format='YouTube · 16:9';
  @override void dispose(){name.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AlertDialog(backgroundColor:P.raised,
    title:const Text('Create a project'),content:SizedBox(width:360,child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:name,autofocus:true,decoration:const InputDecoration(labelText:'Project name')),
      const SizedBox(height:16),DropdownButtonFormField<String>(value:format,
        decoration:const InputDecoration(labelText:'Video format'),
        items:const ['YouTube · 16:9','Shorts / Reels · 9:16','Square · 1:1','Custom format']
          .map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),
        onChanged:(v)=>setState(()=>format=v??format))])),
    actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),
      FilledButton(onPressed:()=>name.text.trim().isEmpty?null:Navigator.pop(context,[name.text.trim(),format]),
        child:const Text('Create'))]);
}

class Editor extends StatefulWidget{
  const Editor({super.key,required this.project,required this.onChanged});
  final Project project; final Future<void> Function() onChanged;
  @override State<Editor> createState()=>_EditorState();
}
class _EditorState extends State<Editor>{
  bool importing=false;
  Future<void> _import() async{
    setState(()=>importing=true);
    try{
      final result=await FilePicker.platform.pickFiles(type:FileType.media,allowMultiple:true,
        dialogTitle:'Import media into \${widget.project.name}');
      if(result!=null){
        for(final f in result.files){final path=f.path;if(path!=null&&!widget.project.media.contains(path))widget.project.media.add(path);}
        await widget.onChanged();if(mounted)setState((){});
      }
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Import failed: $e')));}
    if(mounted)setState(()=>importing=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(
    backgroundColor:P.bg,leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back)),
    title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(widget.project.name,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700)),
      Text(widget.project.format,style:const TextStyle(fontSize:10,color:P.muted))]),
    actions:[Padding(padding:const EdgeInsets.only(right:14),child:FilledButton.icon(
      onPressed:importing?null:_import,icon:const Icon(Icons.add),label:Text(importing?'Importing…':'Import media')))]),
    body:Column(children:[
      Container(height:45,color:P.panel,child:const Row(children:[
        Padding(padding:EdgeInsets.symmetric(horizontal:18),child:Text('▣  BIN',style:TextStyle(color:P.ink,fontSize:11))),
        Padding(padding:EdgeInsets.symmetric(horizontal:18),child:Text('✧  EFFECTS',style:TextStyle(color:P.muted,fontSize:11))),
        Padding(padding:EdgeInsets.symmetric(horizontal:18),child:Text('✦  AI',style:TextStyle(color:P.muted,fontSize:11)))])),
      Expanded(child:Row(children:[
        SizedBox(width:290,child:Container(color:P.panel,child:Column(children:[
          Padding(padding:const EdgeInsets.all(14),child:Row(children:[const Text('PROJECT BIN',style:TextStyle(color:P.muted,fontSize:10)),
            const Spacer(),IconButton(onPressed:_import,icon:const Icon(Icons.add,size:18))])),
          Expanded(child:widget.project.media.isEmpty?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
            const Icon(Icons.video_library_outlined,size:36,color:P.muted),const SizedBox(height:10),
            const Text('Your bin is empty'),const SizedBox(height:8),
            OutlinedButton(onPressed:_import,child:const Text('Import media'))]))
            :ListView.builder(itemCount:widget.project.media.length,itemBuilder:(context,i){
              final path=widget.project.media[i], name=path.split(Platform.pathSeparator).last;
              final exists=File(path).existsSync();
              return ListTile(dense:true,leading:Icon(exists?Icons.video_file_outlined:Icons.warning,color:exists?P.accent:Colors.orange),
                title:Text(name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11)),
                subtitle:Text(exists?'Media file':'File not found',style:const TextStyle(color:P.muted,fontSize:10)),
                trailing:IconButton(onPressed:()async{setState(()=>widget.project.media.removeAt(i));await widget.onChanged();},
                  icon:const Icon(Icons.close,size:15)));
            }))
        ]))),
        Expanded(child:Column(children:[
          const Expanded(flex:3,child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
            Icon(Icons.movie_outlined,size:58,color:P.line),SizedBox(height:12),
            Text('Preview',style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
            SizedBox(height:6),Text('Video playback engine is the next milestone.',style:TextStyle(color:P.muted,fontSize:11))]))),
          Container(height:190,color:P.panel,child:Column(children:[
            Padding(padding:const EdgeInsets.all(14),child:Row(children:[
              const Text('TIMELINE',style:TextStyle(color:P.muted,fontSize:10,letterSpacing:1)),
              const Spacer(),Text('\${widget.project.media.length} media files',style:const TextStyle(color:P.muted,fontSize:10))])),
            const Expanded(child:Center(child:Text('Editing tracks are coming next.',style:TextStyle(color:P.muted,fontSize:11))))
          ]))
        ]))
      ]))
    ]));
}
