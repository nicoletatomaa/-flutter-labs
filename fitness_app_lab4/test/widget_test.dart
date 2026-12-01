import 'package:fitness_app_lab4/core/error/failures.dart';
import 'package:fitness_app_lab4/core/result/result.dart';
import 'package:fitness_app_lab4/domain/usecases/get_gym_details.dart';
import 'package:fitness_app_lab4/domain/usecases/get_home_feed.dart';
import 'package:fitness_app_lab4/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'helpers.dart';

void main() {
  // în teste nu descărcăm fonturi de pe internet
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pumpApp(WidgetTester tester, FakeFitnessRepository repo) async {
    tester.view.physicalSize = const Size(1440, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FitnessApp(
      getHomeFeed: GetHomeFeed(repo),
      getGymDetails: GetGymDetails(repo),
    ));
  }

  testWidgets('Loading -> Success -> detalii program -> detalii sală',
      (tester) async {
    final repo = FakeFitnessRepository(
      feed: Success(feedEntity()),
      gym: Success(gymEntity()),
      delay: const Duration(milliseconds: 100),
    );
    await pumpApp(tester, repo);
    expect(find.text('Loading workouts...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Good Morning'), findsOneWidget);
    expect(find.text('Arm Strengthening'), findsOneWidget);
    expect(repo.gymCalls, 0); // /feed/details se cere doar la nevoie

    await tester.tap(find.text('Cardio Training'));
    await tester.pump(); // pornește navigarea
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Available at'), findsOneWidget);
    expect(repo.gymCalls, 1);

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mid City Gym Training'), findsOneWidget);

    await tester.tap(find.text('Mid City Gym Training'));
    await tester.pumpAndSettle();
    expect(find.text('Amenities'), findsOneWidget);
    expect(find.text('Showers'), findsOneWidget);
    expect(repo.gymCalls, 1); // datele sălii erau deja încărcate
  });

  testWidgets('Error -> Try again -> Success', (tester) async {
    final repo = FakeFitnessRepository(
      feed: const Failed(NetworkFailure()),
      gym: Success(gymEntity()),
    );
    await pumpApp(tester, repo);
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    repo.feed = Success(feedEntity());
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.text('Good Morning'), findsOneWidget);
  });
}
