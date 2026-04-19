import '../../models/rating.dart';

class MockRatings {
  MockRatings._();

  static final DateTime _now = DateTime.now();
  static DateTime _daysAgo(int d) => _now.subtract(Duration(days: d));

  static final List<Rating> seed = [
    // t9 completed, both sides rated
    Rating(
      id: 'r_1',
      taskId: 't9',
      fromUserId: 'u_7',
      toUserId: 'u_me',
      score: 5,
      comment: '準時又細心，下次還要找你',
      tags: ['準時完成', '態度友善', '下次還合作'],
      createdAt: _daysAgo(2),
    ),
    Rating(
      id: 'r_2',
      taskId: 't9',
      fromUserId: 'u_me',
      toUserId: 'u_7',
      score: 5,
      comment: '說明很清楚，付款也快',
      tags: ['任務描述清楚', '溝通順暢'],
      createdAt: _daysAgo(2),
    ),

    // t10 completed, both sides rated
    Rating(
      id: 'r_3',
      taskId: 't10',
      fromUserId: 'u_me',
      toUserId: 'u_8',
      score: 5,
      comment: '動作很快',
      tags: ['準時完成'],
      createdAt: _daysAgo(5),
    ),
    Rating(
      id: 'r_4',
      taskId: 't10',
      fromUserId: 'u_8',
      toUserId: 'u_me',
      score: 4,
      tags: ['態度友善'],
      createdAt: _daysAgo(5),
    ),
  ];
}
