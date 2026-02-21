import 'package:flutter/material.dart';


class LiveAttendanceScreen extends StatelessWidget {
  const LiveAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),

      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF4E5AE8),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),

      body: Column(
        children: [

          // 🔵 Top Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF4E5AE8),
                  Color(0xFF6A5AE0),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Icon(Icons.arrow_back, color: Colors.white),
                Text(
                  "Live Attendance",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Icon(Icons.refresh, color: Colors.white),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // 🔽 Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [

                // Class Card
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF4E5AE8)
                            .withOpacity(0.2)),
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
                              style: TextStyle(
                                  color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Search Box
                Container(
                  padding: const EdgeInsets.symmetric(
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
                ),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    "Last updated: 8:20:37 AM",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 20),

                // Students List
                _buildStudent(
                    name: "Sarah Ahmed",
                    id: "444234567",
                    status: "Present",
                    time: "08:01"),

                _buildStudent(
                    name: "Nora Ali",
                    id: "444234568",
                    status: "Present",
                    time: "08:02"),

                _buildStudent(
                    name: "Maha Abdullah",
                    id: "444234570",
                    status: "Present",
                    time: "08:04"),

                _buildStudent(
                    name: "Layan Khalid",
                    id: "444234572",
                    status: "Late",
                    time: "08:17"),

                _buildStudent(
                    name: "Joud Ibrahim",
                    id: "444234573",
                    status: "Late",
                    time: "08:20"),
              ],
            ),
          )
        ],
      ),
    );
  }

  static Widget _buildStudent({
    required String name,
    required String id,
    required String status,
    required String time,
  }) {
    final isPresent = status == "Present";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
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
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(id,
                  style:
                      const TextStyle(color: Colors.grey)),
            ],
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPresent
                      ? Colors.green.withOpacity(0.15)
                      : Colors.orange.withOpacity(0.2),
                  borderRadius:
                      BorderRadius.circular(12),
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
                      const TextStyle(color: Colors.grey))
            ],
          )
        ],
      ),
    );
  }
}