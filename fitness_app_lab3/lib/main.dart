import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/fitness_repository.dart';
import 'logic/home/home_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() => runApp(FitnessApp(repository: AssetFitnessRepository()));

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key, required this.repository});

  final FitnessRepository repository;

  @override
  Widget build(BuildContext context) {
    // Cubit-ul e pus deasupra MaterialApp, ca toate ecranele
    // (Home, detalii program, detalii sală) să aibă acces la aceeași stare.
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (_) => HomeCubit(repository)..load(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fitness',
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.white,
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
