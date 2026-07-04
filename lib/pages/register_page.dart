import 'package:flutter/material.dart';

import '../api/auth_api.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();

  final usernameController = TextEditingController();

  final passwordController = TextEditingController();

  final konfirmasiController = TextEditingController();

  bool loading = false;

  bool showPassword = false;

  bool showKonfirmasi = false;

  @override
  void dispose() {

    namaController.dispose();

    usernameController.dispose();

    passwordController.dispose();

    konfirmasiController.dispose();

    super.dispose();

  }

  Future<void> register() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (passwordController.text !=
        konfirmasiController.text) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(
            "Konfirmasi password tidak sama.",
          ),

        ),

      );

      return;
    }

    setState(() {
      loading = true;
    });

    final result = await AuthApi.register(

      nama: namaController.text,

      username: usernameController.text,

      password: passwordController.text,

    );

    setState(() {
      loading = false;
    });

    if (result["success"] == true) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          backgroundColor: Colors.green,

          content: Text(
            result["message"],
          ),

        ),

      );

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) => const LoginPage(),

        ),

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

        title: const Text("Daftar Akun"),

      ),

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Card(

              elevation: 8,

              shape: RoundedRectangleBorder(

                borderRadius: BorderRadius.circular(20),

              ),

              child: Padding(

                padding: const EdgeInsets.all(24),

                child: Form(

                  key: _formKey,

                  child: Column(

                    mainAxisSize: MainAxisSize.min,

                    children: [

                      const Icon(

                        Icons.car_repair,

                        size: 70,

                        color: Colors.blue,

                      ),

                      const SizedBox(height: 15),

                      const Text(

                        "BengkelKu",

                        style: TextStyle(

                          fontSize: 28,

                          fontWeight: FontWeight.bold,

                        ),

                      ),

                      const SizedBox(height: 5),

                      const Text(

                        "Buat akun baru",

                        style: TextStyle(

                          color: Colors.grey,

                        ),

                      ),

                      const SizedBox(height: 30),

                      TextFormField(

                        controller: namaController,

                        decoration: const InputDecoration(

                          labelText: "Nama Lengkap",

                          prefixIcon: Icon(Icons.person),

                        ),

                        validator: (value) {

                          if (value == null ||
                              value.trim().isEmpty) {

                            return "Nama wajib diisi";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(height: 15),

                      TextFormField(

                        controller: usernameController,

                        decoration: const InputDecoration(

                          labelText: "Username",

                          prefixIcon: Icon(Icons.account_circle),

                        ),

                        validator: (value) {

                          if (value == null ||
                              value.trim().isEmpty) {

                            return "Username wajib diisi";

                          }

                          if (value.length < 4) {

                            return "Minimal 4 karakter";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(height: 15),

                      TextFormField(

                        controller: passwordController,

                        obscureText: !showPassword,

                        decoration: InputDecoration(

                          labelText: "Password",

                          prefixIcon: const Icon(Icons.lock),

                          suffixIcon: IconButton(

                            icon: Icon(

                              showPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,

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

                            return "Password wajib diisi";

                          }

                          if (value.length < 6) {

                            return "Minimal 6 karakter";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(height: 15),

                      TextFormField(

                        controller: konfirmasiController,

                        obscureText: !showKonfirmasi,

                        decoration: InputDecoration(

                          labelText: "Konfirmasi Password",

                          prefixIcon:
                              const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(

                            icon: Icon(

                              showKonfirmasi
                                  ? Icons.visibility
                                  : Icons.visibility_off,

                            ),

                            onPressed: () {

                              setState(() {

                                showKonfirmasi =
                                    !showKonfirmasi;

                              });

                            },

                          ),

                        ),

                        validator: (value) {

                          if (value == null ||
                              value.isEmpty) {

                            return "Konfirmasi password wajib diisi";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(height: 25),
                      SizedBox(

                        width: double.infinity,

                        height: 50,

                        child: ElevatedButton(

                          onPressed: loading
                              ? null
                              : register,

                          child: loading
                              ? const SizedBox(

                                  width: 24,

                                  height: 24,

                                  child:
                                      CircularProgressIndicator(

                                    strokeWidth: 3,

                                    color: Colors.white,

                                  ),

                                )
                              : const Text(

                                  "DAFTAR",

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
                            "Sudah punya akun?",
                          ),

                          TextButton(

                            onPressed: () {

                              Navigator.pushReplacement(

                                context,

                                MaterialPageRoute(

                                  builder: (_) =>
                                      const LoginPage(),

                                ),

                              );

                            },

                            child: const Text(
                              "Masuk",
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