import 'package:flutter/material.dart';
import '../services/password_service.dart';

class ChangePasswordPage extends StatefulWidget {

  final String token;

  const ChangePasswordPage({super.key, required this.token});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {

  final oldController = TextEditingController();
  final newController = TextEditingController();

  bool loading = false;

  Future changePassword() async {

    setState(() {
      loading = true;
    });

    try {

      await PasswordService.changePassword(
        widget.token,
        oldController.text,
        newController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password updated successfully")),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update password")),
      );

    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            TextField(
              controller: oldController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Old Password",
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "New Password",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(

              onPressed: loading ? null : changePassword,

              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Update Password"),

            )

          ],
        ),
      ),
    );
  }
}