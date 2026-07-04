import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/auth_api.dart';
import 'main_navigation.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final _formKey = GlobalKey<FormState>();

  final usernameController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool loading = false;

  bool showPassword = false;

  @override
  void dispose() {

    usernameController.dispose();

    passwordController.dispose();

    super.dispose();

  }

  Future<void> login() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {

      loading = true;

    });

    final result = await AuthApi.login(

      username: usernameController.text,

      password: passwordController.text,

    );

    setState(() {

      loading = false;

    });

    if (result["success"] == true) {

      final prefs =
          await SharedPreferences.getInstance();

      await prefs.setBool(
        "isLogin",
        true,
      );

      await prefs.setInt(
        "id",
        result["data"]["id"],
      );

      await prefs.setString(
        "nama",
        result["data"]["nama"],
      );

      await prefs.setString(
        "username",
        result["data"]["username"],
      );

      await prefs.setString(
        "role",
        result["data"]["role"],
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(

          builder: (_) =>
              const MainNavigation(),

        ),

        (route) => false,

      );

    } else {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          backgroundColor: Colors.red,

          content: Text(

            result["message"],

          ),

        ),

      );

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Login"),

      ),

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Card(

              elevation: 8,

              shape: RoundedRectangleBorder(

                borderRadius:
                    BorderRadius.circular(20),

              ),

              child: Padding(

                padding:
                    const EdgeInsets.all(24),

                child: Form(

                  key: _formKey,

                  child: Column(

                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      const Icon(

                        Icons.car_repair,

                        size: 70,

                        color: Colors.blue,

                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      const Text(

                        "BengkelKu",

                        style: TextStyle(

                          fontSize: 28,

                          fontWeight:
                              FontWeight.bold,

                        ),

                      ),

                      const SizedBox(
                        height: 5,
                      ),

                      const Text(

                        "Silakan login",

                        style: TextStyle(

                          color: Colors.grey,

                        ),

                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      TextFormField(

                        controller:
                            usernameController,

                        decoration:
                            const InputDecoration(

                          labelText:
                              "Username",

                          prefixIcon:

                              Icon(Icons.person),

                        ),

                        validator: (value) {

                          if (value == null ||
                              value
                                  .trim()
                                  .isEmpty) {

                            return
                                "Username wajib diisi";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      TextFormField(

                        controller:
                            passwordController,

                        obscureText:
                            !showPassword,

                        decoration:
                            InputDecoration(

                          labelText:
                              "Password",

                          prefixIcon:
                              const Icon(
                                  Icons.lock),

                          suffixIcon:
                              IconButton(

                            icon: Icon(

                              showPassword

                                  ? Icons
                                      .visibility

                                  : Icons
                                      .visibility_off,

                            ),

                            onPressed: () {

                              setState(() {

                                showPassword =
                                    !showPassword;

                              });

                            },

                          ),

                        ),

                        validator: (value) {

                          if (value == null ||
                              value.isEmpty) {

                            return
                                "Password wajib diisi";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(
                        height: 25,
                      ),

                      SizedBox(

                        width: double.infinity,

                        height: 50,

                        child: ElevatedButton(

                          onPressed: loading
                              ? null
                              : login,

                          child: loading

                              ? const SizedBox(

                                  width: 24,

                                  height: 24,

                                  child:
                                      CircularProgressIndicator(

                                    color: Colors.white,

                                    strokeWidth: 3,

                                  ),

                                )

                              : const Text(

                                  "MASUK",

                                  style: TextStyle(

                                    fontSize: 16,

                                    fontWeight:
                                        FontWeight.bold,

                                  ),

                                ),

                        ),

                      ),

                      const SizedBox(height: 20),

                      Row(

                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [

                          const Text(

                            "Belum punya akun?",

                          ),

                          TextButton(

                            onPressed: () {

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const RegisterPage(),

                                ),

                              );

                            },

                            child: const Text(

                              "Daftar",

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

        ),

      ),

    );

  }

}