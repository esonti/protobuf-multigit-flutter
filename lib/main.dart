import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'providers/video_provider.dart';
import 'providers/statistics_provider.dart';
import 'services/grpc_client.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => VideoProvider(GrpcClient()),
        ),
        ChangeNotifierProvider(
          create: (_) => StatisticsProvider(GrpcClient()),
        ),
      ],
      child: MaterialApp(
        title: 'Protobuf Multi-Git PoC',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
