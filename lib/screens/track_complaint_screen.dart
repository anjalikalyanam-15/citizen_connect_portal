import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TrackComplaintScreen extends StatelessWidget {
  const TrackComplaintScreen({super.key});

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
  // BUILD
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final User? user =
        FirebaseAuth.instance.currentUser;

    // User login avvakapothe
    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Track Complaint",
          ),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            "Please login to track your complaints",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Track Complaint",
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("complaints")
            .where(
              "userId",
              isEqualTo: user.uid,
            )
            .snapshots(),

        builder: (context, snapshot) {
          // ==================================================
          // LOADING
          // ==================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ==================================================
          // ERROR
          // ==================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),

                child: Text(
                  "Error: ${snapshot.error}",
                  textAlign:
                      TextAlign.center,

                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }

          // ==================================================
          // NO COMPLAINTS
          // ==================================================

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No complaints found",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            );
          }

          final complaints =
              snapshot.data!.docs;

          // ==================================================
          // COMPLAINT LIST
          // ==================================================

          return ListView.builder(
            padding:
                const EdgeInsets.all(15),

            itemCount:
                complaints.length,

            itemBuilder:
                (context, index) {
              final data =
                  complaints[index].data()
                      as Map<String, dynamic>;

              // Status
              final String status =
                  data["status"]
                          ?.toString() ??
                      "Submitted";

              final Color statusColor =
                  getStatusColor(status);

              // Location
              final String location =
                  data["location"]
                          ?.toString() ??
                      "Location not available";

              return Card(
                elevation: 5,

                margin:
                    const EdgeInsets.only(
                  bottom: 15,
                ),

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
                          color:
                              Colors.red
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
                            color: Colors
                                .red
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
                        height: 12,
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
                              color:
                                  statusColor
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
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}