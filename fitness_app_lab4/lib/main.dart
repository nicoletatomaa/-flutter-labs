import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'domain/usecases/get_gym_details.dart';
import 'domain/usecases/get_home_feed.dart';
import 'presentation/cubits/gym/gym_cubit.dart';
import 'presentation/cubits/home/home_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(FitnessApp(getHomeFeed: sl(), getGymDetails: sl()));
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({
    super.key,
    required this.getHomeFeed,
    required this.getGymDetails,
  });

  final GetHomeFeed getHomeFeed;
  final GetGymDetails getGymDetails;

  @override
  Widget build(BuildContext context) {
    // Cubit-urile sunt puse deasupra MaterialApp, ca toate ecranele
    // (Home, detalii program, detalii sală) să aibă acces la aceeași stare.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeCubit(getHomeFeed)..load()),
        // lazy: se creează (și cere /feed/details) abia la prima folosire
        BlocProvider(create: (_) => GymCubit(getGymDetails)),
      ],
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
    );
  }
}
