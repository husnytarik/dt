import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'data/discipline_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
    const [DeviceOrientation.portraitUp],
  );

  await Hive.initFlutter();
  final box = await Hive.openBox(DisciplineRepository.boxName);

  runApp(DisciplineApp(repository: DisciplineRepository(box)));
}
