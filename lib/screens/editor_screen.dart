import 'package:file_picker/file_picker.dart';import 'package:flutter/material.dart';
import '../services/media_tools.dart';import '../models/project.dart';import '../models/timeline_clip.dart';import '../widgets/effects_panel.dart';import '../widgets/media_bin.dart';import '../widgets/timeline_panel.dart';import '../widgets/video_preview.dart';
class EditorScreen extends StatefulWidget{const EditorScreen({super.key,required this.project,required this.onChanged});final CutProject project;final Future<void> Function() onChanged;@override State<EditorScreen> createState()=>_EditorScreenState();}
class _EditorScreenState extends State<EditorScreen>{String tab='BIN';String? selectedId,previewPath;bool importing=false,saving=false;
 TimelineClip? get selected{for(final c in widget.project.clips){if(c.id==selectedId)return c;}if(previewPath!=null)return TimelineClip(id:'preview',mediaPath:previewPath!,track:0,start:0);return null;}
 Future<void> changed()async{setState(()=>saving=true);try{await widget.onChanged();}finally{if(mounted)setState(()=>saving=false);}}
 Future<void> importMedia()async{setState(()=>importing=true);try{final r=await FilePicker.platform.pickFiles(type:FileType.media,allowMultiple:true);if(r!=null){for(final f in r.files){final p=f.path;if(p!=null&&!widget.project.mediaPaths.contains(p))widget.project.mediaPaths.add(p);}await changed();}}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Import failed: $e')));}if(mounted)setState(()=>importing=false);}
 bool audio(String p)=>const {'mp3','wav','flac','ogg','m4a','aac','opus'}.contains(p.split('.').last.toLowerCase());
 Future<void> drop(String p,int track,double start)async{final probed=await MediaTools.probeDuration(p);final seconds=probed?.inMilliseconds.toDouble();final c=TimelineClip(id:DateTime.now().microsecondsSinceEpoch.toString(),mediaPath:p,track:audio(p)?1:0,start:start,duration:seconds==null?5:(seconds/1000).clamp(0.5,99999).toDouble());setState(() { widget.project.clips.add(c); selectedId=c.id; previewPath=null; });await changed();}
 Future<void> removeMedia(String p)async{setState(() { widget.project.mediaPaths.remove(p); widget.project.clips.removeWhere((c)=>c.mediaPath==p); if(previewPath==p) previewPath=null; if(!widget.project.clips.any((c)=>c.id==selectedId)) selectedId=null; });await changed();}
 Future<void> deleteClip()async{setState(() { widget.project.clips.removeWhere((c)=>c.id==selectedId); selectedId=null; });await changed();}
 Future<void> updateClip(TimelineClip c)async{setState((){});await changed();}
 Future<void> exportProject() async {
  if(widget.project.clips.where((c)=>!c.isAudio).isEmpty){
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Add a video clip before exporting.')));return;
  }
  final directory=await FilePicker.platform.getDirectoryPath();
  if(directory==null)return;
  final output='$directory/${widget.project.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'),'_')}_export.mp4';
  if(mounted)setState(()=>saving=true);
  try{
   final result=await MediaTools.exportProject(clips:widget.project.clips,outputPath:output,onProgress:(message){
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message),duration:const Duration(seconds:2)));
   });
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(result.message)));
  }catch(e){
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Export failed: $e'),duration:const Duration(seconds:8)));
  }finally{if(mounted)setState(()=>saving=false);}
 }

 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back)),title:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.project.name,style:const TextStyle(fontSize:15)),Text(widget.project.format,style:const TextStyle(fontSize:10,color:Colors.grey))]),actions:[if(saving)const Padding(padding:EdgeInsets.all(12),child:SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2))),FilledButton.icon(onPressed:importing?null:importMedia,icon:const Icon(Icons.add),label:Text(importing?'Importing':'Import media')),const SizedBox(width:8),OutlinedButton.icon(onPressed:saving?null:exportProject,icon:const Icon(Icons.movie_creation_outlined),label:const Text('Export MP4')),const SizedBox(width:12)]),
 body:Column(children:[Container(height:44,color:const Color(0xFF14141C),child:Row(children:[for(final t in ['BIN','EFFECTS','AI'])InkWell(onTap:()=>setState(()=>tab=t),child:Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:14),decoration:BoxDecoration(border:Border(bottom:BorderSide(color:tab==t?const Color(0xFF9B7BFF):Colors.transparent,width:2))),child:Text(t,style:TextStyle(fontSize:10,color:tab==t?Colors.white:Colors.grey)))),const Spacer(),Text('${widget.project.clips.length} clips  ',style:const TextStyle(color:Colors.grey,fontSize:10))])),
 Expanded(child:Row(children:[if(tab=='BIN')MediaBin(paths:widget.project.mediaPaths,onImport:importMedia,onRemove:removeMedia,onPreview:(p)=>setState(() { previewPath=p; selectedId=null; })) else if(tab=='EFFECTS')SizedBox(width:260,child:EffectsPanel(clip:selectedId==null?null:selected,onChanged:updateClip)) else const SizedBox(width:260,child:Padding(padding:EdgeInsets.all(18),child:Text('Cut Club AI will operate this same timeline through structured editing commands. AI is not connected yet.'))),
 Expanded(child:Column(children:[Expanded(child:VideoPreview(clip:selected)),TimelinePanel(clips:widget.project.clips,selectedId:selectedId,onDrop:drop,onSelect:(c)=>setState(() { selectedId=c.id; previewPath=null; }),onMove:(c,v){c.start=v;updateClip(c);},onResize:(c,v){c.duration=v;updateClip(c);},onDelete:deleteClip)]))]))]));}
