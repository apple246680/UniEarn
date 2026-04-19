import '../../models/app_notification.dart';

class MockNotifications {
  MockNotifications._();

  static final DateTime _now = DateTime.now();
  static DateTime _minAgo(int m) => _now.subtract(Duration(minutes: m));
  static DateTime _hoursAgo(int h) => _now.subtract(Duration(hours: h));
  static DateTime _daysAgo(int d) => _now.subtract(Duration(days: d));

  static final List<AppNotification> seed = [
    AppNotification(
      id: 'n_1',
      userId: 'u_me',
      type: NotificationType.taskAccepted,
      title: '任務已被接單',
      body: 'Eric 已接下你的任務「幫忙買大門口的滷味，微辣不要蔥」',
      taskId: 't7',
      isRead: false,
      createdAt: _minAgo(15),
    ),
    AppNotification(
      id: 'n_2',
      userId: 'u_me',
      type: NotificationType.chat,
      title: 'Fiona',
      body: '辛苦了！期中很趕，非常感謝。',
      taskId: 't8',
      isRead: false,
      createdAt: _minAgo(22),
    ),
    AppNotification(
      id: 'n_3',
      userId: 'u_me',
      type: NotificationType.rating,
      title: '待評價',
      body: '你有一筆交易待評價：晚餐時間幫買手搖飲',
      taskId: 't9',
      isRead: true,
      createdAt: _daysAgo(2),
    ),
    AppNotification(
      id: 'n_4',
      userId: 'u_me',
      type: NotificationType.taskCompleted,
      title: '任務完成',
      body: '50 UC 已入帳，記得給對方評價',
      taskId: 't9',
      isRead: true,
      createdAt: _daysAgo(2).add(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n_5',
      userId: 'u_me',
      type: NotificationType.taskCompleted,
      title: '任務完成',
      body: '幫忙借印表機列印履歷 — 獵人已完成任務',
      taskId: 't10',
      isRead: true,
      createdAt: _daysAgo(5).add(const Duration(minutes: 40)),
    ),
    AppNotification(
      id: 'n_6',
      userId: 'u_me',
      type: NotificationType.system,
      title: '歡迎加入 UniEarn',
      body: '恭喜獲得 50 UC 體驗金，去任務大廳看看吧',
      isRead: true,
      createdAt: _daysAgo(21),
    ),
    AppNotification(
      id: 'n_7',
      userId: 'u_me',
      type: NotificationType.cancelled,
      title: '任務已取消',
      body: '你詢問過的任務「幫忙占圖書館四樓靠窗位」已被取消',
      taskId: 't11',
      isRead: true,
      createdAt: _hoursAgo(18),
    ),
  ];
}
