import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/ledger_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/ledger_service.dart';
import 'services/storage_service.dart';
import 'widgets/state_views.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LedgerFlowApp());
}

class LedgerFlowApp extends StatefulWidget {
  const LedgerFlowApp({super.key});

  @override
  State<LedgerFlowApp> createState() => _LedgerFlowAppState();
}

class _LedgerFlowAppState extends State<LedgerFlowApp> {
  late final ApiClient _apiClient;
  late final StorageService _storageService;
  late final AuthProvider _authProvider;
  late final LedgerProvider _ledgerProvider;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _storageService = StorageService();
    _authProvider = AuthProvider(
      apiClient: _apiClient,
      authService: AuthService(_apiClient),
      storageService: _storageService,
    )..initialize();

    _ledgerProvider = LedgerProvider(
      ledgerService: LedgerService(_apiClient),
      onUnauthorized: () {
        _ledgerProvider.resetState();
        _authProvider.logout();
      },
    );
  }

  @override
  void dispose() {
    _authProvider.dispose();
    _ledgerProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<LedgerProvider>.value(value: _ledgerProvider),
      ],
      child: MaterialApp(
        title: 'LedgerFlow',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            brightness: Brightness.light,
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isInitializing) {
              return const Scaffold(
                body: LoadingStateView(message: 'Restoring your session...'),
              );
            }
            if (!auth.isAuthenticated) {
              return const AuthScreen();
            }
            return const HomeShell();
          },
        ),
      ),
    );
  }
}
