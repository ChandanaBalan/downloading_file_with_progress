import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'injection/dependency_injection.dart' as dependency_injection;
import 'injection/dependency_injection.dart';

import 'features/download/presentation/cubit/download_cubit.dart';
import 'features/download/presentation/pages/download_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dependency_injection.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DownloadCubit>(
      create: (_) => sl<DownloadCubit>(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const DownloadPage(),
      ),
    );
  }
}