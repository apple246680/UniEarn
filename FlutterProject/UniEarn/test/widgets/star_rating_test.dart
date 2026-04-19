import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniearn/widgets/star_rating.dart';

void main() {
  group('StarRating', () {
    testWidgets('renders the correct number of filled stars', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: StarRating(value: 3.4)),
      ));
      // 3.4 rounds to 3 filled (floor with .round() = 3)
      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_outline), findsNWidgets(2));
    });

    testWidgets('fires onChanged with tapped star index', (tester) async {
      int? picked;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: StarRating(
            value: 0,
            onChanged: (v) => picked = v,
          ),
        ),
      ));
      final icons = find.byIcon(Icons.star_outline);
      expect(icons, findsNWidgets(5));
      await tester.tap(icons.at(3));
      expect(picked, 4);
    });
  });
}
