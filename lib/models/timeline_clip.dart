class TimelineClip {
 TimelineClip({required this.id,required this.mediaPath,required this.track,required this.start,this.duration=5,this.effect='none',this.intensity=0.65});
 final String id,mediaPath; int track; double start,duration; String effect; double intensity;
 bool get isAudio=>const {'mp3','wav','flac','ogg','m4a','aac','opus'}.contains(mediaPath.split('.').last.toLowerCase());
 Map<String,dynamic> toJson()=>{'id':id,'mediaPath':mediaPath,'track':track,'start':start,'duration':duration,'effect':effect,'intensity':intensity};
 factory TimelineClip.fromJson(Map<String,dynamic> j)=>TimelineClip(id:j['id'] as String,mediaPath:j['mediaPath'] as String,track:(j['track'] as num?)?.toInt()??0,start:(j['start'] as num?)?.toDouble()??0,duration:(j['duration'] as num?)?.toDouble()??5,effect:j['effect'] as String? ?? 'none',intensity:(j['intensity'] as num?)?.toDouble()?? 0.65);
}