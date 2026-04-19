enum Grade { freshman, sophomore, junior, senior, graduate, other }

extension GradeLabel on Grade {
  String get label => switch (this) {
    Grade.freshman => '大一',
    Grade.sophomore => '大二',
    Grade.junior => '大三',
    Grade.senior => '大四',
    Grade.graduate => '研究所',
    Grade.other => '其他',
  };
}

enum Gender { male, female, other, preferNotToSay }

extension GenderLabel on Gender {
  String get label => switch (this) {
    Gender.male => '男',
    Gender.female => '女',
    Gender.other => '其他',
    Gender.preferNotToSay => '不透露',
  };
}

enum VerificationStatus { notSubmitted, pending, approved, rejected }

extension VerificationStatusLabel on VerificationStatus {
  String get label => switch (this) {
    VerificationStatus.notSubmitted => '未上傳',
    VerificationStatus.pending => '審核中',
    VerificationStatus.approved => '已通過',
    VerificationStatus.rejected => '未通過',
  };
}

class User {
  final String id;
  final String username;
  final String displayName;
  final String? realName;
  final String phone;
  final String email;
  final String? avatarUrl;
  final String university;
  final String? department;
  final Grade? grade;
  final String? bio;
  final Gender? gender;
  final double walletBalance;
  final double rating;
  final int ratingCount;
  final int completedCount;
  final int publishedCount;
  final double totalEarned;
  final bool phoneVerified;
  final bool emailVerified;
  final VerificationStatus verificationStatus;
  final String? studentIdUrl;
  final DateTime? studentIdSubmittedAt;
  final String? verificationNote;

  const User({
    required this.id,
    required this.username,
    required this.displayName,
    required this.phone,
    required this.email,
    required this.university,
    this.realName,
    this.avatarUrl,
    this.department,
    this.grade,
    this.bio,
    this.gender,
    this.walletBalance = 50,
    this.rating = 0,
    this.ratingCount = 0,
    this.completedCount = 0,
    this.publishedCount = 0,
    this.totalEarned = 0,
    this.phoneVerified = true,
    this.emailVerified = true,
    this.verificationStatus = VerificationStatus.approved,
    this.studentIdUrl,
    this.studentIdSubmittedAt,
    this.verificationNote,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'realName': realName,
        'phone': phone,
        'email': email,
        'avatarUrl': avatarUrl,
        'university': university,
        'department': department,
        'grade': grade?.name,
        'gender': gender?.name,
        'bio': bio,
        'walletBalance': walletBalance,
        'rating': rating,
        'ratingCount': ratingCount,
        'completedCount': completedCount,
        'publishedCount': publishedCount,
        'totalEarned': totalEarned,
        'phoneVerified': phoneVerified,
        'emailVerified': emailVerified,
        'verificationStatus': verificationStatus.name,
        'studentIdUrl': studentIdUrl,
        'studentIdSubmittedAt': studentIdSubmittedAt?.toIso8601String(),
        'verificationNote': verificationNote,
      };

  factory User.fromJson(Map<String, dynamic> j) {
    return User(
      id: j['id'] as String,
      username: j['username'] as String,
      displayName: j['displayName'] as String,
      realName: j['realName'] as String?,
      phone: j['phone'] as String,
      email: j['email'] as String,
      avatarUrl: j['avatarUrl'] as String?,
      university: j['university'] as String,
      department: j['department'] as String?,
      grade: (j['grade'] as String?) == null
          ? null
          : Grade.values.byName(j['grade'] as String),
      gender: (j['gender'] as String?) == null
          ? null
          : Gender.values.byName(j['gender'] as String),
      bio: j['bio'] as String?,
      walletBalance: (j['walletBalance'] as num).toDouble(),
      rating: (j['rating'] as num).toDouble(),
      ratingCount: j['ratingCount'] as int,
      completedCount: j['completedCount'] as int,
      publishedCount: j['publishedCount'] as int,
      totalEarned: (j['totalEarned'] as num).toDouble(),
      phoneVerified: j['phoneVerified'] as bool,
      emailVerified: j['emailVerified'] as bool,
      verificationStatus:
          VerificationStatus.values.byName(j['verificationStatus'] as String),
      studentIdUrl: j['studentIdUrl'] as String?,
      studentIdSubmittedAt: (j['studentIdSubmittedAt'] as String?) == null
          ? null
          : DateTime.parse(j['studentIdSubmittedAt'] as String),
      verificationNote: j['verificationNote'] as String?,
    );
  }

  User copyWith({
    String? displayName,
    String? realName,
    String? avatarUrl,
    String? department,
    Grade? grade,
    String? bio,
    Gender? gender,
    double? walletBalance,
    double? rating,
    int? ratingCount,
    int? completedCount,
    int? publishedCount,
    double? totalEarned,
    bool? phoneVerified,
    bool? emailVerified,
    VerificationStatus? verificationStatus,
    String? studentIdUrl,
    DateTime? studentIdSubmittedAt,
    String? verificationNote,
    bool clearVerificationNote = false,
    bool clearAvatarUrl = false,
  }) {
    return User(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      realName: realName ?? this.realName,
      phone: phone,
      email: email,
      university: university,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      department: department ?? this.department,
      grade: grade ?? this.grade,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      walletBalance: walletBalance ?? this.walletBalance,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      completedCount: completedCount ?? this.completedCount,
      publishedCount: publishedCount ?? this.publishedCount,
      totalEarned: totalEarned ?? this.totalEarned,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      studentIdUrl: studentIdUrl ?? this.studentIdUrl,
      studentIdSubmittedAt: studentIdSubmittedAt ?? this.studentIdSubmittedAt,
      verificationNote: clearVerificationNote
          ? null
          : (verificationNote ?? this.verificationNote),
    );
  }
}
