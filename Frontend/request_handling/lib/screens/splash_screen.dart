import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling/screens/receiver_home.dart';

import '../riverpod/provider/auth_provider.dart';
import '../utils/app_utils.dart';
import 'end_user_home.dart';
import 'login.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final token = ref.watch(tokenProvider);

    return token.when(
      data: (data) {
        if (data == null || data.isEmpty) {
          return const Login();
        }

        return FutureBuilder<String?>(
          future: AppUtils.getUserRole(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            } else if (snapshot.hasError) {
              return Scaffold(
                body: Center(child: Text(snapshot.error.toString())),
              );
            } else {
              final role = snapshot.data;
              if (role == "receiver") {
                return const ReceiverHome();
              } else {
                return const EndUserHome();
              }
            }
          },
        );
      },
      error: (error, stackTrace) =>
          Scaffold(body: Center(child: Text(error.toString()))),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
