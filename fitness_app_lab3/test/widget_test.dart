import 'dart:convert';
import 'dart:io';

import 'package:fitness_app_lab3/data/models/fitness_data.dart';
import 'package:fitness_app_lab3/data/repositories/fitness_repository.dart';
import 'package:fitness_app_lab3/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _JsonRepository implements FitnessRepository {
  _JsonRepository({this.fail = false});

  final bool fail;

  @override
  Future<FitnessData> loadFitnessData() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (fail) throw Exception('no file');
    final raw = File('assets/data/fitness_data.json').readAsStringSync();
    return FitnessData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

void main() {
  // în teste nu descărcăm fonturi de pe internet
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pumpApp(WidgetTester tester, FitnessRepository repo) async {
    tester.view.physicalSize = const Size(1440, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FitnessApp(repository: repo));
  }

  testWidgets('Loading -> Success, căutare, favorite și detalii',
      (tester) async {
    await pumpApp(tester, _JsonRepository());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Good Morning'), findsOneWidget);
    expect(find.text('Arm Strengthening'), findsOneWidget);

    // căutare
    await tester.enterText(find.byKey(const Key('searchField')), 'yoga');
    await tester.pump();
    expect(find.text('Arm Strengthening'), findsNothing);
    expect(find.text('Clear filters'), findsOneWidget);

    // favorite din card
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pump();
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    // detalii
    await tester.tap(find.text('Yoga').last);
    await tester.pumpAndSettle();
    expect(find.text('Available at'), findsOneWidget);
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
  });

  testWidgets('Error -> Try again', (tester) async {
    await pumpApp(tester, _JsonRepository(fail: true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
