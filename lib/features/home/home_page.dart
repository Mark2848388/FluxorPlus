import 'package:flutter/material.dart';
import '../ai/ai_tutor_page.dart';
import '../learn/learn_page.dart';
import '../learn/screens.dart';
import '../../core/store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final pages = [_Dashboard(onAsk: () => setState(() => tab = 2), onProfile: () => setState(() => tab = 3)), const LearnPage(), const AiTutorPage(), const _ProfilePage()];
    return Scaffold(body: SafeArea(child: IndexedStack(index: tab, children: pages)), bottomNavigationBar: NavigationBar(
      selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      backgroundColor: const Color(0xFF11151D), indicatorColor: const Color(0xFF273653),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Главная'),
        NavigationDestination(icon: Icon(Icons.auto_stories_rounded), label: 'Обучение'),
        NavigationDestination(icon: Icon(Icons.bubble_chart_rounded), label: 'AI Tutor'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Профиль'),
      ],
    ));
  }
}

class _Dashboard extends StatelessWidget {
  final VoidCallback onAsk;
  final VoidCallback onProfile;
  const _Dashboard({required this.onAsk, required this.onProfile});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(22, 18, 22, 28), children: [
    Row(children: [Container(width: 42,height: 42,decoration: BoxDecoration(color: const Color(0xFF202C43),borderRadius: BorderRadius.circular(14)),child: const Icon(Icons.all_inclusive_rounded,color: Color(0xFFA9C0FF))), const SizedBox(width: 12), const Column(crossAxisAlignment: CrossAxisAlignment.start,children: [Text('FLUXOR PLUS',style: TextStyle(fontSize: 13,letterSpacing: 2.2,fontWeight: FontWeight.w800)),Text('Твоя территория знаний',style: TextStyle(color: Colors.white54,fontSize: 12))]), const Spacer(), GestureDetector(onTap: onProfile, child: const CircleAvatar(backgroundColor: Color(0xFF202633),child: Icon(Icons.person_outline)))]),
    const SizedBox(height: 34), const Text('Привет! 👋',style: TextStyle(fontSize: 29,fontWeight: FontWeight.w700)), const SizedBox(height: 7), const Text('Чему хочешь научиться сегодня?',style: TextStyle(color: Colors.white60,fontSize: 15)),
    const SizedBox(height: 24), Container(padding: const EdgeInsets.all(21),decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF263B61),Color(0xFF182438)],begin: Alignment.topLeft,end: Alignment.bottomRight),borderRadius: BorderRadius.circular(24)),child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [const Text('ТВОЙ AI-НАСТАВНИК',style: TextStyle(color: Color(0xFFB8CCFF),fontSize: 11,letterSpacing: 1.5,fontWeight: FontWeight.w700)),const SizedBox(height: 12),const Text('Разберёмся даже\nс самой сложной темой.',style: TextStyle(fontSize: 23,fontWeight: FontWeight.w700,height: 1.25)),const SizedBox(height: 18),FilledButton.icon(onPressed: onAsk,icon: const Icon(Icons.arrow_forward_rounded),label: const Text('Спросить Fluxor AI'))])),
    const SizedBox(height: 28), const Text('Направления',style: TextStyle(fontSize: 19,fontWeight: FontWeight.w700)), const SizedBox(height: 14),
    const Wrap(spacing: 10,runSpacing: 10,children: [
      _Topic(icon: Icons.school_rounded,title: 'Школа',subtitle: 'ВПР · ОГЭ · ЕГЭ'),_Topic(icon: Icons.code_rounded,title: 'Программирование',subtitle: 'Код и разработка'),_Topic(icon: Icons.translate_rounded,title: 'Языки',subtitle: 'Говорение и грамматика'),_Topic(icon: Icons.science_rounded,title: 'Наука',subtitle: 'Мир и открытия'),_Topic(icon: Icons.psychology_alt_rounded,title: 'Мышление',subtitle: 'Навыки и развитие'),_Topic(icon: Icons.explore_rounded,title: 'Ещё темы',subtitle: 'Открывай новое'),
    ]),
    const SizedBox(height: 28), const Text('Твой путь начинается с одного шага',style: TextStyle(color: Colors.white54,fontSize: 13)),
  ]);
}
class _Topic extends StatelessWidget { final IconData icon; final String title,subtitle; const _Topic({required this.icon,required this.title,required this.subtitle}); @override Widget build(BuildContext context)=>SizedBox(width: (MediaQuery.sizeOf(context).width-54)/2,child: GestureDetector(onTap: ()=>askAi(context,'Хочу учиться по направлению «$title» ($subtitle). Предложи темы и начни с первой.'),child: Container(padding: const EdgeInsets.all(15),decoration: BoxDecoration(color: const Color(0xFF141821),borderRadius: BorderRadius.circular(18),border: Border.all(color: Colors.white.withValues(alpha:.05))),child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[Icon(icon,color: const Color(0xFF9DB8FF),size:23),const SizedBox(height:13),Text(title,style: const TextStyle(fontWeight: FontWeight.w700)),const SizedBox(height:4),Text(subtitle,style: const TextStyle(color: Colors.white54,fontSize:11))])))); }
class _ProfilePage extends StatelessWidget { const _ProfilePage(); @override Widget build(BuildContext context)=>ListenableBuilder(listenable:Store.i,builder:(context,_)=>ListView(padding:const EdgeInsets.all(22),children:[const Text('Профиль',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),const SizedBox(height:8),const Text('Твой путь обучения',style:TextStyle(color:Colors.white60)),const SizedBox(height:22),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFF171D28),borderRadius:BorderRadius.circular(20)),child:Row(children:[const CircleAvatar(radius:28,backgroundColor:Color(0xFF263B61),child:Icon(Icons.person_outline_rounded,size:30)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(Store.i.name,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:17)),const Text('Локальный профиль',style:TextStyle(color:Colors.white54,fontSize:12))]))])),const SizedBox(height:16),_ProfileRow(icon:Icons.track_changes,title:'Мои цели',subtitle:'Выбери, чему хочешь научиться',page:const GoalsPage()),_ProfileRow(icon:Icons.insights_rounded,title:'Прогресс',subtitle:'Статистика появится по мере обучения',page:const ProgressPage()),_ProfileRow(icon:Icons.settings_outlined,title:'Настройки',subtitle:'Имя и голос',page:const SettingsPage()),const SizedBox(height:12),const Text('Облачная синхронизация и регистрация подключаются после добавления данных Supabase.',style:TextStyle(color:Colors.white54,fontSize:12,height:1.4))])); }
class _ProfileRow extends StatelessWidget { final IconData icon; final String title,subtitle; final Widget page; const _ProfileRow({required this.icon,required this.title,required this.subtitle,required this.page}); @override Widget build(BuildContext context)=>GestureDetector(onTap:()=>open(context,page),child:Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF141821),borderRadius:BorderRadius.circular(16)),child:Row(children:[Icon(icon,color:const Color(0xFF9DB8FF)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),Text(subtitle,style:const TextStyle(color:Colors.white54,fontSize:12))]))]))); }
