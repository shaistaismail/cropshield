import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant/app_color.dart';
import '../../core/utils/validater.dart';
import '../../data/models/form_model.dart';
import '../providers/auth_provider.dart';
import '../providers/form_provider.dart';

class AddFarmScreen extends StatefulWidget {
  const AddFarmScreen({super.key});

  @override
  State<AddFarmScreen> createState() => _AddFarmScreenState();
}

class _AddFarmScreenState extends State<AddFarmScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _acres = TextEditingController();
  late final TextEditingController _city;
  String _crop = 'Wheat';

  late final AnimationController _leavesController;

  static const _crops = [
    ('Wheat', '🌾'),
    ('Rice', '🍚'),
    ('Cotton', '☁️'),
    ('Sugarcane', '🎋'),
    ('Maize', '🌽'),
    ('Tomato', '🍅'),
    ('Potato', '🥔'),
  ];

  String get _emoji => _crops.firstWhere((c) => c.$1 == _crop).$2;

  @override
  void initState() {
    super.initState();

    // Floating leaves upward animation controller
    _leavesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _city = TextEditingController(
        text: context.read<AuthProvider>().user?.city ?? '');
    // Preview live update ke liye
    _name.addListener(() => setState(() {}));
    _acres.addListener(() => setState(() {}));
    _city.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _leavesController.dispose();
    _name.dispose();
    _acres.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().uid;
    final p = context.read<FarmProvider>();

    final ok = await p.addFarm(FarmModel(
      ownerId: uid,
      name: _name.text.trim(),
      crop: _crop,
      acres: double.parse(_acres.text.trim()),
      city: _city.text.trim(),
    ));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(p.error ?? 'Error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<FarmProvider>().isSaving;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B4D3E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Farm',
          style: TextStyle(
            color: Color(0xFF1B4D3E),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        children: [
          // 1. Ultra Light Soft Fresh Mint & Pastel Green Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8F5E9), // Light Mint Green
                  Color(0xFFF1F8E9), // Very Soft Pale Green
                  Color(0xFFF9FBF9), // Almost White Pastel
                ],
              ),
            ),
          ),

          // 2. Animated Floating Leaves / Nature Elements (Halke rang ke sath)
          AnimatedBuilder(
            animation: _leavesController,
            builder: (context, child) {
              final value = _leavesController.value;
              final screenHeight = MediaQuery.of(context).size.height;
              final screenWidth = MediaQuery.of(context).size.width;

              return Stack(
                children: [
                  Positioned(
                    bottom: screenHeight * value,
                    left: screenWidth * 0.12,
                    child: Opacity(
                      opacity: (1 - value).clamp(0.05, 0.25),
                      child: const Icon(Icons.eco, color: Color(0xFF2E7D32), size: 28),
                    ),
                  ),
                  Positioned(
                    bottom: screenHeight * ((value + 0.25) % 1.0),
                    right: screenWidth * 0.18,
                    child: Opacity(
                      opacity: (1 - ((value + 0.25) % 1.0)).clamp(0.05, 0.25),
                      child: const Icon(Icons.spa, color: Color(0xFF388E3C), size: 24),
                    ),
                  ),
                  Positioned(
                    bottom: screenHeight * ((value + 0.5) % 1.0),
                    left: screenWidth * 0.7,
                    child: Opacity(
                      opacity: (1 - ((value + 0.5) % 1.0)).clamp(0.05, 0.25),
                      child: const Icon(Icons.grass, color: Color(0xFF43A047), size: 30),
                    ),
                  ),
                  Positioned(
                    bottom: screenHeight * ((value + 0.75) % 1.0),
                    right: screenWidth * 0.75,
                    child: Opacity(
                      opacity: (1 - ((value + 0.75) % 1.0)).clamp(0.05, 0.25),
                      child: const Icon(Icons.eco, color: Color(0xFF2E7D32), size: 26),
                    ),
                  ),
                ],
              );
            },
          ),

          // 3. Main Body Content
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _preview(),
                          const SizedBox(height: 22),

                          _label('Farm Name'),
                          _field(
                            controller: _name,
                            hint: 'jaise Tomato Farm',
                            icon: Icons.agriculture,
                            validator: (v) => Validators.required(v, 'Farm name'),
                          ),

                          const SizedBox(height: 18),
                          _label('Crop'),
                          _cropChips(),

                          const SizedBox(height: 18),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _label('Acres'),
                                    _field(
                                      controller: _acres,
                                      hint: 'jaise 2.5',
                                      icon: Icons.square_foot,
                                      type: const TextInputType.numberWithOptions(
                                          decimal: true),
                                      validator: (v) {
                                        final n = double.tryParse(v ?? '');
                                        return (n == null || n <= 0)
                                            ? 'Sahi acres likhein'
                                            : null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _label('City'),
                                    _field(
                                      controller: _city,
                                      hint: 'jaise Lahore',
                                      icon: Icons.location_on,
                                      validator: (v) =>
                                          Validators.required(v, 'City'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Neeche fixed clean card with soft shadow
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    border: Border(
                      top: BorderSide(color: Colors.green.withValues(alpha: 0.15)),
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4))
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: saving ? null : _save,
                      icon: saving
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                          : const Icon(Icons.check_circle_outline, size: 22),
                      label: Text(
                        saving ? 'Saving...' : 'Save Farm',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.7),
                        disabledForegroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: AppColors.primary.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Live preview card (Light glassmorphism style) ----------
  Widget _preview() {
    final name = _name.text.trim().isEmpty ? 'Farm Name' : _name.text.trim();
    final acresNum = double.tryParse(_acres.text.trim());
    final acres = acresNum == null
        ? '0'
        : acresNum.toStringAsFixed(acresNum % 1 == 0 ? 0 : 1);
    final city = _city.text.trim().isEmpty ? 'City' : _city.text.trim();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.green.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 64,
            width: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
            ),
            child: Text(_emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B4D3E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$acres Acres • $city',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF557A6B)),
                ),
                const SizedBox(height: 2),
                Text(
                  _crop,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF7A9A8B), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Label ----------
  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF2C5E4B),
      ),
    ),
  );

  // ---------- Text field (Clean light styling) ----------
  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? type,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      validator: validator,
      style: const TextStyle(color: Color(0xFF1B4D3E), fontWeight: FontWeight.w500),
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9EABA4), fontSize: 14),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.green.withValues(alpha: 0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.green.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.6),
        ),
      ),
    );
  }

  // ---------- Crop chips ----------
  Widget _cropChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _crops.map((c) {
        final selected = _crop == c.$1;
        return GestureDetector(
          onTap: () => setState(() => _crop = c.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : Colors.green.withValues(alpha: 0.2),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ]
                  : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(c.$2, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  c.$1,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF2C5E4B),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}