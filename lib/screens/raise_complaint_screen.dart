import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class RaiseComplaintScreen extends StatefulWidget {
  const RaiseComplaintScreen({super.key});

  @override
  State<RaiseComplaintScreen> createState() =>
      _RaiseComplaintScreenState();
}

class _RaiseComplaintScreenState
    extends State<RaiseComplaintScreen> {
  String? selectedCategory;

  XFile? selectedImage;

  // Address shown to user
  String location = "";

  // GPS coordinates
  double? latitude;
  double? longitude;

  bool isGettingLocation = false;

  final TextEditingController descriptionController =
      TextEditingController();

  final ImagePicker picker = ImagePicker();

  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final List<String> categories = [
    "Road Damage",
    "Street Light",
    "Water Supply",
    "Garbage",
    "Drainage",
    "Electricity",
    "Others",
  ];

  // ======================================================
  // PICK IMAGE
  // ======================================================

  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Unable to select image: $e",
          ),
        ),
      );
    }
  }

  // ======================================================
  // REVERSE GEOCODING
  // GPS COORDINATES -> ADDRESS
  // ======================================================

  Future<String> getAddressFromCoordinates(
    double lat,
    double lon,
  ) async {
    try {
      final Uri url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse"
        "?format=jsonv2"
        "&lat=$lat"
        "&lon=$lon"
        "&zoom=18"
        "&addressdetails=1",
      );

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "User-Agent":
              "CitizenConnectPortal/1.0",
        },
      );

      if (response.statusCode != 200) {
        return "Address unavailable";
      }

      final Map<String, dynamic> result =
          jsonDecode(response.body)
              as Map<String, dynamic>;

      final String? displayName =
          result["display_name"]?.toString();

      if (displayName != null &&
          displayName.trim().isNotEmpty) {
        return displayName.trim();
      }

      final dynamic addressData =
          result["address"];

      if (addressData is Map) {
        final List<String> parts = [];

        void addPart(dynamic value) {
          if (value != null) {
            final String text =
                value.toString().trim();

            if (text.isNotEmpty &&
                !parts.contains(text)) {
              parts.add(text);
            }
          }
        }

        addPart(addressData["house_number"]);
        addPart(addressData["road"]);
        addPart(addressData["neighbourhood"]);
        addPart(addressData["suburb"]);
        addPart(addressData["city"]);
        addPart(addressData["town"]);
        addPart(addressData["village"]);
        addPart(addressData["state"]);
        addPart(addressData["postcode"]);

        if (parts.isNotEmpty) {
          return parts.join(", ");
        }
      }

      return "Address not found";
    } catch (e) {
      return "Address unavailable";
    }
  }

  // ======================================================
  // GET CURRENT LOCATION
  // ======================================================

  Future<void> getLocation() async {
    if (isGettingLocation) return;

    setState(() {
      isGettingLocation = true;
      location = "Getting your location...";
    });

    try {
      // --------------------------------------------------
      // Check GPS service
      // --------------------------------------------------

      final bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;

        setState(() {
          location =
              "Please enable Location/GPS service";
          isGettingLocation = false;
        });

        return;
      }

      // --------------------------------------------------
      // Check permission
      // --------------------------------------------------

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission ==
          LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission ==
          LocationPermission.denied) {
        if (!mounted) return;

        setState(() {
          location =
              "Location permission denied";
          isGettingLocation = false;
        });

        return;
      }

      if (permission ==
          LocationPermission.deniedForever) {
        if (!mounted) return;

        setState(() {
          location =
              "Location permission blocked. "
              "Please allow location access in Chrome.";
          isGettingLocation = false;
        });

        return;
      }

      // --------------------------------------------------
      // Get GPS coordinates
      // --------------------------------------------------

      final Position position =
          await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      latitude = position.latitude;
      longitude = position.longitude;

      // --------------------------------------------------
      // Convert GPS -> Address
      // --------------------------------------------------

      final String address =
          await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        location = address;
        isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Current location added successfully",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        location =
            "Unable to get location";
        isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Location Error: $e",
          ),
        ),
      );
    }
  }

  // ======================================================
  // SUBMIT COMPLAINT
  // ======================================================

  Future<void> submitComplaint() async {
    final User? user =
        FirebaseAuth.instance.currentUser;

    // --------------------------------------------------
    // Check login
    // --------------------------------------------------

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please login before submitting a complaint",
          ),
        ),
      );

      return;
    }

    // --------------------------------------------------
    // Check category
    // --------------------------------------------------

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select a complaint category",
          ),
        ),
      );

      return;
    }

    // --------------------------------------------------
    // Check description
    // --------------------------------------------------

    if (descriptionController.text
        .trim()
        .isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please describe the problem",
          ),
        ),
      );

      return;
    }

    // --------------------------------------------------
    // Check location
    // --------------------------------------------------

    if (location.isEmpty ||
        latitude == null ||
        longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please add your current location",
          ),
        ),
      );

      return;
    }

    // --------------------------------------------------
    // Complaint ID
    // --------------------------------------------------

    final String complaintId =
        "CCP${DateTime.now().millisecondsSinceEpoch}";

    try {
      // ------------------------------------------------
      // Save complaint to Firestore
      // ------------------------------------------------

      await firestore
          .collection("complaints")
          .doc(complaintId)
          .set({
        // Complaint ID
        "complaintId": complaintId,

        // User UID
        "userId": user.uid,

        // User email
        "userEmail": user.email ?? "",

        // Category
        "category":
            selectedCategory,

        // Description
        "description":
            descriptionController.text.trim(),

        // Readable address
        "location": location,

        // GPS coordinates
        "latitude": latitude,

        "longitude": longitude,

        // Photo name
        "photoName":
            selectedImage != null
                ? selectedImage!.name
                : "No Photo",

        // Initial status
        "status": "Submitted",

        // Created time
        "createdAt":
            Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Complaint Submitted: $complaintId",
          ),
          backgroundColor: Colors.green,
        ),
      );

      // ------------------------------------------------
      // Clear form
      // ------------------------------------------------

      setState(() {
        selectedCategory = null;
        selectedImage = null;
        location = "";
        latitude = null;
        longitude = null;
      });

      descriptionController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Failed to submit complaint: $e",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ======================================================
  // DISPOSE
  // ======================================================

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  // ======================================================
  // UI
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Raise Complaint",
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(20),

        child: Column(
          children: [
            // ==================================================
            // ICON
            // ==================================================

            const Icon(
              Icons.report_problem,
              size: 80,
              color: Colors.red,
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // CATEGORY
            // ==================================================

            DropdownButtonFormField<String>(
              value: selectedCategory,

              decoration:
                  const InputDecoration(
                labelText:
                    "Select Problem Category",
                border:
                    OutlineInputBorder(),
              ),

              items:
                  categories.map((item) {
                return DropdownMenuItem<
                    String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedCategory =
                      value;
                });
              },
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // DESCRIPTION
            // ==================================================

            TextField(
              controller:
                  descriptionController,

              maxLines: 5,

              decoration:
                  const InputDecoration(
                labelText:
                    "Describe Problem",
                hintText:
                    "Enter your complaint details",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // IMAGE
            // ==================================================

            SizedBox(
              width: double.infinity,

              child:
                  ElevatedButton.icon(
                onPressed: pickImage,

                icon: const Icon(
                  Icons.image,
                ),

                label: const Text(
                  "Upload Photo",
                ),
              ),
            ),

            if (selectedImage != null)
              Container(
                width:
                    double.infinity,

                margin:
                    const EdgeInsets.only(
                  top: 8,
                ),

                padding:
                    const EdgeInsets.all(
                  10,
                ),

                decoration:
                    BoxDecoration(
                  color: Colors.grey
                      .withOpacity(0.1),

                  borderRadius:
                      BorderRadius.circular(
                    8,
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.image,
                      color: Colors.green,
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    Expanded(
                      child: Text(
                        "Selected: "
                        "${selectedImage!.name}",
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(
              height: 20,
            ),

            // ==================================================
            // LOCATION BUTTON
            // ==================================================

            SizedBox(
              width: double.infinity,

              child:
                  ElevatedButton.icon(
                onPressed:
                    isGettingLocation
                        ? null
                        : getLocation,

                icon: isGettingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.location_on,
                      ),

                label: Text(
                  isGettingLocation
                      ? "Getting Location..."
                      : "Add Current Location",
                ),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // LOCATION DISPLAY
            // ==================================================

            if (location.isNotEmpty)
              Container(
                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(
                  14,
                ),

                decoration:
                    BoxDecoration(
                  color: Colors.red
                      .withOpacity(0.05),

                  borderRadius:
                      BorderRadius.circular(
                    10,
                  ),

                  border:
                      Border.all(
                    color: Colors.red
                        .withOpacity(0.3),
                  ),
                ),

                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 25,
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          const Text(
                            "Current Location",
                            style:
                                TextStyle(
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(
                            height: 5,
                          ),

                          Text(
                            location,
                            style:
                                const TextStyle(
                              fontSize: 15,
                            ),
                          ),

                          // Show coordinates
                          // for reference
                          if (latitude !=
                                  null &&
                              longitude !=
                                  null)
                            Padding(
                              padding:
                                  const EdgeInsets
                                      .only(
                                top: 6,
                              ),

                              child: Text(
                                "GPS: "
                                "${latitude!.toStringAsFixed(6)}, "
                                "${longitude!.toStringAsFixed(6)}",

                                style:
                                    const TextStyle(
                                  fontSize: 12,
                                  color:
                                      Colors.grey,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(
              height: 25,
            ),

            // ==================================================
            // SUBMIT
            // ==================================================

            SizedBox(
              width:
                  double.infinity,

              height: 50,

              child:
                  ElevatedButton(
                onPressed:
                    submitComplaint,

                child:
                    const Text(
                  "Submit Complaint",

                  style:
                      TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}