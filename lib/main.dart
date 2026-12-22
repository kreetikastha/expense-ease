import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/expense_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExpenseEaseApp());
}

class ExpenseEaseApp extends StatelessWidget {
  const ExpenseEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ExpenseProvider>(
          create: (_) => ExpenseProvider(),
          update: (_, auth, expenseProvider) {
            final provider = expenseProvider ?? ExpenseProvider();
            if (auth.isAuthenticated && auth.userEmail.isNotEmpty) {
              provider.setCurrentUser(auth.userEmail);
            }
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ExpenseEase',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F8FA),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4776E6),
            primary: const Color(0xFF4776E6),
            surface: const Color(0xFFF7F8FA),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF7F8FA),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            if (auth.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (!auth.isAuthenticated) {
              return const LoginScreen();
            }
            return const MainScreen();
          },
        ),
      ),
    );
  }
}
