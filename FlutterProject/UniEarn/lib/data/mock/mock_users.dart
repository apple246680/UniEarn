import '../../models/user.dart';

class MockUsers {
  MockUsers._();

  static final User me = User(
    id: 'u_me',
    username: 'mingchun',
    displayName: '小明',
    realName: '王小明',
    phone: '0912-345-678',
    email: 'ming@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '資訊工程學系',
    grade: Grade.sophomore,
    bio: '住女二舍，有空檔就順路接單。',
    gender: Gender.male,
    walletBalance: 420,
    rating: 4.8,
    ratingCount: 23,
    completedCount: 8,
    publishedCount: 5,
    totalEarned: 1240,
    verificationStatus: VerificationStatus.approved,
    studentIdUrl: 'mock://student_id/u_me.jpg',
  );

  static final User alex = User(
    id: 'u_1',
    username: 'alex_li',
    displayName: '阿力',
    phone: '0922-111-111',
    email: 'alex@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '機械工程學系',
    grade: Grade.junior,
    walletBalance: 180,
    rating: 4.6,
    ratingCount: 15,
  );

  static final User bella = User(
    id: 'u_2',
    username: 'bella_c',
    displayName: '貝拉',
    phone: '0922-222-222',
    email: 'bella@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '外國語文學系',
    grade: Grade.senior,
    walletBalance: 340,
    rating: 4.9,
    ratingCount: 41,
  );

  static final User chen = User(
    id: 'u_3',
    username: 'chen_1',
    displayName: '小陳',
    phone: '0922-333-333',
    email: 'chen@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '會計學系',
    grade: Grade.freshman,
    walletBalance: 95,
    rating: 4.3,
    ratingCount: 6,
  );

  static final User dora = User(
    id: 'u_4',
    username: 'dora_w',
    displayName: '朵拉',
    phone: '0922-444-444',
    email: 'dora@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '心理學系',
    grade: Grade.sophomore,
    walletBalance: 210,
    rating: 4.7,
    ratingCount: 19,
  );

  static final User eric = User(
    id: 'u_5',
    username: 'eric_k',
    displayName: 'Eric',
    phone: '0922-555-555',
    email: 'eric@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '資管系',
    grade: Grade.junior,
    walletBalance: 120,
    rating: 4.5,
    ratingCount: 12,
  );

  static final User fiona = User(
    id: 'u_6',
    username: 'fiona',
    displayName: 'Fiona',
    phone: '0922-666-666',
    email: 'fiona@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '外文系',
    grade: Grade.graduate,
    walletBalance: 560,
    rating: 4.9,
    ratingCount: 52,
  );

  static final User george = User(
    id: 'u_7',
    username: 'george_y',
    displayName: '喬治',
    phone: '0922-777-777',
    email: 'george@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '經濟學系',
    grade: Grade.senior,
    walletBalance: 75,
    rating: 4.2,
    ratingCount: 8,
  );

  static final User hana = User(
    id: 'u_8',
    username: 'hana',
    displayName: 'Hana',
    phone: '0922-888-888',
    email: 'hana@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '社會學系',
    grade: Grade.sophomore,
    walletBalance: 230,
    rating: 4.8,
    ratingCount: 27,
  );

  static final User ivan = User(
    id: 'u_9',
    username: 'ivan',
    displayName: '伊凡',
    phone: '0922-999-999',
    email: 'ivan@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '物理學系',
    grade: Grade.junior,
    walletBalance: 310,
    rating: 4.4,
    ratingCount: 11,
  );

  static final User jenny = User(
    id: 'u_10',
    username: 'jenny_h',
    displayName: 'Jenny',
    phone: '0922-000-000',
    email: 'jenny@ntu.edu.tw',
    university: '國立臺灣大學',
    department: '化學系',
    grade: Grade.freshman,
    walletBalance: 55,
    rating: 4.5,
    ratingCount: 3,
  );

  static final User kevin = User(
    id: 'u_11',
    username: 'kevin_p',
    displayName: 'Kevin',
    realName: '潘凱文',
    phone: '0923-111-222',
    email: 'kevin@nccu.edu.tw',
    university: '國立政治大學',
    department: '資訊管理學系',
    grade: Grade.freshman,
    walletBalance: 0,
    verificationStatus: VerificationStatus.pending,
    studentIdUrl: 'mock://student_id/u_11.jpg',
    studentIdSubmittedAt: DateTime.now().subtract(const Duration(hours: 3)),
  );

  static final User lily = User(
    id: 'u_12',
    username: 'lily_c',
    displayName: 'Lily',
    realName: '陳立立',
    phone: '0923-333-444',
    email: 'lily@nthu.edu.tw',
    university: '國立清華大學',
    department: '電機工程',
    grade: Grade.sophomore,
    walletBalance: 0,
    verificationStatus: VerificationStatus.pending,
    studentIdUrl: 'mock://student_id/u_12.jpg',
    studentIdSubmittedAt: DateTime.now().subtract(const Duration(hours: 20)),
  );

  static final User max = User(
    id: 'u_13',
    username: 'max_s',
    displayName: 'Max',
    realName: '蘇邁克斯',
    phone: '0923-555-666',
    email: 'max@nctu.edu.tw',
    university: '國立陽明交通大學',
    grade: Grade.junior,
    walletBalance: 0,
    verificationStatus: VerificationStatus.rejected,
    studentIdUrl: 'mock://student_id/u_13.jpg',
    studentIdSubmittedAt: DateTime.now().subtract(const Duration(days: 2)),
    verificationNote: '照片模糊,請重新上傳清晰正面照',
  );

  static final List<User> all = [
    me,
    alex,
    bella,
    chen,
    dora,
    eric,
    fiona,
    george,
    hana,
    ivan,
    jenny,
    kevin,
    lily,
    max,
  ];

  static User byId(String id) {
    return all.firstWhere(
      (u) => u.id == id,
      orElse: () => me,
    );
  }
}
