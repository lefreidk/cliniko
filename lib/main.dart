import 'package:flutter/material.dart';

void main() => runApp(const ClinikoApp());

const blue = Color(0xFF1769AA);
const teal = Color(0xFF20B8A6);

class ClinikoApp extends StatefulWidget {
  const ClinikoApp({super.key});
  @override
  State<ClinikoApp> createState() => _ClinikoAppState();
}

class _ClinikoAppState extends State<ClinikoApp> {
  bool french = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Cliniko',
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF6F9FC), colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, secondary: teal), fontFamily: 'Roboto', appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Color(0xFF172B4D), elevation: 0)),
    home: HomeScreen(french: french, onLanguage: () => setState(() => french = !french)),
  );
}

class Doctor {
  final String name, specialty, location, rating, initials;
  final Color color;
  const Doctor(this.name, this.specialty, this.location, this.rating, this.initials, this.color);
}

const doctors = <Doctor>[
  Doctor('Dr. Amine Bensaïd', 'Cardiologie', 'Alger · Hydra', '4.9', 'AB', Color(0xFFDCEBFF)),
  Doctor('Dr. Sarah Mansouri', 'Pédiatrie', 'Alger · Kouba', '4.8', 'SM', Color(0xFFDDF7F0)),
  Doctor('Dr. Yacine Haddad', 'Dermatologie', 'Blida · Centre', '4.7', 'YH', Color(0xFFFFEBD9)),
  Doctor('Dr. Lina Belkacem', 'Médecine générale', 'Alger · Bab El Oued', '4.9', 'LB', Color(0xFFF0E5FF)),
];

