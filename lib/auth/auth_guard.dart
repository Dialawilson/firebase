import 'package:flutter/material.dart';
import 'package:local_notification/screen/login_screen.dart';
import 'package:provider/provider.dart';
import 'auth_serivice.dart';

class AuthGuard extends StatelessWidget {
  final Widget child;
  final String? routeName;

  const AuthGuard({
    Key? key,
    required this.child,
    this.routeName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: context.read<AuthService>().authStateChanges,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is logged in
        if (snapshot.hasData && snapshot.data != null) {
          return child;
        }

        // User is not logged in - redirect to login
        return const LoginScreen();
      },
    );
  }
}

// Alternative: Named Routes Guard
class AuthRouteGuard {
  final AuthService authService;

  AuthRouteGuard({required this.authService});

  Future<bool> canActivate(Route<dynamic> route) async {
    return authService.isLoggedIn;
  }
}