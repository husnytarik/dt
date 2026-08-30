import 'dart:io';

import 'package:flutter/widgets.dart';

import 'package:discipline_timer/app.dart';
import 'package:discipline_timer/data/discipline_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory dir;
  late Box box;
  var counter = 0;

  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('dt_widget');
    Hive.init(dir.path);
    box = await Hive.openBox(
      'widget_${counter++}',
      compactionStrategy: (_, __) => false,
    );
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  testWidgets('home renders the HUD and a mission opens a locked session',
      (tester) async {
    await tester.pumpWidget(
      DisciplineApp(repository: DisciplineRepository(box)),
    );
    await tester.pump();

    expect(find.text('ACTIVE STREAK'), findsOneWidget);
    expect(find.text('DISCIPLINE XP'), findsOneWidget);
    expect(find.text('ALPHA'), findsOneWidget);

    await tester.tap(find.text('ALPHA'));
    await tester.pump(); // start route push
    await tester.pump(const Duration(seconds: 1)); // let the transition finish

    expect(find.text('LOCKED'), findsOneWidget);

    // Unmount so the per-session TimerCubit cancels its ticker.
    await tester.pumpWidget(const SizedBox());
  });
}
