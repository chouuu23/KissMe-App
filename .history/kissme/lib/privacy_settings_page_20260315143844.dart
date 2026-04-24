import 'package:flutter/material.dart';
import '../services/privacy_service.dart';
import '../services/password_service.dart';

class PrivacySettingsPage extends StatefulWidget {
  final String token;

  const PrivacySettingsPage({
    super.key,
    required this.token,
  });

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {

  bool receiveNotifications = true;
  bool profileVisibility = true;
  bool showEmail = false;
  bool allowMessaging = true;

  bool loading = true;

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  /// LOAD SETTINGS
  Future loadSettings() async {
    try {
      final data = await PrivacyService.getSettings(widget.token);

      setState(() {
        profileVisibility = data["profile_visibility"];
        showEmail = data["show_email"];
        allowMessaging = data["allow_messaging"];
        receiveNotifications = data["receive_notifications"];
        loading = false;
      });

    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error loading settings")),
      );
    }
  }

  /// UPDATE SETTING
  Future updateSetting(String key, bool value) async {
    try {
      await PrivacyService.updateSettings(widget.token, {key: value});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update setting")),
      );
    }
  }

  /// CHANGE PASSWORD POPUP
  void showChangePasswordDialog() {
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  bool oldObscure = true;
  bool newObscure = true;

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Change Password",
    barrierColor: Colors.black.withOpacity(0.35),
    transitionDuration: const Duration(milliseconds: 300),

    pageBuilder: (context, animation, secondaryAnimation) {
      return const SizedBox(); // content is built in transitionBuilder
    },

    transitionBuilder: (context, animation, secondaryAnimation, child) {

      return StatefulBuilder(
        builder: (context, setState) {

          return Center(
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),

                child: Material(
                  color: Colors.transparent,

                  child: Container(
                    width: 340,
                    padding: const EdgeInsets.all(24),

                    decoration: BoxDecoration(
                      color: const Color(0xfff3e5e5),
                      borderRadius: BorderRadius.circular(26),
                    ),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        const Text(
                          "Change Password",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 25),

                        /// OLD PASSWORD
                        TextField(
                          controller: oldPasswordController,
                          obscureText: oldObscure,

                          decoration: InputDecoration(
                            labelText: "Old Password",
                            filled: true,
                            fillColor: Colors.white,

                            suffixIcon: IconButton(
                              icon: Icon(
                                oldObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  oldObscure = !oldObscure;
                                });
                              },
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        /// NEW PASSWORD
                        TextField(
                          controller: newPasswordController,
                          obscureText: newObscure,

                          decoration: InputDecoration(
                            labelText: "New Password",
                            filled: true,
                            fillColor: Colors.white,

                            suffixIcon: IconButton(
                              icon: Icon(
                                newObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  newObscure = !newObscure;
                                });
                              },
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [

                            /// CANCEL
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text(
                                "Cancel",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 16,
                                ),
                              ),
                            ),

                            /// UPDATE
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),

                              onPressed: () async {

                                try {

                                  await PasswordService.changePassword(
                                    widget.token,
                                    oldPasswordController.text,
                                    newPasswordController.text,
                                  );

                                  Navigator.pop(context);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Password updated successfully"),
                                    ),
                                  );

                                } catch (e) {

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Failed to update password"),
                                    ),
                                  );

                                }

                              },

                              child: const Text(
                                "Update",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),

                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFD8C3C3),

      appBar: AppBar(
        backgroundColor: const Color(0xFFD8C3C3),
        elevation: 0,
        title: const Text(
          "Privacy & Settings",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),

      body: ListView(
  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),

  children: [

    const Text(
      "Privacy",
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),

    const SizedBox(height: 16),

    settingItem(
      title: "Profile Visibility",
      subtitle: "Make your profile visible to others",
      value: profileVisibility,
      onChanged: (value) {
        setState(() => profileVisibility = value);
        updateSetting("profile_visibility", value);
      },
    ),

    settingItem(
      title: "Show Email",
      subtitle: "Display your email on your profile",
      value: showEmail,
      onChanged: (value) {
        setState(() => showEmail = value);
        updateSetting("show_email", value);
      },
    ),

    settingItem(
      title: "Allow Messaging",
      subtitle: "Allow others to send you messages",
      value: allowMessaging,
      onChanged: (value) {
        setState(() => allowMessaging = value);
        updateSetting("allow_messaging", value);
      },
    ),

    const SizedBox(height: 30),

    const Text(
      "Notifications",
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),

    const SizedBox(height: 16),

    settingItem(
      title: "Receive Notifications",
      subtitle: "Get updates about orders and promotions",
      value: receiveNotifications,
      onChanged: (value) {
        setState(() => receiveNotifications = value);
        updateSetting("receive_notifications", value);
      },
    ),

    const SizedBox(height: 30),

    const Text(
      "Account",
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),

    const SizedBox(height: 16),

    GestureDetector(
      onTap: showChangePasswordDialog,
      child: accountOptionItem(
        icon: Icons.lock_outline,
        title: "Change Password",
        subtitle: "Update your account password",
      ),
    ),

    const SizedBox(height: 12),

    GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Delete Account clicked")),
        );
      },
      child: accountOptionItem(
        icon: Icons.delete_outline,
        title: "Delete Account",
        subtitle: "Permanently delete your account",
        isDestructive: true,
      ),
    ),

    const SizedBox(height: 30),
  ],
),
    );
  }

  Widget settingItem({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),

                const SizedBox(height: 4),

                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),

              ],
            ),
          ),

          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget accountOptionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isDestructive = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      decoration: BoxDecoration(
        color: isDestructive ? Colors.red.shade100 : Colors.white70,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [

          Icon(icon,
              color: isDestructive ? Colors.red : Colors.redAccent),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(title,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDestructive
                            ? Colors.red
                            : Colors.black87)),

                const SizedBox(height: 4),

                Text(subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),

              ],
            ),
          ),

          const Icon(Icons.chevron_right, color: Colors.redAccent),
        ],
      ),
    );
  }
}