import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileData {
  final String name;
  final String dob;
  final String mobile;
  final String email;
  final String? photoPath;

  const UserProfileData({
    required this.name,
    this.dob = '',
    this.mobile = '',
    this.email = '',
    this.photoPath,
  });

  static const _kName = 'focus_profile_name_v1';
  static const _kDob = 'focus_profile_dob_v1';
  static const _kMobile = 'focus_profile_mobile_v1';
  static const _kEmail = 'focus_profile_email_v1';
  static const _kPhoto = 'focus_profile_photo_v1';

  static Future<UserProfileData> load() async {
    final prefs = await SharedPreferences.getInstance();
    return UserProfileData(
      name: prefs.getString(_kName) ?? 'Ankit Maurya',
      dob: prefs.getString(_kDob) ?? '',
      mobile: prefs.getString(_kMobile) ?? '',
      email: prefs.getString(_kEmail) ?? '',
      photoPath: prefs.getString(_kPhoto),
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
    await prefs.setString(_kDob, dob);
    await prefs.setString(_kMobile, mobile);
    await prefs.setString(_kEmail, email);
    if (photoPath != null && photoPath!.isNotEmpty) {
      await prefs.setString(_kPhoto, photoPath!);
    } else {
      await prefs.remove(_kPhoto);
    }
  }
}

/// Near-top sheet opened via PageRouteBuilder so Hero avatar transition
/// runs smoothly from Settings header into Manage Profile.
Future<UserProfileData?> showManageProfileSheet(
  BuildContext context, {
  required UserProfileData initialProfile,
}) {
  return Navigator.of(context).push<UserProfileData>(
    PageRouteBuilder<UserProfileData>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ManageProfileSheet(initialProfile: initialProfile);
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    ),
  );
}

class ManageProfileSheet extends StatefulWidget {
  final UserProfileData initialProfile;

  const ManageProfileSheet({super.key, required this.initialProfile});

  @override
  State<ManageProfileSheet> createState() => _ManageProfileSheetState();
}

class _ManageProfileSheetState extends State<ManageProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _emailCtrl;
  String? _photoPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialProfile.name);
    _dobCtrl = TextEditingController(text: widget.initialProfile.dob);
    _mobileCtrl = TextEditingController(text: widget.initialProfile.mobile);
    _emailCtrl = TextEditingController(text: widget.initialProfile.email);
    _photoPath = widget.initialProfile.photoPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open gallery. Check image_picker setup.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2002, 1, 1),
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _dobCtrl.text = DateFormat('dd MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final updated = UserProfileData(
      name: name,
      dob: _dobCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      photoPath: _photoPath,
    );
    await updated.save();
    if (mounted) Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;
    final sheetBg = isDark ? const Color(0xFF171421) : const Color(0xFFFBF9FD);
    final cardBg = isDark ? const Color(0xFF221E30) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);
    final borderColor =
        isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06);

    final hasPhoto = _photoPath != null &&
        _photoPath!.isNotEmpty &&
        File(_photoPath!).existsSync();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.91,
            width: double.infinity,
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.45 : 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: textMuted.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    children: [
                      Material(
                        color: cardBg,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).pop(),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: textPrimary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Manage Profile',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Hero Avatar
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Hero(
                              tag: 'profile-avatar',
                              child: Container(
                                width: 112,
                                height: 112,
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      accent,
                                      const Color(0xFFB4A9FF),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: cardBg,
                                  ),
                                  child: ClipOval(
                                    child: hasPhoto
                                        ? Image.file(
                                            File(_photoPath!),
                                            fit: BoxFit.cover,
                                          )
                                        : Icon(
                                            Icons.person_rounded,
                                            size: 54,
                                            color: accent,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 2,
                              child: GestureDetector(
                                onTap: _pickPhoto,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: sheetBg,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (hasPhoto) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _photoPath = null),
                            child: Text(
                              'Remove photo',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ),
                      ] else
                        const SizedBox(height: 22),

                      // Fields
                      _buildField(
                        label: 'Full Name',
                        controller: _nameCtrl,
                        icon: Icons.person_outline_rounded,
                        hint: 'Enter your name',
                        cardBg: cardBg,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        borderColor: borderColor,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Date of Birth',
                        controller: _dobCtrl,
                        icon: Icons.cake_outlined,
                        hint: 'Select date of birth',
                        readOnly: true,
                        onTap: _pickDob,
                        cardBg: cardBg,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        borderColor: borderColor,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Mobile Number',
                        controller: _mobileCtrl,
                        icon: Icons.phone_outlined,
                        hint: '+91 98765 43210',
                        keyboardType: TextInputType.phone,
                        cardBg: cardBg,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        borderColor: borderColor,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Email',
                        controller: _emailCtrl,
                        icon: Icons.mail_outline_rounded,
                        hint: 'you@example.com',
                        keyboardType: TextInputType.emailAddress,
                        cardBg: cardBg,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        borderColor: borderColor,
                      ),
                      const SizedBox(height: 26),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Save Changes',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Color cardBg,
    required Color textPrimary,
    required Color textMuted,
    required Color borderColor,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: textMuted,
            ),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: textMuted.withOpacity(0.7),
            ),
            prefixIcon: Icon(icon, size: 20, color: textMuted),
            filled: true,
            fillColor: cardBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
