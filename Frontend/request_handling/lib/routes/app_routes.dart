import 'package:flutter/material.dart';
import 'package:request_handling/models/request.dart';
import 'package:request_handling/screens/login.dart';
import 'package:request_handling/screens/register.dart';
import '../screens/end_user_home.dart';
import '../screens/receiver_home.dart';
import '../screens/request_detail.dart';
import '../screens/review_request_screen.dart';
import '../screens/user_request_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case '/register':
        return MaterialPageRoute(builder: (_) => const Register());

      case '/login':
        return MaterialPageRoute(builder: (_) => const Login());

      case '/endUserHome':
        return MaterialPageRoute(builder: (_) => const EndUserHome());

      case '/createRequest':
        return MaterialPageRoute(builder: (_) => const UserRequestScreen());

      case '/requestDetails':
        final request = settings.arguments as Request;
        return MaterialPageRoute(
          builder: (_) => RequestDetail(request: request),
        );

      case '/receiverHome':
        return MaterialPageRoute(builder: (_) => const ReceiverHome());

      case '/reviewRequest':
        final request = settings.arguments as Request;
        return MaterialPageRoute(
          builder: (_) => ReviewRequestScreen(request: request),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
