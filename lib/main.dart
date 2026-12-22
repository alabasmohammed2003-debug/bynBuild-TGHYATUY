import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color teal = Color(0xFF0A746E);
const Color darkTeal = Color(0xFF00796B);
const Color mint = Color(0xFF26A69A);
const Color canvas = Color(0xFFEAF7F6);
const Color orange = Color(0xFFF27121);
const Color ink = Color(0xFF1A2928);
const Color muted = Color(0xFF607674);

const List<Map<String, String>> services = [
  {'name': 'التغطية الإعلامية', 'category': 'تغطية', 'description': 'توثيق المؤتمرات والفعاليات ميدانيًا بالصور والتقارير والمحتوى الإعلامي.'},
  {'name': 'التصوير الفوتوغرافي', 'category': 'تصوير', 'description': 'تصوير المناسبات والمنتجات والبورتريه والمواقع.'},
  {'name': 'إنتاج الفيديو', 'category': 'فيديو', 'description': 'إنتاج التقارير والأفلام القصيرة والإعلانات ومقاطع الفعاليات.'},
  {'name': 'التصميم والهوية البصرية', 'category': 'تصميم', 'description': 'تصميم مواد الحملات والمنشورات والهويات والعروض.'},
  {'name': 'المونتاج', 'category': 'فيديو', 'description': 'تحرير الفيديو وإعداد نسخ مناسبة للنشر والمنصات الرقمية.'},
  {'name': 'التعليق الصوتي', 'category': 'صوت', 'description': 'تعليق صوتي للمحتوى الإعلاني والتقريري والوثائقي.'},
  {'name': 'التصوير الجوي', 'category': 'تصوير', 'description': 'لقطات جوية للمواقع والفعاليات والمشروعات.'},
  {'name': 'فريق إعلامي متكامل', 'category': 'فريق', 'description': 'تخطيط وتنفيذ التغطية وإنتاج المحتوى بفريق متكامل.'},
  {'name': 'الأفلام الوثائقية والتقارير', 'category': 'إنتاج', 'description': 'إعداد محتوى قصصي وتقارير عن المبادرات والمؤسسات والفعاليات.'},
  {'name': 'الاستوديو والمعدات', 'category': 'معدات', 'description': 'خدمات الاستوديو وتجهيزات الإنتاج الإعلامي حسب التوفر.'},
];

void main() => runApp(const TghyatiApp());

class TghyatiApp extends StatelessWidget {
  const TghyatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تغطيتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal, secondary: orange),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: canvas, foregroundColor: ink, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD8E9E6))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD8E9E6))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: teal, width: 1.5)),
        ),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainShell()),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  bool loading = true;
  List<Map<String, dynamic>> requests = [];

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('local_requests') ?? '[]';
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      if (mounted) {
        setState(() {
          requests = decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _createRequest(Map<String, dynamic> request) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = <String, dynamic>{...request, 'createdAt': DateTime.now().toIso8601String(), 'status': 'محفوظ على الجهاز'};
    final updated = [saved, ...requests];
    await prefs.setString('local_requests', jsonEncode(updated));
    if (!mounted) return;
    setState(() {
      requests = updated;
      selected = 2;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حُفظ الطلب على هذا الجهاز فقط. لم يُرسل إلى فريق تغطيتي.')));
  }

  Future<void> _openRequest({String? serviceName}) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => RequestForm(initialService: serviceName)),
    );
    if (result != null) await _createRequest(result);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(onRequest: () => _openRequest(), onServices: () => setState(() => selected = 1)),
      ServicesTab(onRequest: (name) => _openRequest(serviceName: name)),
      RequestsTab(requests: requests, loading: loading, onRequest: () => _openRequest()),
      const EventsTab(),
      const AccountTab(),
    ];
    const labels = ['الرئيسية', 'الخدمات', 'طلباتي', 'الفعاليات', 'حسابي'];
    const icons = [Icons.home_outlined, Icons.work_outline, Icons.receipt_long_outlined, Icons.event_outlined, Icons.person_outline];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: List.generate(labels.length, (index) => NavigationDestination(icon: Icon(icons[index]), label: labels[index])),
      ),
    );
  }
}

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            sliver: SliverList.list(children: [
              BrandHeader(),
              const SizedBox(height: 24),
              Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
              if (subtitle != null) ...[
                const SizedBox(height: 7),
                Text(subtitle!, style: const TextStyle(height: 1.6, color: muted)),
              ],
              const SizedBox(height: 20),
              child,
            ]),
          ),
        ],
      );
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.camera_alt_outlined, color: Colors.white)),
        const SizedBox(width: 10),
        const Text('تغطيتي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: teal)),
        const Spacer(),
        const Icon(Icons.circle, size: 9, color: orange),
        const SizedBox(width: 5),
        const Text('خدمات إعلامية', style: TextStyle(fontSize: 12, color: muted)),
      ]);
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onRequest, required this.onServices});
  final VoidCallback onRequest;
  final VoidCallback onServices;

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'اطلب تغطيتك بثقة',
        subtitle: 'خدمات إعلامية موثوقة للأفراد والمؤسسات، من الفكرة إلى التنفيذ.',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [teal, darkTeal]), borderRadius: BorderRadius.circular(26)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFFFC38F), size: 30),
              const SizedBox(height: 14),
              const Text('كل ما تحتاجه لإظهار قصتك', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('تصفح الخدمات الإعلامية وابدأ بتفاصيل طلبك.', style: TextStyle(color: Color(0xFFE1F5F2), height: 1.6)),
              const SizedBox(height: 18),
              FilledButton.icon(onPressed: onRequest, icon: const Icon(Icons.arrow_back), label: const Text('ابدأ طلبك'), style: FilledButton.styleFrom(backgroundColor: orange, foregroundColor: Colors.white)),
            ]),
          ),
          const SizedBox(height: 24),
          SectionTitle(title: 'خدمات مختارة', action: 'عرض الكل', onTap: onServices),
          const SizedBox(height: 12),
          ...services.take(3).map((service) => ServiceCard(service: service, onTap: () => onRequest())),
          const SizedBox(height: 18),
          const InfoNote(text: 'يمكنك تصفح التطبيق دون تسجيل. الطلبات في هذه الحزمة تحفظ محليًا فقط، ويلزم ربط الخادم قبل إرسالها للفريق.'),
        ]),
      );
}

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key, required this.onRequest});
  final ValueChanged<String> onRequest;
  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'الخدمات الإعلامية',
        subtitle: 'اختر الخدمة المناسبة واطلع على وصفها قبل إعداد طلبك.',
        child: Column(children: services.map((service) => ServiceCard(service: service, onTap: () => onRequest(service['name']!))).toList()),
      );
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, required this.onTap});
  final Map<String, String> service;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19), side: const BorderSide(color: Color(0xFFD8E9E6))),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: canvas, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.video_camera_back_outlined, color: teal)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(service['name']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 5),
                Text(service['description']!, style: const TextStyle(fontSize: 13, height: 1.5, color: muted)),
                const SizedBox(height: 8),
                Text('اطلب عرض سعر  ←', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: orange)),
              ])),
            ]),
          ),
        ),
      );
}

