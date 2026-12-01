import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitness_app_lab4/core/error/failures.dart';
import 'package:fitness_app_lab4/core/network/api_client.dart';
import 'package:fitness_app_lab4/core/result/result.dart';
import 'package:fitness_app_lab4/data/datasources/fitness_remote_data_source.dart';
import 'package:fitness_app_lab4/data/repositories/fitness_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Construiește lanțul real ApiClient -> DataSource -> Repository,
/// dar cu un client HTTP fals (MockClient) în loc de internet.
FitnessRepositoryImpl buildRepository(
  MockClientHandler handler, {
  Duration timeout = const Duration(seconds: 5),
}) {
  final api = ApiClient(
    client: MockClient(handler),
    baseUrl: 'https://api.test',
    timeout: timeout,
  );
  return FitnessRepositoryImpl(FitnessRemoteDataSourceImpl(api));
}

String fixtureText(String name) =>
    File('test/fixtures/$name').readAsStringSync();

void main() {
  test('GET /feed -> Success cu entitatea HomeFeed', () async {
    late Uri calledUri;
    final repo = buildRepository((request) async {
      calledUri = request.url;
      return http.Response.bytes(utf8.encode(fixtureText('feed.json')), 200);
    });

    final result = await repo.getHomeFeed();

    expect(calledUri.toString(), 'https://api.test/feed');
    expect(result, isA<Success>());
    expect((result as Success).data.programs, hasLength(3));
  });

  test('GET /feed/details -> Success cu entitatea Gym', () async {
    final repo = buildRepository((request) async {
      expect(request.url.path, '/feed/details');
      return http.Response(fixtureText('feed_details.json'), 200);
    });

    final result = await repo.getGymDetails();
    expect((result as Success).data.name, 'Mid City Gym Training');
  });

  Future<Failure> failureFor(MockClientHandler handler,
      {Duration timeout = const Duration(seconds: 5)}) async {
    final result =
        await buildRepository(handler, timeout: timeout).getHomeFeed();
    return (result as Failed).failure;
  }

  test('status 500 -> ServerFailure', () async {
    final f = await failureFor((_) async => http.Response('oops', 500));
    expect(f, const ServerFailure(500));
  });

  test('fără internet -> NetworkFailure', () async {
    final f = await failureFor(
        (_) async => throw http.ClientException('Failed host lookup'));
    expect(f, isA<NetworkFailure>());
  });

  test('server prea lent -> TimeoutFailure', () async {
    final f = await failureFor(
      (_) => Completer<http.Response>().future, // nu răspunde niciodată
      timeout: const Duration(milliseconds: 50),
    );
    expect(f, isA<TimeoutFailure>());
  });

  test('corp care nu e JSON -> ParsingFailure', () async {
    final f = await failureFor((_) async => http.Response('<html>', 200));
    expect(f, isA<ParsingFailure>());
  });

  test('JSON cu structură greșită -> ParsingFailure', () async {
    final f = await failureFor(
        (_) async => http.Response('{"header": "nu e obiect"}', 200));
    expect(f, isA<ParsingFailure>());
  });
}
