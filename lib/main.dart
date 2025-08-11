
import 'package:flutter/material.dart';
import 'package:hris_absensi/features/splash/splash_screen.dart';
import 'package:hris_absensi/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();
  
  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://gawprewglybdpgrmwllp.supabase.co',
    anonKey: 'sb_publishable_QPBHo6UjQ4bAsQc3pfhDaQ_VGlBpaMR',
  );

  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'HRIS Absensi',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}