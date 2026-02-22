import 'package:flutter/material.dart';

class LiveAttendanceScreen extends StatelessWidget {
  const LiveAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      bottomNavigationBar: const _BottomNav(),
      body: Column(
        children: const [
          _Header(),
          Expanded(child: _Body()),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// HEADER
////////////////////////////////////////////////////////////

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 55, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4E5AE8), Color(0xFF6A5AE0)],
        ),
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back,
                color: Colors.white),
          ),
          const Text(
            "Live Attendance",
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const Icon(Icons.refresh,
              color: Colors.white),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// BODY
////////////////////////////////////////////////////////////

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: 20),
      children: const [
        SizedBox(height: 20),
        _ClassInfoCard(),
        SizedBox(height: 20),
        _SearchBox(),
        SizedBox(height: 10),
        Center(
          child: Text(
            "Last updated: 8:20:37 AM",
            style: TextStyle(color: Colors.grey),
          ),
        ),
        SizedBox(height: 20),
        _StudentTile(
            name: "Sarah Ahmed",
            id: "444234567",
            status: "Present",
            time: "08:01"),
        _StudentTile(
            name: "Nora Ali",
            id: "444234568",
            status: "Present",
            time: "08:02"),
        _StudentTile(
            name: "Maha Abdullah",
            id: "444234570",
            status: "Present",
            time: "08:04"),
        _StudentTile(
            name: "Layan Khalid",
            id: "444234572",
            status: "Late",
            time: "08:17"),
        _StudentTile(
            name: "Joud Ibrahim",
            id: "444234573",
            status: "Late",
            time: "08:20"),
        SizedBox(height: 30),
      ],
    );
  }
}

////////////////////////////////////////////////////////////
/// CLASS INFO CARD
////////////////////////////////////////////////////////////

class _ClassInfoCard extends StatelessWidget {
  const _ClassInfoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
            color:
                const Color(0xFF4E5AE8)
                    .withOpacity(.2)),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: const [
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                "CS201",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                "Nov 1, 2025\n08:00 - 09:50",
                style:
                    TextStyle(color: Colors.grey),
              ),
            ],
          ),
          Column(
            children: [
              Text("7W1",
                  style: TextStyle(
                      fontWeight:
                          FontWeight.bold)),
              Text("0.601",
                  style:
                      TextStyle(color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// SEARCH BOX
////////////////////////////////////////////////////////////

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(15),
      ),
      child: const TextField(
        decoration: InputDecoration(
          icon: Icon(Icons.search),
          hintText:
              "Search by name or ID...",
          border: InputBorder.none,
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// STUDENT TILE
////////////////////////////////////////////////////////////

class _StudentTile extends StatelessWidget {
  final String name;
  final String id;
  final String status;
  final String time;

  const _StudentTile({
    required this.name,
    required this.id,
    required this.status,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final isPresent = status == "Present";

    return Container(
      margin:
          const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color:
                  Colors.black.withOpacity(.04),
              blurRadius: 8)
        ],
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontWeight:
                          FontWeight.bold)),
              const SizedBox(height: 4),
              Text(id,
                  style:
                      const TextStyle(
                          color:
                              Colors.grey)),
            ],
          ),
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets
                        .symmetric(
                            horizontal:
                                10,
                            vertical:
                                4),
                decoration: BoxDecoration(
                  color: isPresent
                      ? Colors.green
                          .withOpacity(.15)
                      : Colors.orange
                          .withOpacity(.2),
                  borderRadius:
                      BorderRadius
                          .circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                      color: isPresent
                          ? Colors.green
                          : Colors.orange,
                      fontSize: 12),
                ),
              ),
              const SizedBox(height: 5),
              Text(time,
                  style:
                      const TextStyle(
                          color:
                              Colors.grey))
            ],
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
                top:
                    Radius.circular(
                        25)),
      ),
      child: const Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceEvenly,
        children: [
          Icon(Icons.home,
              color:
                  Color(0xff4C5BD4)),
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