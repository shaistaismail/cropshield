import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constant/app_color.dart';
import '../../core/services/chat_service.dart';
import '../../data/models/chat_message_model.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String farmerId;
  final String expertId;
  final String farmerName;
  final String expertName;
  final bool iAmExpert;

  /// Optional: samne wale user ki profile photo ka URL.
  /// Na ho to naam ke initials wala circular avatar dikhega.
  final String? otherPhotoUrl;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.farmerId,
    required this.expertId,
    required this.farmerName,
    required this.expertName,
    required this.iAmExpert,
    this.otherPhotoUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _service = ChatService();
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _markingSeen = false;
  bool _showScrollBtn = false;

  // Farmer-app theme colors
  static const _bgTop = Color(0xFFEAF3E4);
  static const _bgBottom = Color(0xFFDDEBD3);
  static const _myBubble = Color(0xFFD9F2C4);
  static const _myBubbleDark = Color(0xFFBFE3A4);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final show = _scroll.hasClients && _scroll.offset > 300;
      if (show != _showScrollBtn) setState(() => _showScrollBtn = show);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    try {
      await _service.sendMessage(
        chatId: widget.chatId,
        farmerId: widget.farmerId,
        expertId: widget.expertId,
        farmerName: widget.farmerName,
        expertName: widget.expertName,
        text: text,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade400,
          content: Text('Message send nahi hua: $e'),
        ),
      );
    }
  }

  void _markSeenIfNeeded(List<ChatMessageModel> msgs) {
    final hasUnseen = msgs.any((m) => m.senderId != _service.uid && !m.seen);
    if (!hasUnseen || _markingSeen) return;
    _markingSeen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service
          .markSeen(widget.chatId, _service.uid)
          .whenComplete(() => _markingSeen = false);
    });
  }

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('d MMM yyyy').format(d);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // ---------------- AppBar title ----------------
  Widget _buildTitle(String otherName) {
    Widget content({required bool online, required String status}) {
      return Row(
        children: [
          _Avatar(
            name: otherName,
            photoUrl: widget.otherPhotoUrl,
            radius: 20,
            isExpert: !widget.iAmExpert,
            showOnlineDot: !widget.iAmExpert,
            online: online,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: online ? Colors.greenAccent.shade100 : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Expert ko farmer ka presence nahi milta
    if (widget.iAmExpert) {
      return content(online: false, status: 'Farmer');
    }

    return StreamBuilder<Map<String, dynamic>>(
      stream: _service.expertPresence(widget.expertId),
      builder: (context, snap) {
        final online = snap.data?['isOnline'] == true;
        final last = snap.data?['lastSeen'] as DateTime?;
        final status = online
            ? 'Online'
            : (last != null
            ? 'Last seen ${DateFormat('hh:mm a').format(last)}'
            : 'Offline');
        return content(online: online, status: status);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherName = widget.iAmExpert ? widget.farmerName : widget.expertName;

    return Scaffold(
      backgroundColor: _bgTop,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 3,
        titleSpacing: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primary.withAlpha(215)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: AppColors.primary,
        title: _buildTitle(otherName),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_bgTop, _bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: CustomPaint(
          painter: _LeafPatternPainter(),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    StreamBuilder<List<ChatMessageModel>>(
                      stream: _service.messages(widget.chatId),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return Center(child: Text('Error: ${snap.error}'));
                        }
                        if (!snap.hasData) {
                          return Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primary),
                          );
                        }
                        final msgs = snap.data!; // newest pehle
                        if (msgs.isEmpty) {
                          return _EmptyState(
                              otherName: otherName,
                              iAmExpert: widget.iAmExpert);
                        }

                        _markSeenIfNeeded(msgs);

                        return ListView.builder(
                          controller: _scroll,
                          reverse: true,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          itemCount: msgs.length,
                          itemBuilder: (_, i) {
                            final m = msgs[i];
                            final isMe = m.senderId == _service.uid;

                            final showDate = i == msgs.length - 1 ||
                                !_sameDay(m.time, msgs[i + 1].time);

                            final sameAsOlder = i < msgs.length - 1 &&
                                msgs[i + 1].senderId == m.senderId;

                            return Column(
                              children: [
                                if (showDate)
                                  _DateChip(label: _dayLabel(m.time)),
                                _Bubble(
                                  text: m.text,
                                  time: DateFormat('hh:mm a').format(m.time),
                                  isMe: isMe,
                                  delivered: m.delivered,
                                  seen: m.seen,
                                  tightTop: sameAsOlder && !showDate,
                                  myColor: _myBubble,
                                  myColorDark: _myBubbleDark,
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),

                    // Scroll to latest button
                    Positioned(
                      right: 14,
                      bottom: 10,
                      child: AnimatedScale(
                        scale: _showScrollBtn ? 1 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Material(
                          color: Colors.white,
                          elevation: 3,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _scroll.animateTo(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.primary, size: 26),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ---- Message input ----
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x1A000000),
                                  blurRadius: 5,
                                  offset: Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Padding(
                                padding:
                                const EdgeInsets.only(left: 12, bottom: 12),
                                child: Icon(Icons.emoji_emotions_outlined,
                                    color: Colors.grey.shade500, size: 24),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _ctrl,
                                  minLines: 1,
                                  maxLines: 5,
                                  textCapitalization:
                                  TextCapitalization.sentences,
                                  style: const TextStyle(fontSize: 15.5),
                                  decoration: const InputDecoration(
                                    hintText: 'Type a message...',
                                    hintStyle: TextStyle(color: Colors.black38),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _ctrl,
                        builder: (_, value, __) {
                          final hasText = value.text.trim().isNotEmpty;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: hasText
                                  ? AppColors.primary
                                  : AppColors.primary.withAlpha(150),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 5,
                                    offset: Offset(0, 2)),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: hasText ? _send : null,
                                child: const Padding(
                                  padding: EdgeInsets.all(14),
                                  child: Icon(Icons.send_rounded,
                                      color: Colors.white, size: 22),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Circular avatar (photo ya initials) ----------
class _Avatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final double radius;
  final bool isExpert;
  final bool showOnlineDot;
  final bool online;

  const _Avatar({
    required this.name,
    required this.radius,
    required this.isExpert,
    this.photoUrl,
    this.showOnlineDot = false,
    this.online = false,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    if (list.length == 1) return list.first[0].toUpperCase();
    return (list.first[0] + list.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;

    final avatar = Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFCDE8C0),
        backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
        onBackgroundImageError: hasPhoto ? (_, __) {} : null,
        child: hasPhoto
            ? null
            : (name.trim().isEmpty
            ? Icon(isExpert ? Icons.medical_services : Icons.agriculture,
            color: AppColors.primary, size: radius)
            : Text(
          _initials,
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: radius * 0.8,
          ),
        )),
      ),
    );

    if (!showOnlineDot) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: online ? const Color(0xFF3DDC84) : Colors.grey,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------- Empty state ----------
class _EmptyState extends StatelessWidget {
  final String otherName;
  final bool iAmExpert;
  const _EmptyState({required this.otherName, required this.iAmExpert});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 36),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(220),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.eco_rounded,
                  size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(
              iAmExpert ? 'Farmer ka intezar hai' : 'Apna masla likhein',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              iAmExpert
                  ? '$otherName ka message aate hi yahan nazar aayega.'
                  : 'Apna issue likh kar bhejein, $otherName jald jawab denge.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Date chip ----------
class _DateChip extends StatelessWidget {
  final String label;
  const _DateChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(225),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
            fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ---------- Message bubble ----------
class _Bubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  final bool delivered;
  final bool seen;
  final bool tightTop;
  final Color myColor;
  final Color myColorDark;

  const _Bubble({
    required this.text,
    required this.time,
    required this.isMe,
    required this.delivered,
    required this.seen,
    required this.myColor,
    required this.myColorDark,
    this.tightTop = false,
  });

  @override
  Widget build(BuildContext context) {
    // Group ka pehla message => tail wala corner chhota
    final tail = !tightTop;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: tightTop ? 2 : 7,
          bottom: 1,
          left: isMe ? 56 : 0,
          right: isMe ? 0 : 56,
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 5),
        constraints:
        BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: isMe
              ? LinearGradient(
            colors: [myColor, myColorDark.withAlpha(235)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isMe ? null : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(!isMe && tail ? 4 : 16),
            topRight: Radius.circular(isMe && tail ? 4 : 16),
            bottomLeft: const Radius.circular(16),
            bottomRight: const Radius.circular(16),
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                text,
                style: const TextStyle(
                    fontSize: 15.5, height: 1.3, color: Color(0xFF1B1B1B)),
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(time,
                    style: const TextStyle(
                        fontSize: 10.5, color: Colors.black45)),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    delivered || seen ? Icons.done_all : Icons.done,
                    size: 16,
                    color: seen ? const Color(0xFF34B7F1) : Colors.black38,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Subtle farm / leaf pattern background (WhatsApp doodle jaisa) ----------
// NOTE: TextPainter / icon-font use nahi kiya, sirf Canvas shapes (web par bhi safe)
class _LeafPatternPainter extends CustomPainter {
  const _LeafPatternPainter();

  void _leaf(Canvas canvas, Paint paint, double scale) {
    canvas.scale(scale);
    final path = Path()
      ..moveTo(0, -14)
      ..quadraticBezierTo(12, -4, 0, 14)
      ..quadraticBezierTo(-12, -4, 0, -14)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawRect(const Rect.fromLTWH(-0.6, 12, 1.2, 7), paint); // stem
  }

  void _drop(Canvas canvas, Paint paint) {
    final tri = Path()
      ..moveTo(0, -12)
      ..lineTo(6.5, 1.5)
      ..lineTo(-6.5, 1.5)
      ..close();
    canvas.drawPath(tri, paint);
    canvas.drawCircle(const Offset(0, 4), 7, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2E7D32).withAlpha(20)
      ..style = PaintingStyle.fill;

    const step = 64.0;
    int row = 0;
    for (double y = 12; y < size.height; y += step) {
      int col = 0;
      for (double x = row.isEven ? 12 : 12 + step / 2;
      x < size.width;
      x += step) {
        canvas.save();
        canvas.translate(x + 14, y + 14);
        switch ((row + col) % 3) {
          case 0:
            canvas.rotate(-0.6);
            _leaf(canvas, paint, 1.0);
            break;
          case 1:
            _drop(canvas, paint);
            break;
          default:
            canvas.rotate(0.5);
            _leaf(canvas, paint, 0.75);
        }
        canvas.restore();
        col++;
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}