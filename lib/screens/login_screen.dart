import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'home_screen.dart'; // Import Home Screen

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _login() {
    if (_idCtrl.text.isEmpty || _passCtrl.text.isEmpty) return;

    // Use the AuthProvider to handle login state
    Provider.of<AuthProvider>(context, listen: false).login(
      _idCtrl.text.trim(),
      _passCtrl.text.trim(),
          (errorMsg) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.red,
        ));
      },
    );
    // Note: On success, AuthProvider updates 'isAuthenticated' to true.
    // main.dart listening to AuthProvider will automatically switch to HomeScreen.
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider for loading state
    final isLoading = Provider.of<AuthProvider>(context).isLoading;

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Instagram", style: TextStyle(fontSize: 40, fontFamily: 'cursive')),
            SizedBox(height: 40),
            TextField(controller: _idCtrl, decoration: InputDecoration(hintText: "Username or Email")),
            SizedBox(height: 12),
            TextField(controller: _passCtrl, obscureText: true, decoration: InputDecoration(hintText: "Password")),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: Text("Log in")),
            SizedBox(height: 20),
            TextButton(
              child: Text("Don't have an account? Sign up"),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen())),
            )
          ],
        ),
      ),
    );
  }
}