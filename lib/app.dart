import 'package:flutter/material.dart';
import 'screens/project_hub_screen.dart';
class CutClubApp extends StatelessWidget {
 const CutClubApp({super.key});
 @override Widget build(BuildContext context)=>MaterialApp(title:'Cut Club',debugShowCheckedModeBanner:false,
 theme:ThemeData(brightness:Brightness.dark,scaffoldBackgroundColor:const Color(0xFF0B0B10),
 colorScheme:const ColorScheme.dark(primary:Color(0xFF9B7BFF),surface:Color(0xFF14141C)),useMaterial3:true),
 home:const ProjectHubScreen());
}