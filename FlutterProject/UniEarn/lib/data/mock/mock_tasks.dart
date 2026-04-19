import '../../models/task.dart';

class MockTasks {
  MockTasks._();

  static final DateTime _now = DateTime.now();
  static DateTime _minAgo(int m) => _now.subtract(Duration(minutes: m));
  static DateTime _hoursAgo(int h) => _now.subtract(Duration(hours: h));
  static DateTime _daysAgo(int d) => _now.subtract(Duration(days: d));

  static final List<Task> seed = [
    // PENDING (6)
    Task(
      id: 't1',
      publisherId: 'u_me',
      title: '幫忙代買學餐炸雞套餐',
      category: TaskCategory.errand,
      location: '女二舍 3 樓交誼廳',
      deadline: _now.add(const Duration(hours: 2)),
      description: '要微辣、不要酸黃瓜，含飲料選可樂。找零不用回。',
      reward: 80,
      status: TaskStatus.pending,
      verificationCode: '4837',
      isUrgent: false,
      createdAt: _minAgo(4),
    ),
    Task(
      id: 't2',
      publisherId: 'u_1',
      title: '期中考微積分小組讀書會',
      category: TaskCategory.tutoring,
      location: '圖書館 B1 討論室',
      deadline: _now.add(const Duration(days: 2)),
      description: '找一位學長姐帶 3 小時，主題第 4、5 章。',
      reward: 300,
      status: TaskStatus.pending,
      verificationCode: '1920',
      isUrgent: false,
      createdAt: _minAgo(18),
    ),
    Task(
      id: 't3',
      publisherId: 'u_2',
      title: '幫忙搬宿舍冰箱到三樓',
      category: TaskCategory.lifehack,
      location: '男三舍 1F → 3F',
      deadline: _now.add(const Duration(hours: 4)),
      description: '小型冰箱，一個人搬較吃力，找一個力氣大的夥伴。',
      reward: 150,
      status: TaskStatus.pending,
      verificationCode: '7701',
      isUrgent: true,
      createdAt: _minAgo(32),
    ),
    Task(
      id: 't4',
      publisherId: 'u_3',
      title: '代印微積分考古題 30 頁',
      category: TaskCategory.other,
      location: '校門口影印店',
      description: '雙面黑白即可。',
      reward: 30,
      status: TaskStatus.pending,
      verificationCode: '5566',
      isUrgent: false,
      createdAt: _hoursAgo(1),
    ),
    Task(
      id: 't5',
      publisherId: 'u_4',
      title: '代領便利商店包裹送男三舍',
      category: TaskCategory.errand,
      location: '7-11 大學店',
      description: '已付款，憑取件碼直接領。',
      reward: 40,
      status: TaskStatus.pending,
      verificationCode: '3311',
      isUrgent: false,
      createdAt: _hoursAgo(2),
    ),
    Task(
      id: 't6',
      publisherId: 'u_10',
      title: '幫忙填問卷 5 分鐘',
      category: TaskCategory.other,
      location: '線上任務',
      description: '5 分鐘問卷，填完截圖最後頁面即可。',
      reward: 15,
      status: TaskStatus.pending,
      verificationCode: '9900',
      isUrgent: false,
      createdAt: _hoursAgo(3),
    ),

    // IN_PROGRESS (2)
    Task(
      id: 't7',
      publisherId: 'u_me',
      hunterId: 'u_5',
      title: '幫忙買大門口的滷味，微辣不要蔥',
      category: TaskCategory.errand,
      location: '女二舍 3 樓交誼廳',
      deadline: _now.add(const Duration(hours: 1)),
      description: '滷味攤在全家旁邊，錢已含代購費。',
      reward: 150,
      status: TaskStatus.inProgress,
      verificationCode: '7421',
      isUrgent: true,
      createdAt: _minAgo(45),
      acceptedAt: _minAgo(15),
    ),
    Task(
      id: 't8',
      publisherId: 'u_6',
      hunterId: 'u_me',
      title: '英文作文潤稿 500 字',
      category: TaskCategory.tutoring,
      location: '線上任務',
      description: '一篇 500 字作文，修語法與用字建議。',
      reward: 200,
      status: TaskStatus.inProgress,
      verificationCode: '8812',
      isUrgent: false,
      createdAt: _hoursAgo(4),
      acceptedAt: _hoursAgo(3),
    ),

    // COMPLETED (2)
    Task(
      id: 't9',
      publisherId: 'u_7',
      hunterId: 'u_me',
      title: '晚餐時間幫買手搖飲',
      category: TaskCategory.errand,
      location: '女二舍大門口',
      description: '經典奶茶、微糖、少冰。',
      reward: 50,
      status: TaskStatus.completed,
      verificationCode: '2034',
      isUrgent: false,
      createdAt: _daysAgo(2),
      acceptedAt: _daysAgo(2).add(const Duration(minutes: 10)),
      completedAt: _daysAgo(2).add(const Duration(hours: 1)),
    ),
    Task(
      id: 't10',
      publisherId: 'u_me',
      hunterId: 'u_8',
      title: '幫忙借印表機列印履歷',
      category: TaskCategory.other,
      location: '研究生辦公室',
      reward: 25,
      status: TaskStatus.completed,
      verificationCode: '1188',
      isUrgent: false,
      createdAt: _daysAgo(5),
      acceptedAt: _daysAgo(5).add(const Duration(minutes: 5)),
      completedAt: _daysAgo(5).add(const Duration(minutes: 40)),
    ),

    // CANCELLED (1)
    Task(
      id: 't11',
      publisherId: 'u_9',
      title: '幫忙占圖書館四樓靠窗位',
      category: TaskCategory.other,
      location: '圖書館 4F',
      description: '需要插座。',
      reward: 20,
      status: TaskStatus.cancelled,
      verificationCode: '0000',
      isUrgent: false,
      createdAt: _daysAgo(1),
    ),

    // More PENDING (1) — for a richer list
    Task(
      id: 't12',
      publisherId: 'u_2',
      title: '代領系辦文件送女一舍',
      category: TaskCategory.errand,
      location: '資工系辦',
      reward: 20,
      status: TaskStatus.pending,
      verificationCode: '4412',
      isUrgent: false,
      createdAt: _hoursAgo(5),
    ),
  ];

  static Task byId(String id) {
    return seed.firstWhere((t) => t.id == id);
  }
}
