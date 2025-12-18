import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/ui/providers/splash_screen_provider.dart';
import 'package:task_manager_app/ui/screens/main_bottom_nav_holder_screen.dart';
import 'package:task_manager_app/ui/screens/sign_in_screen.dart';
import 'package:task_manager_app/ui/utils/asset_paths.dart';
import 'package:task_manager_app/ui/widgets/screen_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String name = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _moveToNextScreen();
  }

  Future<void> _moveToNextScreen() async {
    final splashProvider = Provider.of<SplashScreenProvider>(
      context,
      listen: false,
    );

    final result = await splashProvider.checkAuthenticationStatus();

    if (result['success'] == true) {
      if (result['isAuthenticated'] == true) {
        Navigator.pushReplacementNamed(context, MainBottomNavHolderScreen.name);
      } else {
        Navigator.pushReplacementNamed(context, SignInScreen.name);
      }
    } else {
      Navigator.pushReplacementNamed(context, SignInScreen.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final splashProvider = Provider.of<SplashScreenProvider>(context);

    return Scaffold(
      body: ScreenBackground(
        child: Center(
          child: SvgPicture.asset(AssetPaths.educationSvg, width: 120),
        ),
      ),
    );
  }
}
