import 'package:flutter_test/flutter_test.dart';
import 'package:route_tracker/models/route_statistics.dart';

void main() {
  group('RouteStatistics tests', () {
    test('1. Відстань 1000 м дорівнює 1 км', () {
      const statistics = RouteStatistics(
        distanceMeters: 1000,
        durationSeconds: 100,
        averageSpeedKmh: 10,
      );

      expect(
        statistics.distanceKm,
        1.0,
      );
    });

    test('2. Відстань 2500 м дорівнює 2.5 км', () {
      const statistics = RouteStatistics(
        distanceMeters: 2500,
        durationSeconds: 100,
        averageSpeedKmh: 10,
      );

      expect(
        statistics.distanceKm,
        2.5,
      );
    });

    test('3. Середня швидкість розраховується правильно', () {
      final statistics =
          RouteStatistics.calculate(
        distanceMeters: 1000,
        durationSeconds: 360,
      );

      expect(
        statistics.averageSpeedKmh,
        closeTo(10.0, 0.001),
      );
    });

    test('4. Швидкість для 5 км за 30 хв дорівнює 10 км/год', () {
      final statistics =
          RouteStatistics.calculate(
        distanceMeters: 5000,
        durationSeconds: 1800,
      );

      expect(
        statistics.averageSpeedKmh,
        closeTo(10.0, 0.001),
      );
    });

    test('5. Нульова відстань дає швидкість 0', () {
      final statistics =
          RouteStatistics.calculate(
        distanceMeters: 0,
        durationSeconds: 600,
      );

      expect(
        statistics.averageSpeedKmh,
        0.0,
      );
    });

    test('6. Нульова тривалість не викликає ділення на нуль', () {
      final statistics =
          RouteStatistics.calculate(
        distanceMeters: 1000,
        durationSeconds: 0,
      );

      expect(
        statistics.averageSpeedKmh,
        0.0,
      );
    });

    test('7. Час 3661 секунд форматується як 01:01:01', () {
      const statistics = RouteStatistics(
        distanceMeters: 1000,
        durationSeconds: 3661,
        averageSpeedKmh: 1,
      );

      expect(
        statistics.formattedDuration,
        '01:01:01',
      );
    });

    test('8. Час 59 секунд форматується як 00:00:59', () {
      const statistics = RouteStatistics(
        distanceMeters: 100,
        durationSeconds: 59,
        averageSpeedKmh: 1,
      );

      expect(
        statistics.formattedDuration,
        '00:00:59',
      );
    });
  });
}