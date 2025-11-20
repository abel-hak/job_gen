import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_gen_mobile/features/auth/presentaion/bloc/auth_bloc.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/auth/forgot_password.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/auth/verify_email.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/landing/on_boarding_screen.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/landing/splash_screen.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/auth/reset_password_page.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/auth/sign_in_page.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/auth/sign_up_page.dart';
import 'package:job_gen_mobile/features/auth/presentaion/pages/home_screen.dart';

// User management imports
import 'package:job_gen_mobile/features/admin/presentation/bloc/user_list/user_list_bloc.dart';
import 'package:job_gen_mobile/features/admin/presentation/bloc/user_management/user_management_bloc.dart';
import 'package:job_gen_mobile/features/admin/presentation/pages/admin_dashboard_screen.dart';
import 'package:job_gen_mobile/features/admin/presentation/pages/user_list_screen.dart';

// Job management imports
import 'package:job_gen_mobile/features/admin/presentation/bloc/job_list/job_list_bloc.dart';
import 'package:job_gen_mobile/features/admin/presentation/bloc/job_management/job_management_bloc.dart';
import 'package:job_gen_mobile/features/admin/presentation/pages/job_list_screen.dart';
import 'package:job_gen_mobile/features/admin/presentation/pages/job_form_screen.dart';
import 'package:job_gen_mobile/features/admin/presentation/pages/job_details_screen.dart';

import 'package:job_gen_mobile/core/widgets/admin_role_guard.dart';

import 'package:job_gen_mobile/features/chatbot/presentation/bloc/chat_bloc.dart';
import 'package:job_gen_mobile/features/chatbot/presentation/pages/chat_landing_page.dart';
import 'package:job_gen_mobile/features/chatbot/presentation/pages/chat_page.dart';

import 'package:job_gen_mobile/features/contact/presentation/bloc/contact_bloc.dart';
import 'package:job_gen_mobile/features/contact/presentation/pages/contact_form.dart';
import 'package:job_gen_mobile/features/jobs/presentation/bloc/jobs_bloc.dart';
import 'package:job_gen_mobile/features/jobs/presentation/pages/job_listing_page.dart';
import 'package:job_gen_mobile/features/jobs/presentation/pages/job_detail_page.dart';
import 'package:job_gen_mobile/features/jobs/presentation/pages/job_stats_page.dart';

// User Profile
import 'package:job_gen_mobile/features/user_profile/presentation/pages/user_profile_page.dart';

import 'injection_container.dart' as di;

// Web-specific main entry point
void main() {
  // Catch all errors in the Flutter framework
  FlutterError.onError = (FlutterErrorDetails details) {
    developer.log('Flutter error: ${details.exception}');
    developer.log('Stack trace: ${details.stack}');
    FlutterError.presentError(details);
  };

  // Catch all errors that occur in the Dart zone
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      try {
        // Initialize only essential services for web
        await _initWebServices();
        runApp(const WebApp());
      } catch (e, stackTrace) {
        developer.log('Error during app initialization: $e');
        developer.log('Stack trace: $stackTrace');
        // Show a simple error UI instead of crashing
        runApp(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Something went wrong',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Error: $e',
                        style: const TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Builder(
                        builder: (context) => ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please close this browser tab')),
                            );
                          },
                          child: const Text('Close App'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    },
    (error, stackTrace) {
      developer.log('Uncaught error: $error');
      developer.log('Stack trace: $stackTrace');
    },
  );
}

// Initialize only the essential services for web
Future<void> _initWebServices() async {
  final sl = di.sl;
  
  // Initialize core services
  await di.initCoreServices();
  
  // Initialize auth services
  await di.initAuthServices();
  
  // Initialize job services
  await di.initJobServices();
}

// Web-specific app with limited functionality
class WebApp extends StatelessWidget {
  const WebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => di.sl<AuthBloc>()),
        BlocProvider<JobsBloc>(create: (context) => di.sl<JobsBloc>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'JobGen Web',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 132, 88, 208),
          ),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          //auth
          '/': (_) => const SplashScreen(),
          '/onboarding': (_) => const OnBoardingScreen(),
          '/sign_up': (_) => SignUpPage(),
          '/verify_email': (_) => VerifyEmailPage(),
          '/sign_in': (_) => SignInPage(),
          '/forgot_password': (_) => ForgotPasswordPage(),
          '/reset_password': (_) => ResetPasswordPage(),
          '/home': (_) => const HomeScreen(),
          
          //jobs
          '/job_listing': (_) => JobListingPage(),
          '/job_detail': (_) => const JobDetailPage(),
          '/job_stats': (_) => const JobStatsPage(),
          
          //chatbot
          '/chatbot_landing': (_) => const ChatLandingPage(),
          '/chatbot': (_) => const ChatPage(),
          
          //contact
          '/contact':(_)=>ContactForm(),
          
          // Web-specific message for unsupported features
          '/profile': (_) => const UnsupportedFeatureScreen(
            featureName: 'User Profile',
            message: 'User profile management is not available in the web version.',
          ),
          '/admin_dashboard': (_) => const UnsupportedFeatureScreen(
            featureName: 'Admin Dashboard',
            message: 'Admin features are not available in the web version.',
          ),
        },
      ),
    );
  }
}

// Screen to show for unsupported features in web
class UnsupportedFeatureScreen extends StatelessWidget {
  final String featureName;
  final String message;
  
  const UnsupportedFeatureScreen({
    super.key,
    required this.featureName,
    required this.message,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(featureName),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.web_asset_off,
                size: 80,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              Text(
                'Feature Not Available',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/job_listing');
                },
                child: const Text('Go to Job Listings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
