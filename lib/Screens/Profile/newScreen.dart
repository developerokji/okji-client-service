import 'package:flutter/material.dart';
import 'Widgets/summary_item.dart';
import 'Widgets/dashboard_card.dart';
import 'Widgets/quick_action.dart';

class NewScreen extends StatelessWidget {
  const NewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FC),
      floatingActionButton: SizedBox(
        height: 56,
        child: FloatingActionButton.extended(
          backgroundColor: const Color(0xff2F6BFF),
          onPressed: () {},
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            "Add Lead",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Blue Header Background
            Container(
              height: 330,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff1676F3), Color(0xff29B4F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
            ),

            // Content
            SafeArea(
              child: Column(
                children: [
                  // --- HEADER INFO ---
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Good morning",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Rohan Kapoor",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Vipraa Realty · 9 tasks today",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // Bell Icon
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Icon(
                                    Icons.notifications_none,
                                    color: Colors.white,
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.orangeAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Avatar
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xffFFB74D), // Orange-ish yellow
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                "RK",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // --- SUMMARY BOX ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Row(
                        children: [
                          const Expanded(
                            child: SummaryItem(
                              title: "TODAY",
                              value: "9",
                              subtitle: "Follow-ups",
                            ),
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const Expanded(
                            child: SummaryItem(
                              title: "OVERDUE",
                              value: "3",
                              subtitle: "Missed",
                            ),
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const Expanded(
                            child: SummaryItem(
                              title: "WON",
                              value: "₹1.2L",
                              subtitle: "This week",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // --- CARDS GRID ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.95,
                      children: const [
                        DashboardCard(
                          icon: Icons.people_outline,
                          iconBgColor: Color(0xffEDF2FF),
                          iconColor: Color(0xff4D78FF),
                          value: "248",
                          title: "Total Leads",
                          badge: "+12",
                        ),
                        DashboardCard(
                          icon: Icons.person_add_alt_1_outlined,
                          iconBgColor: Color(0xffE6F8F5),
                          iconColor: Color(0xff00BFA5),
                          value: "14",
                          title: "New Today",
                          badge: "+5",
                        ),
                        DashboardCard(
                          icon: Icons.edit_calendar_outlined,
                          iconBgColor: Color(0xffFEF4E6),
                          iconColor: Color(0xffF29C38),
                          value: "9",
                          title: "Today's F/U",
                          badge: "3 done",
                        ),
                        DashboardCard(
                          icon: Icons.error_outline,
                          iconBgColor: Color(0xffFDEAEA),
                          iconColor: Color(0xffF26D6D),
                          value: "3",
                          title: "Overdue",
                          badge: "action",
                        ),
                        DashboardCard(
                          icon: Icons.emoji_events_outlined,
                          iconBgColor: Color(0xffE8F8EA),
                          iconColor: Color(0xff4CAF50),
                          value: "37",
                          title: "Converted",
                          badge: "+4",
                        ),
                        DashboardCard(
                          icon: Icons.currency_rupee,
                          iconBgColor: Color(0xffFEF4E6),
                          iconColor: Color(0xffF29C38),
                          value: "₹8.4L",
                          title: "Revenue",
                          badge: "Jul",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- QUICK ACTIONS ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Quick actions",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            QuickAction(
                              icon: Icons.person_outline,
                              title: "Add Lead",
                              bgColor: Color(0xffEDF2FF),
                              iconColor: Color(0xff4D78FF),
                            ),
                            QuickAction(
                              icon: Icons.calendar_today_outlined,
                              title: "Follow-up",
                              bgColor: Color(0xffE6F8F5),
                              iconColor: Color(0xff00BFA5),
                            ),
                            QuickAction(
                              icon: Icons.chat_bubble_outline,
                              title: "WhatsApp",
                              bgColor: Color(0xffE8F8EA),
                              iconColor: Color(0xff4CAF50),
                            ),
                            QuickAction(
                              icon: Icons.call_outlined,
                              title: "Call",
                              bgColor: Color(0xffFEF4E6),
                              iconColor: Color(0xffF29C38),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    height: 80,
                  ), // Padding for FloatingActionButton
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