class HomeScreen extends StatefulWidget {
  final bool french;
  final VoidCallback onLanguage;
  const HomeScreen({super.key, required this.french, required this.onLanguage});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String query = '';
  String specialty = '';
  @override
  Widget build(BuildContext context) {
    final fr = widget.french;
    final filtered = doctors.where((d) => ('${d.name} ${d.specialty} ${d.location}').toLowerCase().contains(query.toLowerCase()) && (specialty.isEmpty || d.specialty == specialty)).toList();
    return Directionality(textDirection: fr ? TextDirection.ltr : TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: Row(children: [Container(width: 38,height: 38,decoration: BoxDecoration(color: blue,borderRadius: BorderRadius.circular(12)),child: const Icon(Icons.medical_services_rounded,color: Colors.white,size: 22)), const SizedBox(width: 10), const Text('Cliniko',style: TextStyle(fontWeight: FontWeight.w800,letterSpacing: -.5)), const Spacer(), IconButton(tooltip: fr ? 'Passer en arabe' : 'Switch to French',onPressed: widget.onLanguage, icon: const Icon(Icons.language_rounded)), IconButton(onPressed: () => _notice(context, fr ? 'Les notifications seront disponibles prochainement.' : 'ستتوفر الإشعارات قريبًا.'), icon: const Icon(Icons.notifications_none_rounded))]),
      body: IndexedStack(index: tab, children: [ _home(fr, filtered), _appointments(fr), _profile(fr) ]),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: [NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: fr ? 'Accueil' : 'الرئيسية'), NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month_rounded), label: fr ? 'Rendez-vous' : 'مواعيدي'), NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person_rounded), label: fr ? 'Profil' : 'حسابي')]),
    ));
  }

  Widget _home(bool fr, List<Doctor> filtered) => ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 24), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [blue, Color(0xFF2F8BCB)], begin: Alignment.topRight, end: Alignment.bottomLeft), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(fr ? 'PRENEZ SOIN DE VOUS' : 'اهتم بصحتك اليوم', style: const TextStyle(color: Colors.white70,fontWeight: FontWeight.w700,fontSize: 12,letterSpacing: 1)), const SizedBox(height: 9), Text(fr ? 'Votre santé,\nnotre priorité.' : 'صحتك أولويتنا،\nوالرعاية أقرب إليك.',style: const TextStyle(color: Colors.white,fontSize: 25,fontWeight: FontWeight.w800,height: 1.25)), const SizedBox(height: 9), Text(fr ? 'Trouvez un médecin et prenez rendez-vous facilement.' : 'اعثر على طبيب مناسب واحجز موعدك بكل سهولة.',style: const TextStyle(color: Colors.white,height: 1.5)), const SizedBox(height: 16), Row(children: [const Icon(Icons.verified_user_outlined,color: Colors.white,size: 18), const SizedBox(width: 7), Text(fr ? 'Des soins plus simples, près de vous' : 'رعاية أسهل، بالقرب منك',style: const TextStyle(color: Colors.white,fontSize: 12,fontWeight: FontWeight.w600))])]),
    const SizedBox(height: 22), Text(fr ? 'Rechercher un médecin' : 'ابحث عن طبيب',style: const TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: Color(0xFF172B4D))), const SizedBox(height: 11), TextField(textDirection: fr ? TextDirection.ltr : TextDirection.rtl, onChanged: (v) => setState(() => query = v), decoration: InputDecoration(hintText: fr ? 'Nom, spécialité, ville...' : 'اسم الطبيب، التخصص، الولاية...',prefixIcon: const Icon(Icons.search_rounded),filled: true,fillColor: Colors.white,contentPadding: const EdgeInsets.symmetric(vertical: 15),border: OutlineInputBorder(borderRadius: BorderRadius.circular(15),borderSide: BorderSide.none))),
    const SizedBox(height: 22), Row(children: [Expanded(child: Text(fr ? 'Spécialités' : 'التخصصات الطبية',style: const TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: Color(0xFF172B4D)))), TextButton(onPressed: () => setState(() => specialty = ''),child: Text(fr ? 'Tout voir' : 'عرض الكل'))]), const SizedBox(height: 7), SizedBox(height: 105, child: ListView(scrollDirection: Axis.horizontal,children: [ _specialty(fr ? 'Cardiologie' : 'القلب',Icons.favorite_rounded,'Cardiologie',const Color(0xFFFFE6E7)), _specialty(fr ? 'Pédiatrie' : 'الأطفال',Icons.child_care_rounded,'Pédiatrie',const Color(0xFFDDF7F0)), _specialty(fr ? 'Dermatologie' : 'الجلدية',Icons.spa_rounded,'Dermatologie',const Color(0xFFFFEBD9)), _specialty(fr ? 'Généraliste' : 'طب عام',Icons.medical_services_rounded,'Médecine générale',const Color(0xFFE1ECFF)) ])),
    const SizedBox(height: 19), Text(fr ? 'Médecins recommandés' : 'أطباء مقترحون',style: const TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: Color(0xFF172B4D))), const SizedBox(height: 12), if(filtered.isEmpty) Padding(padding: const EdgeInsets.all(20),child: Text(fr ? 'Aucun médecin trouvé.' : 'لم يتم العثور على أطباء.',textAlign: TextAlign.center)) else ...filtered.map((d) => _doctorCard(d, fr)),
    const SizedBox(height: 10), Container(padding: const EdgeInsets.all(15),decoration: BoxDecoration(color: const Color(0xFFE5F7F4),borderRadius: BorderRadius.circular(16)),child: Row(children: [const Icon(Icons.lock_outline_rounded,color: teal),const SizedBox(width: 10),Expanded(child: Text(fr ? 'Vos informations de santé doivent rester confidentielles.' : 'خصوصية معلوماتك الصحية وأمانها من أولوياتنا.',style: const TextStyle(color: Color(0xFF226E68),fontSize: 12,height: 1.5,fontWeight: FontWeight.w600))) ]))
  ]);

  Widget _specialty(String label, IconData icon, String value, Color bg) => GestureDetector(onTap: () => setState(() => specialty = specialty == value ? '' : value),child: Container(width: 92,margin: const EdgeInsetsDirectional.only(end: 10),padding: const EdgeInsets.symmetric(vertical: 12,horizontal: 6),decoration: BoxDecoration(color: specialty == value ? const Color(0xFFDCEBFF) : Colors.white,borderRadius: BorderRadius.circular(16),border: Border.all(color: specialty == value ? blue : Colors.transparent)),child: Column(children: [Container(width: 43,height: 43,decoration: BoxDecoration(color: bg,borderRadius: BorderRadius.circular(14)),child: Icon(icon,color: blue)),const SizedBox(height: 7),Text(label,textAlign: TextAlign.center,style: const TextStyle(fontSize: 11,fontWeight: FontWeight.w700,color: Color(0xFF35445C))) ])));

  Widget _doctorCard(Doctor d, bool fr) => Container(margin: const EdgeInsets.only(bottom: 12),padding: const EdgeInsets.all(13),decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.circular(18),border: Border.all(color: const Color(0xFFEAF0F6))),child: Column(children: [Row(children: [Container(width: 58,height: 58,decoration: BoxDecoration(color: d.color,borderRadius: BorderRadius.circular(17)),child: Center(child: Text(d.initials,style: const TextStyle(color: blue,fontWeight: FontWeight.w800,fontSize: 17)))),const SizedBox(width: 12),Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [Text(d.name,style: const TextStyle(fontWeight: FontWeight.w800,color: Color(0xFF172B4D))),const SizedBox(height: 4),Text(d.specialty,style: const TextStyle(color: blue,fontSize: 12,fontWeight: FontWeight.w600)),const SizedBox(height: 5),Row(children: [const Icon(Icons.location_on_outlined,size: 14,color: Colors.grey),const SizedBox(width: 3),Flexible(child: Text(d.location,style: const TextStyle(color: Colors.grey,fontSize: 11),overflow: TextOverflow.ellipsis))])])),Container(padding: const EdgeInsets.symmetric(horizontal: 7,vertical: 5),decoration: BoxDecoration(color: const Color(0xFFFFF4D8),borderRadius: BorderRadius.circular(9)),child: Row(children: [const Icon(Icons.star_rounded,size: 15,color: Color(0xFFE3A008)),const SizedBox(width: 3),Text(d.rating,style: const TextStyle(fontWeight: FontWeight.w800,fontSize: 12))]))]),const SizedBox(height: 12),SizedBox(width: double.infinity,child: FilledButton(onPressed: () => _notice(context, fr ? 'La réservation réelle sera activée après la configuration de la base de données.' : 'سيتم تفعيل الحجز الحقيقي بعد إعداد قاعدة البيانات.'),style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE8F2FF),foregroundColor: blue,elevation: 0,shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),child: Text(fr ? 'Prendre rendez-vous' : 'احجز موعدًا')))]));

  Widget _appointments(bool fr) => Center(child: Padding(padding: const EdgeInsets.all(28),child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [Container(width: 90,height: 90,decoration: BoxDecoration(color: const Color(0xFFE1ECFF),borderRadius: BorderRadius.circular(28)),child: const Icon(Icons.calendar_month_rounded,size: 42,color: blue)),const SizedBox(height: 18),Text(fr ? 'Vos rendez-vous' : 'مواعيدي',style: const TextStyle(fontSize: 23,fontWeight: FontWeight.w800)),const SizedBox(height: 8),Text(fr ? 'Vos rendez-vous réservés apparaîtront ici après activation du compte et de la base de données.' : 'ستظهر مواعيدك المحجوزة هنا بعد تفعيل الحسابات وقاعدة البيانات.',textAlign: TextAlign.center,style: const TextStyle(color: Colors.grey,height: 1.6)),const SizedBox(height: 15),OutlinedButton(onPressed: () => setState(() => tab = 0),child: Text(fr ? 'Trouver un médecin' : 'ابحث عن طبيب'))])));
  Widget _profile(bool fr) => ListView(padding: const EdgeInsets.all(20),children: [Container(padding: const EdgeInsets.all(22),decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.circular(22)),child: Column(children: [Container(width: 75,height: 75,decoration: BoxDecoration(color: const Color(0xFFE1ECFF),borderRadius: BorderRadius.circular(25)),child: const Icon(Icons.person_rounded,size: 40,color: blue)),const SizedBox(height: 12),Text(fr ? 'Bienvenue sur Cliniko' : 'مرحبًا بك في Cliniko',style: const TextStyle(fontSize: 20,fontWeight: FontWeight.w800)),const SizedBox(height: 6),Text(fr ? 'Connectez-vous pour gérer votre santé.' : 'سجّل الدخول لإدارة مواعيدك الطبية.',style: const TextStyle(color: Colors.grey)),const SizedBox(height: 18),SizedBox(width: double.infinity,child: FilledButton(onPressed: () => _notice(context, fr ? 'L’inscription et la connexion seront ajoutées dans la prochaine étape.' : 'ستتم إضافة التسجيل وتسجيل الدخول في المرحلة التالية.'),child: Text(fr ? 'Se connecter / Créer un compte' : 'تسجيل الدخول / إنشاء حساب')))])),const SizedBox(height: 16),Card(color: Colors.white,elevation: 0,child: Column(children: [ListTile(leading: const Icon(Icons.language_rounded,color: blue),title: Text(fr ? 'Langue' : 'اللغة'),subtitle: Text(fr ? 'Français' : 'العربية'),trailing: const Icon(Icons.swap_horiz_rounded),onTap: widget.onLanguage),const Divider(height: 1),ListTile(leading: const Icon(Icons.help_outline_rounded,color: blue),title: Text(fr ? 'Aide et assistance' : 'المساعدة والدعم'),onTap: () => _notice(context, fr ? 'Le support sera bientôt disponible.' : 'ستتوفر خدمة الدعم قريبًا.'))]))]);
}

void _notice(BuildContext context, String message) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message),behavior: SnackBarBehavior.floating,duration: const Duration(seconds: 3))); }
