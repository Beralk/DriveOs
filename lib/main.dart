import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const bg = Color(0xFF090D14);
const panel = Color(0xB91A2230);
const mint = Color(0xFF9CE8D4);
const _channel = MethodChannel('driveos/apps');

void main() => runApp(const DriveOS());

class DriveApp {
  final String name, packageName, emoji, uri;
  const DriveApp(this.name, this.packageName, this.emoji, {this.uri = ''});
  Map<String, dynamic> toJson() => {'name':name,'packageName':packageName,'emoji':emoji,'uri':uri};
  factory DriveApp.fromJson(Map<String,dynamic> j) => DriveApp(j['name']??'App',j['packageName']??'',j['emoji']??'◉',uri:j['uri']??'');
}

class DriveOS extends StatelessWidget {
  const DriveOS({super.key});
  @override Widget build(BuildContext context) => MaterialApp(title:'DriveOS',debugShowCheckedModeBanner:false,theme:ThemeData.dark(useMaterial3:true).copyWith(scaffoldBackgroundColor:bg,colorScheme:const ColorScheme.dark(primary:mint,surface:Color(0xFF141B26))),home:const Dashboard());
}

class Dashboard extends StatefulWidget { const Dashboard({super.key}); @override State<Dashboard> createState()=>_DashboardState(); }
class _DashboardState extends State<Dashboard> {
  bool simulator = false;
  List<DriveApp> apps = [const DriveApp('Spotify','com.spotify.music','♫'),const DriveApp('Google Maps','com.google.android.apps.maps','↗'),const DriveApp('YouTube Music','com.google.android.apps.youtube.music','♪'),const DriveApp('Phone','com.google.android.dialer','☎'),const DriveApp('Settings','com.android.settings','⚙')];
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {final p=await SharedPreferences.getInstance();final raw=p.getString('apps');if(raw!=null){try{setState(()=>apps=(jsonDecode(raw) as List).map((e)=>DriveApp.fromJson(e)).toList());}catch(_){}}}
  Future<void> _save() async {final p=await SharedPreferences.getInstance();await p.setString('apps',jsonEncode(apps.map((e)=>e.toJson()).toList()));}
  Future<void> _launch(DriveApp a) async {try{if(a.packageName.isNotEmpty){await _channel.invokeMethod('launchApp',{'packageName':a.packageName});return;}if(a.uri.isNotEmpty){final u=Uri.tryParse(a.uri);if(u!=null)await launchUrl(u,mode:LaunchMode.externalApplication);}}catch(_){_snack('Could not open ${a.name}. Check the package ID or install the app.');}}
  void _snack(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s),behavior:SnackBarBehavior.floating));
  Future<void> _addApp() async {final name=TextEditingController(),pkg=TextEditingController(),emoji=TextEditingController(text:'◉');await showDialog(context:context,builder:(c)=>AlertDialog(backgroundColor:const Color(0xFF18212D),title:const Text('Add app shortcut'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'App name')),TextField(controller:pkg,decoration:const InputDecoration(labelText:'Android package ID (optional)')),TextField(controller:emoji,decoration:const InputDecoration(labelText:'Icon / emoji'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty){setState(()=>apps.add(DriveApp(name.text.trim(),pkg.text.trim(),emoji.text.trim().isEmpty?'◉':emoji.text.trim())));_save();}Navigator.pop(c);},child:const Text('Add'))]));}
  @override Widget build(BuildContext context){final wide=MediaQuery.sizeOf(context).width>760;return Scaffold(body:SafeArea(child:Stack(children:[Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(center:const Alignment(-.8,-.9),radius:1.4,colors:[const Color(0xFF1C3340),bg])))),Padding(padding:EdgeInsets.all(wide?28:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.directions_car_filled_rounded,color:mint,size:26),const SizedBox(width:10),const Text('DriveOS',style:TextStyle(fontSize:23,fontWeight:FontWeight.w700,letterSpacing:.3)),const Spacer(),_chip(simulator?'SIMULATOR':'DRIVE MODE'),IconButton(tooltip:'Add app',onPressed:_addApp,icon:const Icon(Icons.add_circle_outline,color:mint)),PopupMenuButton<String>(onSelected:(v){setState(()=>simulator=v=='sim');},itemBuilder:(_)=>const [PopupMenuItem(value:'drive',child:Text('Drive mode')),PopupMenuItem(value:'sim',child:Text('Simulator mode'))],icon:const Icon(Icons.tune))]),const SizedBox(height:wide?26:16),Expanded(child:wide?_wideLayout():_phoneLayout()),const SizedBox(height:10),Row(children:[const Icon(Icons.wifi,color:Colors.white38,size:15),const SizedBox(width:6),const Text('DRIVEOS • LOCAL DASHBOARD',style:TextStyle(color:Colors.white38,fontSize:10,letterSpacing:1.4)),const Spacer(),Text(simulator?'Testing interface':'Ready to drive',style:const TextStyle(color:mint,fontSize:11))])]))])));}
  Widget _wideLayout()=>Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(flex:5,child:_heroCard()),SizedBox(height:wide?26:16),Expanded(flex:6,child:_appsCard())]);
  Widget _phoneLayout()=>Column(children:[SizedBox(height:190,child:_heroCard()),const SizedBox(height:14),Expanded(child:_appsCard())]);
  Widget _heroCard()=>_glass(padding:const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('GOOD DAY',style:TextStyle(color:mint,fontSize:11,letterSpacing:2,fontWeight:FontWeight.w700)),const Spacer(),Text(TimeOfDay.now().format(context),style:const TextStyle(fontSize:wideFont,fontWeight:FontWeight.w300,letterSpacing:-2)),const SizedBox(height:4),Text(_date(),style:const TextStyle(color:Colors.white60,fontSize:13)),const Spacer(),Row(children:[_metric(Icons.navigation_rounded,'Navigation'),const SizedBox(width:16),_metric(Icons.music_note_rounded,'Media')]) ]));
  String _date(){final n=DateTime.now();const m=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];return '${m[n.month-1]} ${n.day}, ${n.year}';}
  Widget _appsCard()=>_glass(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Text('YOUR APPS',style:TextStyle(fontSize:11,letterSpacing:1.8,color:Colors.white60,fontWeight:FontWeight.w700)),const Spacer(),Text('${apps.length} shortcuts',style:const TextStyle(color:Colors.white38,fontSize:11))]),const SizedBox(height:14),Expanded(child:LayoutBuilder(builder:(context,c){final count=c.maxWidth>480?4:3;return GridView.builder(itemCount:apps.length+1,gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:count,childAspectRatio:1.12,crossAxisSpacing:10,mainAxisSpacing:10),itemBuilder:(context,i){if(i==apps.length)return _appTile('Add app','＋',_addApp);final a=apps[i];return GestureDetector(onLongPress:()=>_remove(a),child:_appTile(a.name,a.emoji,()=>_launch(a)));});}))]));
  Widget _appTile(String name,String emoji,VoidCallback tap)=>Material(color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(18),onTap:tap,child:Container(decoration:BoxDecoration(color:Colors.white.withOpacity(.045),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white.withOpacity(.075))),padding:const EdgeInsets.all(8),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:27,color:mint)),const SizedBox(height:8),Text(name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600))]))));
  Widget _glass({required Widget child,required EdgeInsets padding})=>Container(padding:padding,decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(26),border:Border.all(color:Colors.white.withOpacity(.11)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.18),blurRadius:28,offset:const Offset(0,12))]),child:child);
  Widget _chip(String s)=>Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:6),decoration:BoxDecoration(color:mint.withOpacity(.10),borderRadius:BorderRadius.circular(30),border:Border.all(color:mint.withOpacity(.22))),child:Text(s,style:const TextStyle(color:mint,fontSize:9,fontWeight:FontWeight.w700,letterSpacing:1)));
  Widget _metric(IconData i,String s)=>Row(children:[Icon(i,color:mint,size:16),const SizedBox(width:6),Text(s,style:const TextStyle(color:Colors.white70,fontSize:11))]);
  void _remove(DriveApp a){showDialog(context:context,builder:(c)=>AlertDialog(title:Text('Remove ${a.name}?'),content:const Text('Remove this shortcut from DriveOS?'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),FilledButton(onPressed:(){setState(()=>apps.remove(a));_save();Navigator.pop(c);},child:const Text('Remove'))]));}
}
const double wideFont=62;