class RequestsTab extends StatelessWidget {
  const RequestsTab({super.key, required this.requests, required this.loading, required this.onRequest});
  final List<Map<String, dynamic>> requests;
  final bool loading;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'طلباتي',
        subtitle: 'الطلبات المحفوظة على هذا الجهاز في هذه النسخة.',
        child: loading
            ? const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: teal)))
            : requests.isEmpty
                ? EmptyState(icon: Icons.receipt_long_outlined, title: 'لا توجد طلبات محفوظة', message: 'ابدأ طلب خدمة، وسيظهر هنا على هذا الجهاز.', action: 'إنشاء طلب', onTap: onRequest)
                : Column(children: requests.map((request) => RequestCard(request: request)).toList()),
      );
}

class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request});
  final Map<String, dynamic> request;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('${request['service']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: ink))), _StatusPill(text: '${request['status']}')]),
          const SizedBox(height: 9),
          Text('المناسبة: ${request['occasion']}', style: const TextStyle(color: muted)),
          Text('التاريخ: ${request['date']}', style: const TextStyle(color: muted)),
          Text('الموقع: ${request['location']}', style: const TextStyle(color: muted)),
          const SizedBox(height: 8),
          const Text('ملاحظة: هذا الطلب محفوظ محليًا ولم يصل إلى فريق تغطيتي.', style: TextStyle(fontSize: 12, color: orange)),
        ]),
      );
}

class EventsTab extends StatelessWidget {
  const EventsTab({super.key});
  @override
  Widget build(BuildContext context) => const PageFrame(
        title: 'الفعاليات',
        subtitle: 'الفعاليات القادمة ستظهر هنا عند ربط التطبيق بواجهة الخادم.',
        child: EmptyState(icon: Icons.event_available_outlined, title: 'لا توجد فعاليات متاحة الآن', message: 'قائمة الفعاليات غير متصلة بالخادم في نسخة المصدر هذه.'),
      );
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'حسابي',
        subtitle: 'استخدم التطبيق للتصفح محليًا. لا توجد مصادقة أو حسابات موصولة في هذه الحزمة.',
        child: Column(children: const [
          _AccountTile(icon: Icons.person_outline, title: 'تسجيل الدخول', subtitle: 'يتطلب تهيئة مزود المصادقة قبل التفعيل.'),
          _AccountTile(icon: Icons.badge_outlined, title: 'الانضمام كمقدم خدمة', subtitle: 'يتطلب ربط نموذج التقديم بالخادم ولوحة الإدارة.'),
          _AccountTile(icon: Icons.support_agent_outlined, title: 'الدعم والمساعدة', subtitle: 'أضف قناة التواصل الرسمية قبل نشر التطبيق.'),
          SizedBox(height: 10),
          InfoNote(text: 'هذه حزمة Flutter قابلة للبناء كواجهة تطبيق. أرسل الطلبات والفعاليات ومقدمي الخدمات إلى الخادم بعد تهيئة واجهة API ومفاتيحها.'),
        ]),
      );
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [Icon(icon, color: teal), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: muted, fontSize: 12, height: 1.5))]))]),
      );
}

