import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'admin_login_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // ======================================================
  // STATUS COLOR
  // ======================================================

  Color getStatusColor(String status) {
    switch (status) {
      case "Submitted":
        return Colors.orange;

      case "In Progress":
        return Colors.blue;

      case "Resolved":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  // ======================================================
  // ADMIN DASHBOARD
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,

        // ==================================================
        // LOGOUT BUTTON
        // ==================================================

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AdminLoginScreen(),
                  ),
                );
              }
            },
          ),
        ],
      ),

      // ==================================================
      // COMPLAINTS COUNT
      // ==================================================

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("complaints")
            .snapshots(),

        builder: (context, complaintSnapshot) {
          if (complaintSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (complaintSnapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${complaintSnapshot.error}",
              ),
            );
          }

          final complaints =
              complaintSnapshot.data?.docs ?? [];

          int submitted = 0;
          int inProgress = 0;
          int resolved = 0;

          // Count statuses
          for (final doc in complaints) {
            final data =
                doc.data() as Map<String, dynamic>;

            final status =
                data["status"]?.toString() ??
                    "Submitted";

            if (status == "Submitted") {
              submitted++;
            } else if (status == "In Progress") {
              inProgress++;
            } else if (status == "Resolved") {
              resolved++;
            }
          }

          // ==================================================
          // FEEDBACK COUNT
          // ==================================================

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("feedbacks")
                .snapshots(),

            builder: (context, feedbackSnapshot) {
              final feedbackCount =
                  feedbackSnapshot.data?.docs.length ?? 0;

              return Column(
                children: [
                  // ==================================================
                  // SUMMARY CARDS
                  // ==================================================

                  Padding(
                    padding:
                        const EdgeInsets.all(12),

                    child: Column(
                      children: [
                        // Total + Submitted
                        Row(
                          children: [
                            Expanded(
                              child: _summaryCard(
                                icon: Icons.report,
                                title:
                                    "Total Complaints",
                                count:
                                    complaints.length,
                                color:
                                    Colors.deepPurple,
                              ),
                            ),

                            const SizedBox(
                              width: 10,
                            ),

                            Expanded(
                              child: _summaryCard(
                                icon:
                                    Icons.pending_actions,
                                title: "Submitted",
                                count: submitted,
                                color:
                                    Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        // In Progress + Resolved
                        Row(
                          children: [
                            Expanded(
                              child: _summaryCard(
                                icon: Icons.sync,
                                title: "In Progress",
                                count: inProgress,
                                color:
                                    Colors.blue,
                              ),
                            ),

                            const SizedBox(
                              width: 10,
                            ),

                            Expanded(
                              child: _summaryCard(
                                icon:
                                    Icons.check_circle,
                                title: "Resolved",
                                count: resolved,
                                color:
                                    Colors.green,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        // Total Feedbacks
                        _summaryCard(
                          icon: Icons.star,
                          title:
                              "Total Feedbacks",
                          count: feedbackCount,
                          color:
                              Colors.amber.shade700,
                        ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // COMPLAINTS + FEEDBACKS TABS
                  // ==================================================

                  const TabBarSection(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ======================================================
  // SUMMARY CARD
  // ======================================================

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius:
            BorderRadius.circular(15),

        border: Border.all(
          color:
              color.withOpacity(0.5),
        ),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  "$count",

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight:
                        FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TAB SECTION
// ======================================================

class TabBarSection extends StatelessWidget {
  const TabBarSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DefaultTabController(
        length: 2,

        child: Column(
          children: [
            const TabBar(
              labelColor: Colors.red,
              unselectedLabelColor:
                  Colors.grey,

              tabs: [
                Tab(
                  icon:
                      Icon(Icons.report),
                  text: "Complaints",
                ),

                Tab(
                  icon:
                      Icon(Icons.star),
                  text: "Feedbacks",
                ),
              ],
            ),

            Expanded(
              child: TabBarView(
                children: [
                  const ComplaintsTab(),
                  const FeedbacksTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// COMPLAINTS TAB
// ======================================================

class ComplaintsTab extends StatelessWidget {
  const ComplaintsTab({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "Submitted":
        return Colors.orange;

      case "In Progress":
        return Colors.blue;

      case "Resolved":
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("complaints")
          .orderBy(
            "createdAt",
            descending: true,
          )
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Text(
                "Error: ${snapshot.error}",
                textAlign:
                    TextAlign.center,
              ),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No Complaints Found",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          );
        }

        final complaints =
            snapshot.data!.docs;

        return ListView.builder(
          itemCount:
              complaints.length,

          itemBuilder:
              (context, index) {
            final doc =
                complaints[index];

            final data =
                doc.data()
                    as Map<String, dynamic>;

            final status =
                data["status"]
                        ?.toString() ??
                    "Submitted";

            final statusColor =
                getStatusColor(status);

            final location =
                data["location"]
                        ?.toString() ??
                    "Location not available";

            return Card(
              margin:
                  const EdgeInsets.all(10),

              elevation: 5,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),

              child: Padding(
                padding:
                    const EdgeInsets.all(15),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    // ==================================================
                    // COMPLAINT ID
                    // ==================================================

                    Text(
                      "Complaint ID: "
                      "${data["complaintId"] ?? "N/A"}",

                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ==================================================
                    // CATEGORY
                    // ==================================================

                    Text(
                      "Category: "
                      "${data["category"] ?? "N/A"}",
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    // ==================================================
                    // DESCRIPTION
                    // ==================================================

                    Text(
                      "Description: "
                      "${data["description"] ?? "N/A"}",
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ==================================================
                    // LOCATION
                    // ==================================================

                    Container(
                      width:
                          double.infinity,

                      padding:
                          const EdgeInsets
                              .all(12),

                      decoration:
                          BoxDecoration(
                        color: Colors.red
                            .withOpacity(
                          0.05,
                        ),

                        borderRadius:
                            BorderRadius
                                .circular(
                          10,
                        ),

                        border:
                            Border.all(
                          color: Colors.red
                              .withOpacity(
                            0.3,
                          ),
                        ),
                      ),

                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          const Icon(
                            Icons
                                .location_on,
                            color:
                                Colors.red,
                            size: 24,
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [
                                const Text(
                                  "Location",
                                  style:
                                      TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(
                                  location,
                                  style:
                                      const TextStyle(
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ==================================================
                    // PHOTO
                    // ==================================================

                    Text(
                      "Photo: "
                      "${data["photoName"] ?? "No Photo"}",
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    // ==================================================
                    // STATUS
                    // ==================================================

                    Row(
                      children: [
                        const Text(
                          "Status: ",

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        Container(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          decoration:
                              BoxDecoration(
                            color: statusColor
                                .withOpacity(
                              0.15,
                            ),

                            borderRadius:
                                BorderRadius
                                    .circular(
                              20,
                            ),

                            border:
                                Border.all(
                              color:
                                  statusColor,
                            ),
                          ),

                          child: Text(
                            status,

                            style:
                                TextStyle(
                              color:
                                  statusColor,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // CHANGE STATUS
                    // ==================================================

                    DropdownButtonFormField<
                        String>(
                      value: [
                        "Submitted",
                        "In Progress",
                        "Resolved",
                      ].contains(status)
                          ? status
                          : "Submitted",

                      decoration:
                          InputDecoration(
                        labelText:
                            "Change Status",

                        border:
                            const OutlineInputBorder(),

                        prefixIcon:
                            Icon(
                          Icons.sync,
                          color:
                              statusColor,
                        ),
                      ),

                      items: const [
                        DropdownMenuItem(
                          value:
                              "Submitted",
                          child: Text(
                            "Submitted",
                            style:
                                TextStyle(
                              color:
                                  Colors
                                      .orange,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                              "In Progress",
                          child: Text(
                            "In Progress",
                            style:
                                TextStyle(
                              color:
                                  Colors.blue,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                              "Resolved",
                          child: Text(
                            "Resolved",
                            style:
                                TextStyle(
                              color:
                                  Colors.green,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                      ],

                      onChanged:
                          (value) async {
                        if (value ==
                            null) {
                          return;
                        }

                        try {
                          await FirebaseFirestore
                              .instance
                              .collection(
                                  "complaints")
                              .doc(doc.id)
                              .update({
                            "status":
                                value,
                          });

                          if (context
                              .mounted) {
                            ScaffoldMessenger
                                .of(
                              context,
                            ).showSnackBar(
                              SnackBar(
                                content:
                                    Text(
                                  "Status updated to "
                                  "$value",
                                ),
                                backgroundColor:
                                    getStatusColor(
                                  value,
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context
                              .mounted) {
                            ScaffoldMessenger
                                .of(
                              context,
                            ).showSnackBar(
                              SnackBar(
                                content:
                                    Text(
                                  "Failed to update "
                                  "status: $e",
                                ),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ======================================================
// FEEDBACKS TAB
// ======================================================

class FeedbacksTab extends StatelessWidget {
  const FeedbacksTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("feedbacks")
          .orderBy(
            "createdAt",
            descending: true,
          )
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
                CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Text(
                "Error: ${snapshot.error}",
                textAlign:
                    TextAlign.center,
              ),
            ),
          );
        }

        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No Feedbacks Found",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          );
        }

        final feedbacks =
            snapshot.data!.docs;

        return ListView.builder(
          itemCount:
              feedbacks.length,

          itemBuilder:
              (context, index) {
            final doc =
                feedbacks[index];

            final data =
                doc.data()
                    as Map<String, dynamic>;

            final rating =
                (data["rating"] ?? 0)
                    as int;

            final feedback =
                data["feedback"]
                        ?.toString() ??
                    "No feedback";

            final Timestamp? timestamp =
                data["createdAt"]
                    as Timestamp?;

            String dateText =
                "Date not available";

            if (timestamp != null) {
              final date =
                  timestamp.toDate();

              dateText =
                  "${date.day.toString().padLeft(2, '0')}/"
                  "${date.month.toString().padLeft(2, '0')}/"
                  "${date.year} "
                  "${date.hour.toString().padLeft(2, '0')}:"
                  "${date.minute.toString().padLeft(2, '0')}";
            }

            return Card(
              margin:
                  const EdgeInsets.all(10),

              elevation: 5,

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),

              child: Padding(
                padding:
                    const EdgeInsets.all(15),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    // ==================================================
                    // USER FEEDBACK
                    // ==================================================

                    const Row(
                      children: [
                        Icon(
                          Icons.feedback,
                          color: Colors.red,
                        ),

                        SizedBox(
                          width: 8,
                        ),

                        Text(
                          "User Feedback",

                          style:
                              TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // RATING
                    // ==================================================

                    Row(
                      children: [
                        const Text(
                          "Rating: ",

                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        ...List.generate(
                          5,
                          (starIndex) {
                            return Icon(
                              starIndex <
                                      rating
                                  ? Icons.star
                                  : Icons
                                      .star_border,

                              color:
                                  Colors.amber,

                              size: 25,
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // FEEDBACK
                    // ==================================================

                    const Text(
                      "Feedback:",

                      style:
                          TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      feedback,

                      style:
                          const TextStyle(
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ==================================================
                    // DATE
                    // ==================================================

                    Row(
                      children: [
                        const Icon(
                          Icons
                              .calendar_today,
                          size: 18,
                          color:
                              Colors.grey,
                        ),

                        const SizedBox(
                          width: 6,
                        ),

                        Text(
                          dateText,

                          style:
                              const TextStyle(
                            color:
                                Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}