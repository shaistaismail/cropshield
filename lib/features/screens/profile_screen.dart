import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../../core/widgets/profile_avater.dart';
import '../providers/auth_provider.dart';
import 'analytics_screen.dart';

// ---------------------------------------------------------------------
//  Dropdown ka data (yahin file mein, alag file ki zarurat nahi)
// ---------------------------------------------------------------------
const List<String> _cities = [
  'Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan',
  'Gujranwala', 'Gujrat', 'Sialkot', 'Peshawar', 'Quetta', 'Hyderabad',
  'Bahawalpur', 'Sargodha', 'Sahiwal', 'Sukkur', 'Larkana', 'Mardan',
  'Abbottabad', 'Jhelum', 'Okara', 'Rahim Yar Khan', 'Dera Ghazi Khan',
];

const List<String> _categories = [
  'Wheat', 'Rice', 'Cotton', 'Sugarcane', 'Maize', 'Vegetables', 'Fruits',
];

const List<String> _codes = ['+92', '+91', '+93', '+966', '+971', '+44', '+1'];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _greenLight = Color(0xFF3DBE54);
  static const _greenDark = Color(0xFF0F6B20);
  static const _radius = 10.0;

  // ------------------------------------------------------------------
  //  Edit Profile
  // ------------------------------------------------------------------
  Future<void> _editProfile(BuildContext context) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _EditProfileSheet(),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile update ho gaya'),
          backgroundColor: _greenDark,
        ),
      );
    }
  }

  // ------------------------------------------------------------------
  //  Logout
  // ------------------------------------------------------------------
  Future<void> _logout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: Container(
          height: 54,
          width: 54,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEE),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.logout_rounded,
              color: Color(0xFFE53935), size: 28),
        ),
        title: const Text('Logout karein?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Aap ko dobara login karna parega.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dCtx, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radius)),
            ),
            child: const Text('Cancel',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radius)),
            ),
            child: const Text('Logout',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  void _help(BuildContext context) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: Container(
          height: 54,
          width: 54,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.support_agent_rounded,
              color: AppColors.primary, size: 28),
        ),
        title: const Text('Help & Support',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Madad ke liye "Expert Advice" mein kisi expert se baat karein.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dCtx),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radius)),
            ),
            child:
            const Text('OK', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dCtx);
              Navigator.pushNamed(context, AppRoutes.experts);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_radius)),
            ),
            child: const Text('Expert se baat',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Menu pieces
  // ------------------------------------------------------------------
  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xFF5B7A62),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _group(List<Widget> items) {
    final children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      children.add(items[i]);
      if (i != items.length - 1) {
        children.add(const Divider(height: 1, indent: 72, endIndent: 16));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _greenDark.withValues(alpha: 0.10),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    List<Color> colors = const [_greenLight, _greenDark],
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: _greenLight.withValues(alpha: 0.15),
      highlightColor: _greenLight.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.last.withValues(alpha: 0.30),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 23),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B2B1F),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7C70),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF9CB5A2), size: 24),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Header
  // ------------------------------------------------------------------
  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      ),
    );
  }

  Widget _header(BuildContext context, AuthProvider auth) {
    final user = auth.user;
    final role = (user?.role ?? 'farmer');
    final roleText =
    role.isEmpty ? 'Farmer' : role[0].toUpperCase() + role.substring(1);
    final city = (user?.city ?? '').trim();
    final phone = (user?.phone ?? '').trim();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 10, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2EAD3F), AppColors.primary, Color(0xFF0B5A1A)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
        boxShadow: [
          BoxShadow(
            color: Color(0x401B8A2E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ProfileHeaderPainter()),
          ),
          Positioned(
            top: 40,
            left: 4,
            child: Icon(Icons.eco,
                color: Colors.white.withValues(alpha: 0.10), size: 44),
          ),
          Positioned(
            bottom: 10,
            right: 4,
            child: Icon(Icons.spa,
                color: Colors.white.withValues(alpha: 0.09), size: 50),
          ),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Row(
                    children: [
                      _roundIcon(
                          Icons.edit_rounded, () => _editProfile(context)),
                      const SizedBox(width: 8),
                      _roundIcon(
                        Icons.settings_rounded,
                            () => Navigator.pushNamed(context, AppRoutes.settings),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const ProfileAvatarPicker(radius: 50),
              const SizedBox(height: 14),
              Text(
                auth.displayName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 10),

              // Chips (category Firestore se aati hai)
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(auth.uid)
                    .snapshots(),
                builder: (context, snap) {
                  final category =
                  (snap.data?.data()?['category'] ?? '').toString().trim();
                  return Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip(Icons.verified_user_rounded, roleText),
                      if (city.isNotEmpty)
                        _chip(Icons.location_on_rounded, city),
                      if (category.isNotEmpty)
                        _chip(Icons.category_rounded, category),
                      if (phone.isNotEmpty) _chip(Icons.phone_rounded, phone),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Build
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(context, auth),

          _sectionTitle('PROFILE'),
          _group([
            _item(
              icon: Icons.person_rounded,
              title: 'Edit Profile',
              subtitle: 'City, phone aur category badlein',
              onTap: () => _editProfile(context),
            ),
          ]),

          _sectionTitle('MERI KHETI'),
          _group([
            _item(
              icon: Icons.agriculture_rounded,
              title: 'My Farms',
              subtitle: 'Apne khet dekhein aur manage karein',
              onTap: () => Navigator.pushNamed(context, AppRoutes.myFarms),
            ),
            _item(
              icon: Icons.description_rounded,
              title: 'My Reports',
              subtitle: 'Pichle scans aur bimariyon ki report',
              onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
            ),
            _item(
              icon: Icons.bar_chart_rounded,
              title: 'Crop Analytics',
              subtitle: 'Fasal ki sehat ke chart',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) =>_WithBackButton(child: AnalyticsScreen())  ),
              ),
            ),
          ]),

          _sectionTitle('MADAD'),
          _group([
            _item(
              icon: Icons.support_agent_rounded,
              title: 'Expert Chat',
              subtitle: 'Crop doctor se seedhi baat',
              colors: const [Color(0xFF42A5F5), Color(0xFF1565C0)],
              onTap: () => Navigator.pushNamed(context, AppRoutes.experts),
            ),
            _item(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'Madad aur rehnumai',
              colors: const [Color(0xFFFFB74D), Color(0xFFEF6C00)],
              onTap: () => _help(context),
            ),
          ]),

          _sectionTitle('APP'),
          _group([
            _item(
              icon: Icons.settings_rounded,
              title: 'Settings',
              subtitle: 'App ki settings',
              colors: const [Color(0xFF78909C), Color(0xFF455A64)],
              onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
            ),
            _item(
              icon: Icons.info_outline_rounded,
              title: 'About App',
              subtitle: 'CropShield v1.0.0',
              colors: const [Color(0xFF78909C), Color(0xFF455A64)],
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'CropShield',
                applicationVersion: '1.0.0',
                children: const [
                  Text('Crop Disease Detection & Farmer Assistance'),
                ],
              ),
            ),
          ]),

          // ---------- Logout ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 110),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE53935).withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_radius),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFEF5350), Color(0xFFC62828)],
                    ),
                    border:
                    Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(_radius),
                    splashColor: Colors.white.withValues(alpha: 0.25),
                    onTap: () => _logout(context),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Colors.white, size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  Edit Profile sheet (simple dropdowns)
