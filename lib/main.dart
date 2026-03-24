import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'constants/app_constants.dart';
import 'services/app_state.dart';
import 'screens/dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark));
  runApp(const TarlaAIApp());
}

class TarlaAIApp extends StatefulWidget {
  const TarlaAIApp({super.key});
  @override State<TarlaAIApp> createState() => _TarlaAIAppState();
}

class _TarlaAIAppState extends State<TarlaAIApp> {
  final state = AppState();
  @override void initState() { super.initState(); state.init(); state.addListener(() => setState(() {})); }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TarlaAI',
    theme: appTheme(),
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    supportedLocales: const [Locale('tr', 'TR')],
    home: DashboardScreen(state: state),
  );
}
