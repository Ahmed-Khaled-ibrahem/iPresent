import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F4F8),
      bottomNavigationBar: const _BottomNav(),
      body: Column(
        children: const [
          _HeaderSection(),
          Expanded(child: _ScheduleSection()),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// HEADER SECTION
////////////////////////////////////////////////////////////

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 55, 20, 35),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff5864D8), Color(0xff4C4FB2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("8:00",
                  style: TextStyle(
                      color: Colors.white, fontSize: 16)),
              Row(
                children: [
                  Icon(Icons.signal_cellular_alt,
                      color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Icon(Icons.wifi,
                      color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Icon(Icons.battery_full,
                      color: Colors.white, size: 18),
                ],
              )
            ],
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    "Dr. Reem Mohammed",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "RMohammed@pnu.edu.sa",
                    style:
                        TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                    child: Icon(
                        Icons.notifications_none,
                        color: Colors.white),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding:
                          const EdgeInsets.all(4),
                      decoration:
                          const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        "6",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(22),
              border:
                  Border.all(color: Colors.white38),
              color: Colors.white.withOpacity(.10),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor:
                      Colors.white24,
                  child: Icon(Icons.bluetooth,
                      color: Colors.white),
                ),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        "BLE Status",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight:
                                FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Auto-Attendance Active\n0.601 classroom",
                        style: TextStyle(
                            color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6),
                  decoration: BoxDecoration(
                    color:
                        const Color(0xffBDE7F5),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Connected",
                    style: TextStyle(
                        color:
                            Color(0xff1B7FA6),
                        fontSize: 12),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// SCHEDULE SECTION
////////////////////////////////////////////////////////////

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: 20),
      children: const [
        SizedBox(height: 20),
        Text(
          "Today’s Schedule",
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        _ClassCard(
          title: "CS201",
          time: "8:00AM - 9:50AM",
          room: "7W1\n0.601",
          highlighted: true,
          buttonText: "View live session",
        ),
        SizedBox(height: 20),
        _ClassCard(
          title: "IT484",
          time: "10:00AM - 11:50AM",
          room: "7W4\n0.407",
          highlighted: false,
          buttonText: "Change Status",
        ),
        SizedBox(height: 30),
      ],
    );
  }
}

////////////////////////////////////////////////////////////
/// CLASS CARD
////////////////////////////////////////////////////////////

class _ClassCard extends StatelessWidget {
  final String title;
  final String time;
  final String room;
  final bool highlighted;
  final String buttonText;

  const _ClassCard({
    required this.title,
    required this.time,
    required this.room,
    required this.highlighted,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted
            ? const Color(0xffF7F8FC)
            : Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: highlighted
            ? Border.all(
                color:
                    const Color(0xff9AA5FF))
            : null,
        boxShadow: [
          BoxShadow(
              color:
                  Colors.black.withOpacity(.05),
              blurRadius: 12)
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight:
                      FontWeight.bold)),
          const SizedBox(height: 10),
          Text("$time\n$room",
              style:
                  const TextStyle(color: Colors.grey)),
          const SizedBox(height: 15),
          Align(
            alignment:
                Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                if (buttonText ==
                    "View live session") {
                  Navigator.pushNamed(
                      context, '/live');
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10),
                decoration: BoxDecoration(
                  color:
                      const Color(0xffE7E9FB),
                  borderRadius:
                      BorderRadius.circular(
                          25),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                      color:
                          Color(0xff4C5BD4),
                      fontWeight:
                          FontWeight.w500),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// BOTTOM NAV
////////////////////////////////////////////////////////////

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
              vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(
                top: Radius.circular(25)),
      ),
      child: const Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceEvenly,
        children: [
          Icon(Icons.home,
              color: Color(0xff4C5BD4)),
          Icon(Icons.bar_chart,
              color: Colors.grey),
          Icon(Icons.chat_bubble_outline,
              color: Colors.grey),
          Icon(Icons.person_outline,
              color: Colors.grey),
        ],
      ),
    );
  }
}