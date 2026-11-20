import 'package:crop_shield/core/widgets/user_avater.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../features/providers/auth_provider.dart';
import '../../features/providers/profile_provider.dart';

class ProfileAvatarPicker extends StatelessWidget {
  final double radius;
  const ProfileAvatarPicker({super.key, this.radius = 48});

  static const _greenLight = Color(0xFF3DBE54);
  static const _greenDark = Color(0xFF0F6B20);

  // ------------------------------------------------------------------
  //  Photo badalna (asli kaam)
  // ------------------------------------------------------------------
  Future<void> _pick(BuildContext context, ImageSource source) async {
    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final user = auth.user;
    if (user == null) return;

    try {
      final updated = await profile.changePhoto(user, source);

      if (updated != null) {
        auth.setUser(updated); // Home, Profile sab jagah foran update
        _snack(messenger, 'Profile photo save ho gayi', ok: true);
      } else if (profile.error != null) {
        _snack(messenger, profile.error!, ok: false);
      }
      // updated == null aur error nahi: user ne photo chunne se cancel kiya
    } catch (e) {
      _snack(messenger, 'Photo save nahi hui: $e', ok: false);
    }
  }

  void _snack(ScaffoldMessengerState m, String text, {required bool ok}) {
    m.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ok ? const Color(0xFF1B8A2E) : Colors.red.shade700,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: [
            Icon(ok ? Icons.check_circle : Icons.error_outline,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Bottom sheet
  // ------------------------------------------------------------------
  void _sheet(BuildContext context, String photoUrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Profile photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Photo chunein jo farmers aur experts ko nazar aayegi',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.black54),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  // Camera phone par, web par nahi
                  if (!kIsWeb) ...[
                    Expanded(
                      child: _option(
                        icon: Icons.camera_alt_rounded,
                        label: 'Camera',
                        onTap: () {
                          Navigator.pop(sheetCtx);
                          _pick(context, ImageSource.camera);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: _option(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        _pick(context, ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
              if (photoUrl.isNotEmpty) ...[
                const SizedBox(height: 12),
                _viewTile(onTap: () {
                  Navigator.pop(sheetCtx);
                  _viewPhoto(context, photoUrl);
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _option({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFFF1FAF2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        splashColor: _greenLight.withValues(alpha: 0.2),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _greenLight.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_greenLight, _greenDark],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _greenDark.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: Color(0xFF14532D),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _viewTile({required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black12),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.zoom_in_rounded, color: _greenDark, size: 22),
              SizedBox(width: 8),
              Text('Photo dekhein',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: _greenDark)),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Poori screen par photo (zoom ke saath)
  // ------------------------------------------------------------------
  void _viewPhoto(BuildContext context, String url) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dCtx) => GestureDetector(
        onTap: () => Navigator.pop(dCtx),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 64,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(dCtx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Build
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final saving = context.watch<ProfileProvider>().isSaving;
    final photoUrl = user?.photoUrl ?? '';

    final badge = (radius * 0.42).clamp(24.0, 36.0);

    return GestureDetector(
      onTap: saving ? null : () => _sheet(context, photoUrl),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Gradient ring + safed gap + avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFB9F6C3), _greenLight, _greenDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: _greenDark.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: UserAvatar(
                photoUrl: photoUrl,
                name: user?.name ?? 'Farmer',
                radius: radius,
              ),
            ),
          ),

          // Save hote waqt loading
          if (saving)
            Container(
              height: radius * 2 + 12,
              width: radius * 2 + 12,
              decoration: const BoxDecoration(
                color: Colors.black45,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          // Camera badge
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              height: badge,
              width: badge,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_greenLight, _greenDark],
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.camera_alt_rounded,
                  size: badge * 0.52, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}