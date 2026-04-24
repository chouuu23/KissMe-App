import 'package:flutter/material.dart';
import '../services/privacy_service.dart';
import '../services/password_service.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class AppColors {
  static const background   = Color(0xFFFDF5F5);
  static const surface      = Color(0xFFFFFFFF);
  static const cardSurface  = Color(0xFFFFF0F0);
  static const primary      = Color(0xFFE8637A);
  static const primaryLight = Color(0xFFF5A3B0);
  static const primaryPale  = Color(0xFFFCE8EC);
  static const accent       = Color(0xFFFF8FA3);
  static const textDark     = Color(0xFF2D1B1E);
  static const textMid      = Color(0xFF7A5560);
  static const textLight    = Color(0xFFB89AA0);
  static const destructive  = Color(0xFFE05C5C);
  static const destructivePale = Color(0xFFFDECEC);
}

// ─── PrivacySettingsPage ──────────────────────────────────────────────────────
class PrivacySettingsPage extends StatefulWidget {
  final String token;
  const PrivacySettingsPage({super.key, required this.token});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  bool receiveNotifications = true;
  bool profileVisibility    = true;
  bool showEmail            = false;
  bool allowMessaging       = true;
  bool loading              = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ── Load ───────────────────────────────────────────────────────────────────
  Future _loadSettings() async {
    try {
      final data = await PrivacyService.getSettings(widget.token);
      setState(() {
        profileVisibility    = data["profile_visibility"];
        showEmail            = data["show_email"];
        allowMessaging       = data["allow_messaging"];
        receiveNotifications = data["receive_notifications"];
        loading              = false;
      });
    } catch (e) {
      setState(() => loading = false);
      _showSnack("Error loading settings", isError: true);
    }
  }

  // ── Update ─────────────────────────────────────────────────────────────────
  Future _updateSetting(String key, bool value) async {
    try {
      await PrivacyService.updateSettings(widget.token, {key: value});
    } catch (_) {
      _showSnack("Failed to update setting", isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.primary : const Color(0xFF5DB996),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  // ── Change password dialog ─────────────────────────────────────────────────
  void _showChangePasswordDialog() {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    bool oldObscure = true;
    bool newObscure = true;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Change Password",
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (context, animation, _, __) {
        return StatefulBuilder(builder: (context, setDState) {
          return Center(
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: CurvedAnimation(
                    parent: animation, curve: Curves.easeOutBack),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 340,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x20000000),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        // Icon
                        Container(
                          width: 52, height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.lock_reset_rounded,
                              color: AppColors.primary, size: 26),
                        ),

                        const SizedBox(height: 14),

                        const Text(
                          "Change Password",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          "Enter your old and new password",
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textLight),
                        ),

                        const SizedBox(height: 22),

                        // Old password
                        _passwordField(
                          controller: oldCtrl,
                          label: "Old Password",
                          obscure: oldObscure,
                          onToggle: () =>
                              setDState(() => oldObscure = !oldObscure),
                        ),

                        const SizedBox(height: 12),

                        // New password
                        _passwordField(
                          controller: newCtrl,
                          label: "New Password",
                          obscure: newObscure,
                          onToggle: () =>
                              setDState(() => newObscure = !newObscure),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          children: [

                            // Cancel
                            Expanded(
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryPale,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "Cancel",
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Update
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  try {
                                    await PasswordService.changePassword(
                                      widget.token,
                                      oldCtrl.text,
                                      newCtrl.text,
                                    );
                                    Navigator.pop(context);
                                    _showSnack("Password updated successfully ✓");
                                  } catch (_) {
                                    _showSnack("Failed to update password",
                                        isError: true);
                                  }
                                },
                                child: Container(
                                  height: 46,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.accent
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x30E8637A),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "Update",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 14, color: AppColors.textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
        filled: true,
        fillColor: AppColors.background,
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: AppColors.primaryLight,
            size: 20,
          ),
          onPressed: onToggle,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
              color: AppColors.primary, strokeWidth: 2),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Privacy & Settings",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Manage your account preferences",
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ──────────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                children: [

                  // ── Privacy section ──────────────────────────────────
                  _sectionLabel("Privacy", Icons.shield_rounded),
                  const SizedBox(height: 12),

                  _switchItem(
                    icon: Icons.person_rounded,
                    title: "Profile Visibility",
                    subtitle: "Make your profile visible to others",
                    value: profileVisibility,
                    onChanged: (v) {
                      setState(() => profileVisibility = v);
                      _updateSetting("profile_visibility", v);
                    },
                  ),

                  _switchItem(
                    icon: Icons.email_rounded,
                    title: "Show Email",
                    subtitle: "Display your email on your profile",
                    value: showEmail,
                    onChanged: (v) {
                      setState(() => showEmail = v);
                      _updateSetting("show_email", v);
                    },
                  ),

                  _switchItem(
                    icon: Icons.chat_bubble_rounded,
                    title: "Allow Messaging",
                    subtitle: "Allow others to send you messages",
                    value: allowMessaging,
                    onChanged: (v) {
                      setState(() => allowMessaging = v);
                      _updateSetting("allow_messaging", v);
                    },
                  ),

                  const SizedBox(height: 24),

                  // ── Notifications section ────────────────────────────
                  _sectionLabel("Notifications", Icons.notifications_rounded),
                  const SizedBox(height: 12),

                  _switchItem(
                    icon: Icons.campaign_rounded,
                    title: "Receive Notifications",
                    subtitle: "Get updates about orders and promotions",
                    value: receiveNotifications,
                    onChanged: (v) {
                      setState(() => receiveNotifications = v);
                      _updateSetting("receive_notifications", v);
                    },
                  ),

                  const SizedBox(height: 24),

                  // ── Account section ──────────────────────────────────
                  _sectionLabel("Account", Icons.manage_accounts_rounded),
                  const SizedBox(height: 12),

                  _actionItem(
                    icon: Icons.lock_reset_rounded,
                    title: "Change Password",
                    subtitle: "Update your account password",
                    onTap: _showChangePasswordDialog,
                  ),

                  const SizedBox(height: 12),

                  _actionItem(
                    icon: Icons.delete_forever_rounded,
                    title: "Delete Account",
                    subtitle: "Permanently remove your account",
                    isDestructive: true,
                    onTap: () => _showSnack("Delete Account clicked"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section label ─────────────────────────────────────────────────────────
  Widget _sectionLabel(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4, height: 16,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  // ── Toggle switch item ────────────────────────────────────────────────────
  Widget _switchItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon bubble
          Container(
            width: 38, height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textLight),
                ),
              ],
            ),
          ),
          // Custom switch
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.white,
              activeTrackColor: AppColors.primary,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE8D8DC),
              trackOutlineColor:
                  MaterialStateProperty.all(Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action item ───────────────────────────────────────────────────────────
  Widget _actionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.destructive : AppColors.primary;
    final paleBg = isDestructive
        ? AppColors.destructivePale
        : AppColors.primaryPale;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: isDestructive ? AppColors.destructivePale : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: isDestructive
              ? Border.all(color: AppColors.destructive.withOpacity(0.25), width: 1.2)
              : null,
          boxShadow: isDestructive
              ? []
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Icon bubble
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: paleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDestructive
                          ? AppColors.destructive
                          : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textLight),
                  ),
                ],
              ),
            ),
            // Arrow
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: paleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }
}