import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool loading = false;

  Future<void> registerUser() async {

    if(passwordController.text != confirmPasswordController.text){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match"))
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final response = await http.post(
        Uri.parse("http://127.0.0.1:8000/api/register/"),
        headers: {
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "email": emailController.text,
          "name": nameController.text,
          "phone_number": phoneController.text,
          "address": addressController.text,
          "city": cityController.text,
          "country": countryController.text,
          "password": passwordController.text
        }),
      );

      if(response.statusCode == 201){

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Register successful"))
        );

        Navigator.pop(context);

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Register failed: ${response.body}"))
        );

      }

    } catch(e){

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"))
      );

    }

    setState(() {
      loading = false;
    });

  }

  Widget buildInput(String label, TextEditingController controller,
      {bool isPassword = false}) {

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12)
          ),
          filled: true,
          fillColor: Colors.white70
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFD8C3C3),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  "Sign up",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),

              const SizedBox(height: 6),

              const Center(
                child: Text(
                  "create an account it's free",
                  style: TextStyle(color: Colors.black54),
                ),
              ),

              const SizedBox(height: 30),

              buildInput("Email", emailController),

              buildInput("Name", nameController),

              buildInput("Phone Number", phoneController),

              buildInput("Address", addressController),

              buildInput("City", cityController),

              buildInput("Country", countryController),

              buildInput("Password", passwordController, isPassword: true),

              buildInput("Confirm Password", confirmPasswordController, isPassword: true),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    )
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Register",
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),

              const SizedBox(height: 20),

            ],
          ),
        ),
      ),
    );
  }
}