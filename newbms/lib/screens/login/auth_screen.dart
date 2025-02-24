import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:newbms/screens/Admin/home_admin_screen.dart';
import 'package:newbms/screens/Owner/home_owner_screen.dart';
import 'package:newbms/screens/Super_Admin/home_super_admin_screen.dart';
import 'package:newbms/screens/Tenant/home_tenant_screen.dart';
import 'package:newbms/screens/employe_screen/home_employee_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  final String apiUrl = "http://localhost:8000/api/auth/login";

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _emailController.text = prefs.getString("saved_email") ?? "";
      _passwordController.text = prefs.getString("saved_password") ?? "";
      _rememberMe = prefs.getBool("remember_me") ?? false;
    });
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"email": email, "password": password}),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 200) {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString("accessToken", data['accessToken']);
            await prefs.setString("email", data['email']);
            await prefs.setString("user_name", data['user_name']);
            await prefs.setString("user_id", data['user_id'].toString());
            await prefs.setString("user_type", data['user_type']);
            await prefs.setString(
                "building_id", data['building_id'].toString());
            await prefs.setString("user_image", data['user_image']);

            if (_rememberMe) {
              await prefs.setString("saved_email", email);
              await prefs.setString("saved_password", password);
              await prefs.setBool("remember_me", true);
            } else {
              await prefs.remove("saved_email");
              await prefs.remove("saved_password");
              await prefs.setBool("remember_me", false);
            }

            _redirectUser(data['user_type'], data['user_name']);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Incorrect email or password")),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Login failed, please try again later.")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  void _redirectUser(String userType, String userName) {
    Widget screen;
    switch (userType) {
      case "S":
        screen = HomeSuperAdminScreen();
        break;
      case "A":
        screen = HomeAdminScreen();
        break;
      case "E":
        screen = HomeEmployeeScreen();
        break;
      case "O":
        screen = HomeOwnerScreen();
        break;
      case "T":
        screen = HomeTenantScreen();
        break;
      default:
        screen = HomeEmployeeScreen(); // Valeur par défaut
        break;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Welcome $userName!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Image de fond
          Image.asset(
            "assets/images/back2.jpg", // Assure-toi d'ajouter cette image dans assets/images/
            fit: BoxFit.cover,
          ),

          // Overlay avec une teinte sombre pour améliorer la lisibilité
          Container(
            color: Colors.black.withOpacity(0.3),
          ),

          // Formulaire de connexion
          Center(
            child: Card(
              color: Colors.white.withOpacity(0.9), // Semi-transparent
              elevation: 5,
              margin: const EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Welcome to Start-Now BMS",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          prefixIcon:
                              const Icon(Icons.email, color: Colors.teal),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            value!.isEmpty ? "Enter your email" : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon:
                              const Icon(Icons.lock, color: Colors.teal),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.teal,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? "Enter your password" : null,
                      ),
                      const SizedBox(height: 10),

                      // Remember Me + Forgot Password
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: _rememberMe,
                                onChanged: (value) {
                                  setState(() {
                                    _rememberMe = value!;
                                  });
                                },
                              ),
                              const Text("Remember Me"),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              // Naviguer vers la page "Forgot Password"
                            },
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _login,
                        child: const Text("Login"),
                      ),
                    ],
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
