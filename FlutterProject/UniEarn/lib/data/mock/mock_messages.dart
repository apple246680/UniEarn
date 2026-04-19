import '../../models/message.dart';

class MockMessages {
  MockMessages._();

  static final DateTime _now = DateTime.now();
  static DateTime _minAgo(int m) => _now.subtract(Duration(minutes: m));

  static final List<Message> seed = [
    // t7: me(publisher) <-> u_5(hunter) — IN_PROGRESS
    Message(
      id: 'm_1',
      taskId: 't7',
      senderId: 'u_5',
      receiverId: 'u_me',
      content: '我已經接單了，請問滷味攤幾點關門？',
      type: MessageType.text,
      createdAt: _minAgo(14),
    ),
    Message(
      id: 'm_2',
      taskId: 't7',
      senderId: 'u_me',
      receiverId: 'u_5',
      content: '九點，謝謝你！',
      type: MessageType.text,
      createdAt: _minAgo(12),
    ),
    Message(
      id: 'm_3',
      taskId: 't7',
      senderId: 'u_5',
      receiverId: 'u_me',
      content: '好的，我大約 8:30 到女二舍。',
      type: MessageType.text,
      createdAt: _minAgo(10),
    ),

    // t8: u_6(publisher) <-> me(hunter) — IN_PROGRESS
    Message(
      id: 'm_4',
      taskId: 't8',
      senderId: 'u_6',
      receiverId: 'u_me',
      content: '檔案我傳到你信箱了，再麻煩你。',
      type: MessageType.text,
      createdAt: _minAgo(55),
    ),
    Message(
      id: 'm_5',
      taskId: 't8',
      senderId: 'u_me',
      receiverId: 'u_6',
      content: '收到，今晚前會處理完。',
      type: MessageType.text,
      createdAt: _minAgo(50),
    ),
    Message(
      id: 'm_6',
      taskId: 't8',
      senderId: 'u_6',
      receiverId: 'u_me',
      content: '辛苦了！期中很趕，非常感謝。',
      type: MessageType.text,
      createdAt: _minAgo(22),
    ),

    // Pre-accept inquiry on t3 from me to u_2
    Message(
      id: 'm_7',
      taskId: 't3',
      senderId: 'u_me',
      receiverId: 'u_2',
      content: '請問冰箱大約多重？',
      type: MessageType.text,
      createdAt: _minAgo(8),
    ),
  ];
}
