import 'package:fitness_app_lab4/data/models/gym_details_model.dart';
import 'package:fitness_app_lab4/data/models/home_feed_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  group('HomeFeedModel (GET /feed)', () {
    test('fromJson -> toEntity parsează tot răspunsul', () {
      final feed = feedEntity();
      expect(feed.header.greeting, 'Good Morning');
      expect(feed.header.hasUnreadNotifications, isTrue);
      expect(feed.challenge.completed, 15);
      expect(feed.challenge.progress, 0.75);
      expect(feed.featuredPlans, hasLength(2));
      expect(feed.filters.map((f) => f.id),
          ['all', 'pilates', 'cardio', 'boxing', 'yoga']);
      expect(feed.programs.map((p) => p.id), ['wp001', 'wp002', 'wp003']);
      expect(feed.programs[1].isPro, isTrue);
    });

    test('deduce categoria programelor din titlu', () {
      expect(feedEntity().programs.map((p) => p.category),
          ['yoga', 'strength', 'cardio']);
    });

    test('toJson -> fromJson păstrează datele (round trip)', () {
      final model = HomeFeedModel.fromJson(fixture('feed.json'));
      final again = HomeFeedModel.fromJson(model.toJson());
      expect(again.toEntity(), model.toEntity());
    });

    test('câmpurile opționale lipsă primesc valori implicite', () {
      final model = HomeFeedModel.fromJson({
        'header': {'date': 'Mon'},
        'todaysChallenge': {'completed': 1, 'total': 4},
        'workoutPrograms': <String, dynamic>{},
      });
      final feed = model.toEntity();
      expect(feed.header.greeting, '');
      expect(feed.challenge.progress, 0.25); // calculat din completed/total
      expect(feed.featuredPlans, isEmpty);
      expect(feed.programs, isEmpty);
    });
  });

  group('GymDetailsModel (GET /feed/details)', () {
    test('fromJson -> toEntity', () {
      final gym = gymEntity();
      expect(gym.name, 'Mid City Gym Training');
      expect(gym.rating, 4.5);
      expect(gym.reviewCount, 1232);
      expect(gym.amenities.map((a) => a.name), ['Showers', 'Lockers']);
      expect(gym.formattedPrice, '\$69.00');
      expect(gym.pricePeriod, 'week');
      expect(gym.reserveLabel, 'Reserve');
      expect(gym.reserveEnabled, isTrue);
    });

    test('toJson -> fromJson (round trip)', () {
      final model = GymDetailsModel.fromJson(fixture('feed_details.json'));
      final again = GymDetailsModel.fromJson(model.toJson());
      expect(again.toEntity(), model.toEntity());
    });
  });
}