// =====================================================================
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  String? _city;
  String? _category;
  String _code = '+92';
  bool _saving = false;
  bool _isFarmer = true;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final user = auth.user;

    _name.text = user?.name ?? '';
    final c = (user?.city ?? '').trim();
    _city = c.isEmpty ? null : c;
    _isFarmer = (user?.role ?? 'farmer') != 'expert';

    // Phone ko code + number mein todo
    final full = (user?.phone ?? '').trim();
    var number = full.replaceFirst(RegExp(r'^0+'), '');
    for (final code in _codes) {
      if (full.startsWith(code)) {
        _code = code;
        number = full.substring(code.length);
        break;
      }
    }
    _phone.text = number;

    // Category Firestore se
    FirebaseFirestore.instance
        .collection('users')
        .doc(auth.uid)
        .get()
        .then((d) {
      if (!mounted) return;
      final cat = (d.data()?['category'] ?? '').toString().trim();
      if (cat.isNotEmpty) setState(() => _category = cat);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _validatePhone(String? v) {
    final n = (v ?? '')
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    if (n.isEmpty) return 'Phone number likhein';
    if (_code == '+92' && (n.length != 10 || !n.startsWith('3'))) {
      return 'Sahi number likhein (jaise 3001234567)';
    }
    if (n.length < 6) return 'Sahi number likhein';
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    setState(() => _saving = true);

    try {
      final digits = _phone.text
          .replaceAll(RegExp(r'\D'), '')
          .replaceFirst(RegExp(r'^0+'), '');

      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'city': _city,
        'phone': '$_code$digits',
      };
      if (_isFarmer) data['category'] = _category;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(auth.uid)
          .update(data);

      await auth.loadUser();
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save nahi hua: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  InputDecoration _dec(String hint, IconData icon) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF0F6B20)),
      filled: true,
      fillColor: Colors.white,
      border: b(const Color(0xFFD5E3D8)),
      enabledBorder: b(const Color(0xFFD5E3D8)),
      focusedBorder: b(const Color(0xFF0F6B20), 1.6),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 14),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF5B7A62),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Agar saved value list mein na ho to bhi dropdown crash na kare
    final cityItems = {..._cities, ?_city}.toList();
    final catItems = {..._categories, ?_category}.toList();

    return Padding(
      padding:
      EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material(
        color: const Color(0xFFF4F8F4),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B2B1F),
                  ),
                ),

                // Naam
                _label('Naam'),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Naam likhein'
                      : null,
                  decoration: _dec('Poora naam', Icons.person_rounded),
                ),

                // City dropdown
                _label('City'),
                DropdownButtonFormField<String>(
                  initialValue: _city,
                  isExpanded: true,
                  hint: const Text('City select karein'),
                  items: cityItems
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _city = v),
                  validator: (v) => v == null ? 'City select karein' : null,
                  decoration: _dec('', Icons.location_city),
                ),

                // Phone (+92)
                _label('Phone number'),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 100,
                      child: DropdownButtonFormField<String>(
                        initialValue: _code,
                        isExpanded: true,
                        items: _codes
                            .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _code = v ?? '+92'),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                            const BorderSide(color: Color(0xFFD5E3D8)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                            const BorderSide(color: Color(0xFFD5E3D8)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        validator: _validatePhone,
                        decoration: _dec('3001234567', Icons.phone_rounded)
                            .copyWith(counterText: ''),
                      ),
                    ),
                  ],
                ),

                // Category (sirf farmer)
                if (_isFarmer) ...[
                  _label('Category'),
                  DropdownButtonFormField<String>(
                    // Category Firestore se baad mein aati hai, is liye key
                    // lagayi taake naya initialValue nazar aaye
                    key: ValueKey(_category),
                    initialValue: _category,
                    isExpanded: true,
                    hint: const Text('Category select karein'),
                    items: catItems
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v),
                    decoration: _dec('', Icons.category_rounded),
                  ),
                ],

                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white),
                    )
                        : const Text(
                      'Save karein',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Header ke background mein: gol design aur hawa ki lakeeren
class _ProfileHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.10),
      size.height * 0.40,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    canvas.drawCircle(
      Offset(size.width * 0.02, size.height * 0.80),
      size.height * 0.32,
      Paint()..color = Colors.white.withValues(alpha: 0.05),
    );

    final wind = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      Path()
        ..moveTo(-20, size.height * 0.30)
        ..quadraticBezierTo(size.width * 0.35, size.height * 0.08,
            size.width * 0.75, size.height * 0.42)
        ..quadraticBezierTo(size.width * 0.9, size.height * 0.58,
            size.width + 20, size.height * 0.28),
      wind,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.1, size.height + 10)
        ..quadraticBezierTo(size.width * 0.5, size.height * 0.60,
            size.width * 0.88, size.height * 0.88)
        ..quadraticBezierTo(size.width * 0.96, size.height * 0.95,
            size.width + 10, size.height * 0.72),
      wind,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
/// Kisi bhi screen ke upar floating back button lagata hai
class _WithBackButton extends StatelessWidget {
  final Widget child;
  const _WithBackButton({required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 12,
          child: Material(
            color: const Color(0xFF0F6B20),
            elevation: 4,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
      ],
    );
  }
}