class RequestForm extends StatefulWidget {
  const RequestForm({super.key, this.initialService});
  final String? initialService;
  @override
  State<RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<RequestForm> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final occasionController = TextEditingController();
  final dateController = TextEditingController();
  final locationController = TextEditingController();
  final phoneController = TextEditingController();
  final detailsController = TextEditingController();
  late String selectedService;

  @override
  void initState() {
    super.initState();
    selectedService = widget.initialService ?? services.first['name']!;
  }

  @override
  void dispose() {
    nameController.dispose();
    occasionController.dispose();
    dateController.dispose();
    locationController.dispose();
    phoneController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  String? requiredText(String? value) => value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;

  void submit() {
    if (!formKey.currentState!.validate()) return;
    Navigator.of(context).pop(<String, dynamic>{
      'service': selectedService,
      'name': nameController.text.trim(),
      'occasion': occasionController.text.trim(),
      'date': dateController.text.trim(),
      'location': locationController.text.trim(),
      'phone': phoneController.text.trim(),
      'details': detailsController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تفاصيل طلب الخدمة')),
        body: SafeArea(
          child: Form(
            key: formKey,
            child: ListView(padding: const EdgeInsets.all(20), children: [
              const Text('أخبرنا بما تحتاج', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 25, color: ink)),
              const SizedBox(height: 6),
              const Text('يحفظ النموذج على الجهاز فقط في هذه النسخة.', style: TextStyle(color: muted)),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedService,
                decoration: const InputDecoration(labelText: 'الخدمة'),
                items: services.map((item) => DropdownMenuItem(value: item['name'], child: Text(item['name']!))).toList(),
                onChanged: (value) => setState(() => selectedService = value ?? selectedService),
              ),
              const SizedBox(height: 12),
              _input(nameController, 'الاسم الكامل', validator: requiredText),
              _input(occasionController, 'نوع المناسبة', validator: requiredText),
              _input(dateController, 'التاريخ المطلوب', hint: 'مثال: 2026-12-30', validator: requiredText),
              _input(locationController, 'الموقع / المدينة', validator: requiredText),
              _input(phoneController, 'رقم الواتساب', keyboard: TextInputType.phone, validator: (value) => value == null || value.trim().length < 8 ? 'أدخل رقمًا صالحًا' : null),
              _input(detailsController, 'تفاصيل الطلب', maxLines: 4, validator: (value) => value == null || value.trim().length < 10 ? 'اكتب عشرة أحرف على الأقل' : null),
              const SizedBox(height: 8),
              const InfoNote(text: 'لن يُرسل الطلب إلى الشركة قبل ربط خدمة API. بعد الحفظ ستجده في تبويب «طلباتي» على هذا الجهاز.'),
              const SizedBox(height: 18),
              FilledButton.icon(onPressed: submit, icon: const Icon(Icons.save_outlined), label: const Text('حفظ الطلب على الجهاز'), style: FilledButton.styleFrom(backgroundColor: orange, foregroundColor: Colors.white, padding: const EdgeInsets.all(15))),
            ]),
          ),
        ),
      );
}

Widget _input(TextEditingController controller, String label, {String? hint, int maxLines = 1, TextInputType? keyboard, String? Function(String?)? validator}) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(controller: controller, validator: validator, keyboardType: keyboard, maxLines: maxLines, decoration: InputDecoration(labelText: label, hintText: hint)),
    );

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: ink)), const Spacer(), if (action != null) TextButton(onPressed: onTap, child: Text(action!, style: const TextStyle(color: teal)))]);
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action, this.onTap});
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          Icon(icon, size: 42, color: mint),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: ink)),
          const SizedBox(height: 7),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(height: 1.6, color: muted)),
          if (action != null) ...[const SizedBox(height: 14), OutlinedButton(onPressed: onTap, child: Text(action!))],
        ]),
      );
}

class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFFFF5ED), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFFFD5B8))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline, color: orange, size: 20), const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF8B4A23), fontSize: 12, height: 1.6))) ]),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFEAF7F6), borderRadius: BorderRadius.circular(30)), child: Text(text, style: const TextStyle(color: teal, fontSize: 11, fontWeight: FontWeight.bold)));
}
