import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/discipline_repository.dart';
import 'logic/stats/stats_cubit.dart';
import 'theme/app_theme.dart';
import 'ui/screens/home_screen.dart';

class DisciplineApp extends StatelessWidget {
  const DisciplineApp({super.key, required this.repository});

  final DisciplineRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (_) => StatsCubit(repository),
        child: MaterialApp(
          title: 'Discipline Timer',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
