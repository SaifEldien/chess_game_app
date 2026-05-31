import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'injection_container.dart' as di;
import 'features/chess_engine/presentation/bloc/chess_cubit.dart';
import 'features/chess_engine/presentation/pages/chess_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const ChessApp());
}

class ChessApp extends StatelessWidget {
  const ChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chess Strategy & Analytics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0A241A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A241A),
          primary: const Color(0xFFB7924F),
          secondary: const Color(0xFFFBD928),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A241A),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: Colors.white70),
        ),
      ),
      home: BlocProvider(
        create: (context) => di.sl<ChessCubit>(),
        child: const ChessPage(),
      ),
    );
  }
}
