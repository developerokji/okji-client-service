import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/AddressModel.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:okji/Screens/Address/EditAddress/editAddressBloc.dart';
import 'package:okji/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:page_transition/page_transition.dart';

class EditAddress extends StatefulWidget {
  AddressModel addressModel;

  EditAddress({super.key, required this.addressModel});

  @override
  State<EditAddress> createState() => _EditAddressState();
}

class _EditAddressState extends State<EditAddress> {
  String? selectedState;
  String? selectedCity;

  Marker? marker;

  String city = "";
  String state = "";
  String pincode = "";

  String selectedAddress = "";

  String selectedAddressType = "home";

  GoogleMapController? mapController;
  final TextEditingController searchController = TextEditingController();

  TextEditingController nameController = TextEditingController();
  TextEditingController homeController = TextEditingController();
  TextEditingController landmarkController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  LatLng currentPosition = const LatLng(0, 0);

  double latitude = 0.0;
  double longitude = 0.0;

  Future<void> getAddressFromLatLng(LatLng position) async {
    List<Placemark> placeMarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    Placemark place = placeMarks.first;

    setState(() {
      selectedAddress = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
        place.postalCode,
      ].where((e) => e != null && e!.isNotEmpty).join(", ");

      print(selectedAddress);

      city = place.locality ?? "";
      state = place.administrativeArea ?? "";
      pincode = place.postalCode ?? "";
    });
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // CHECK GPS
    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    // GPS OFF
    if (!serviceEnabled) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: const Text("Location Disabled"),

            content: const Text("Please enable location service to continue."),

            actions: [
              // CANCEL BUTTON
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },

                child: const Text("Cancel"),
              ),

              // ENABLE BUTTON
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);

                  await Geolocator.openLocationSettings();

                  // RECHECK AFTER SETTINGS
                  getCurrentLocation();
                },

                child: const Text("Enable"),
              ),
            ],
          );
        },
      );

      return;
    }

    // CHECK PERMISSION
    permission = await Geolocator.checkPermission();

    // ASK PERMISSION
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission denied")),
        );

        return;
      }
    }

    // PERMANENTLY DENIED
    if (permission == LocationPermission.deniedForever) {
      await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Permission Required"),

            content: const Text(
              "Please allow location permission from app settings.",
            ),

            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);

                  await Geolocator.openAppSettings();
                },

                child: const Text("Open Settings"),
              ),
            ],
          );
        },
      );

      return;
    }

    // GET CURRENT LOCATION
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LatLng userLocation = LatLng(position.latitude, position.longitude);

    setState(() {
      currentPosition = userLocation;

      // ✅ STORE LAT LNG
      latitude = position.latitude;
      longitude = position.longitude;

      marker = Marker(
        markerId: const MarkerId("selected"),
        position: userLocation,
      );
    });

    // MOVE CAMERA
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: userLocation, zoom: 15),
      ),
    );

    // GET ADDRESS
    await getAddressFromLatLng(userLocation);
  }

  void updateMarker(LatLng position) async {
    setState(() {
      currentPosition = position;

      // ✅ STORE LATITUDE
      latitude = position.latitude;

      // ✅ STORE LONGITUDE
      longitude = position.longitude;

      marker = Marker(markerId: const MarkerId("selected"), position: position);
    });

    print("LATITUDE: $latitude");
    print("LONGITUDE: $longitude");

    mapController?.animateCamera(CameraUpdate.newLatLng(position));

    await getAddressFromLatLng(position);
  }

  @override
  void initState() {
    super.initState();

    print("${widget.addressModel.id}");

    nameController.text = widget.addressModel.secondaryName ?? '';
    homeController.text = widget.addressModel.houseFlat ?? '';
    landmarkController.text = widget.addressModel.landmark ?? '';
    addressController.text = widget.addressModel.address ?? '';

    state = widget.addressModel.state ?? '';
    city = widget.addressModel.city ?? '';
    pincode = widget.addressModel.pincode ?? '';

    latitude = double.tryParse(widget.addressModel.latitude.toString()) ?? 0.0;
    longitude =
        double.tryParse(widget.addressModel.longitude.toString()) ?? 0.0;

    selectedAddressType = ((widget.addressModel.tag)!.isNotEmpty
        ? widget.addressModel.tag
        : "home")!;

    isDefaultAddress = widget.addressModel.isDefault == true;

    selectedAddress =
        "${widget.addressModel.address}, ${widget.addressModel.city}, ${widget.addressModel.state}, ${widget.addressModel.pincode}";

    currentPosition = LatLng(latitude, longitude);

    marker = Marker(
      markerId: const MarkerId("selected"),
      position: currentPosition,
    );
  }

  String stateError = '';
  String cityError = '';
  String addressError = '';
  String pincodeError = '';

  bool isDefaultAddress = false;

  bool isLoading = false;
  EditAddressBloc addressBloc = EditAddressBloc();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => addressBloc,
      child: BlocListener<EditAddressBloc, EditAddressState>(
        listener: (context, state) {
          listener:
          (context, state) {
            if (state is EditAddressLoadingState) {
              setState(() {
                isLoading = true;
              });
            }

            if (state is EditAddressSuccessState) {
              setState(() {
                isLoading = false;
              });

              successPopUpMessage(context);
            }

            if (state is EditAddressErrorState) {
              setState(() {
                isLoading = false;
                stateError = state.stateError;
                cityError = state.cityError;
                addressError = state.addressError;
                pincodeError = state.pincodeError;
              });
            }
          };
        },
        child: BlocBuilder<EditAddressBloc, EditAddressState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(kToolbarHeight),
                child: Container(
                  decoration: BoxDecoration(
                    color: appWhiteContainer,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: AppBar(
                    surfaceTintColor: appWhiteContainer,
                    backgroundColor: appWhiteContainer,
                    automaticallyImplyLeading: false,
                    elevation: 0,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back, color: appBlackContainer),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),

                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Edit Address',
                            style: GoogleFonts.urbanist(
                              color: appBlackContainer,
                              fontSize: 18 / Constant.getTextScale(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      searchLocation(context),
                      const SizedBox(height: 10),
                      currentLocationButton(context),
                      const SizedBox(height: 6),
                      map(context),
                      const SizedBox(height: 10),
                      setDefaultAddress(context),
                      const SizedBox(height: 10),
                      firstName(context),
                      const SizedBox(height: 10),
                      homeFlatOffice(context),
                      const SizedBox(height: 10),
                      landmark(context),
                      const SizedBox(height: 10),
                      address(context),
                      const SizedBox(height: 10),
                      addressTypeToggle(context),
                      const SizedBox(height: 10),
                      stateDropdown(context),
                      const SizedBox(height: 10),
                      cityPinCode(context),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: button(context),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget searchLocation(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Search Location',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.orange,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        GooglePlaceAutoCompleteTextField(
          textEditingController: searchController,

          googleAPIKey: "AIzaSyA9FRmqbY7JuRLgGQ3Mc5EDvjFSlligZ6w",

          debounceTime: 800,

          countries: const ["in"],

          isLatLngRequired: true,

          // ✅ VERY IMPORTANT
          boxDecoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),

          inputDecoration: InputDecoration(
            hintText: "Search Location",

            border: InputBorder.none,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
          ),

          // ✅ THIS FIXES SUGGESTION TEXT
          textStyle: const TextStyle(color: Colors.black, fontSize: 16),

          // ✅ SUGGESTION ITEM DESIGN
          itemBuilder: (context, index, prediction) {
            return Container(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.location_on),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      prediction.description ?? "",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          },

          // ✅ WHEN USER SELECTS LOCATION
          itemClick: (prediction) {
            searchController.text = prediction.description ?? "";

            searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: searchController.text.length),
            );
          },

          // ✅ GET LAT LNG
          getPlaceDetailWithLatLng: (prediction) async {
            if (prediction.lat != null && prediction.lng != null) {
              double lat = double.parse(prediction.lat!);

              double lng = double.parse(prediction.lng!);

              updateMarker(LatLng(lat, lng));
            }
          },

          // ✅ SHOW LOADING
          isCrossBtnShown: true,
        ),
      ],
    );
  }

  Widget map(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 250,
          width: double.infinity,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),

          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),

            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: currentPosition,
                    zoom: 14,
                  ),

                  // ✅ SHOW USER CURRENT LOCATION
                  myLocationEnabled: true,

                  // ✅ CURRENT LOCATION BUTTON
                  myLocationButtonEnabled: true,

                  onMapCreated: (controller) {
                    mapController = controller;
                  },

                  markers: {if (marker != null) marker!},

                  onTap: (position) {
                    updateMarker(position);
                  },
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),

          child: Text(
            selectedAddress,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget firstName(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Name',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.orange,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: nameController,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
          ],
          textCapitalization: TextCapitalization.sentences,
          // controller: firstNameController,
          onChanged: (value) {
            print(value);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            hintText: 'Enter the name',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget homeFlatOffice(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Home/Flat/Office',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.orange,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: homeController,
          // inputFormatters: [
          //   FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
          // ],
          textCapitalization: TextCapitalization.sentences,
          // controller: firstNameController,
          onChanged: (value) {
            print(value);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            hintText: 'Home/Flat/Office',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget address(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Address',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.orange,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: addressController,
          // inputFormatters: [
          //   FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
          // ],
          textCapitalization: TextCapitalization.sentences,
          // controller: firstNameController,
          onChanged: (value) {
            print(value);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            hintText: 'Enter the address',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
        if (addressError.isEmpty) const SizedBox(height: 6),
        Text(
          addressError,
          style: GoogleFonts.plusJakartaSans(
            color: redText,
            fontSize: 12 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget landmark(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Landmark',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.orange,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: landmarkController,
          // inputFormatters: [
          //   FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
          // ],
          textCapitalization: TextCapitalization.sentences,
          onChanged: (value) {
            print(value);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,
            hintText: 'Enter the landmark',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget stateDropdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'State',
              style: GoogleFonts.plusJakartaSans(
                color: blackText,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 1),
            Text(
              '*',
              style: GoogleFonts.plusJakartaSans(
                color: appOrangeTextColor,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        TextField(
          controller: TextEditingController(text: state),
          readOnly: true,

          decoration: InputDecoration(
            filled: true,
            fillColor: appLightGreyContainer,

            hintText: 'State',

            hintStyle: GoogleFonts.plusJakartaSans(
              color: appNeutralGrey400TextColor,
              fontSize: 14 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: appGreyBorderColor, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget cityPinCode(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  text: 'City',
                  style: GoogleFonts.plusJakartaSans(
                    color: appBlackTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: TextEditingController(text: city),
                readOnly: true,

                decoration: InputDecoration(
                  hintText: 'City',

                  hintStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: appBlackTextColor,
                  ),

                  filled: true,
                  fillColor: appLightGreyContainer,

                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        /// PINCODE
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  text: 'Pin code',
                  style: GoogleFonts.plusJakartaSans(
                    color: appBlackTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: TextEditingController(text: pincode),
                readOnly: true,

                decoration: InputDecoration(
                  hintText: 'Pincode',

                  hintStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: appBlackTextColor,
                  ),

                  filled: true,
                  fillColor: appLightGreyContainer,

                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: appGreyBorderColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget setDefaultAddress(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: isDefaultAddress,
          activeColor: Colors.blue,

          side: BorderSide(color: Color(0xFF001A2C), width: 1),

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),

          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),

          onChanged: (value) {
            setState(() {
              isDefaultAddress = value ?? false;
            });
          },
        ),

        const SizedBox(width: 4),

        Text(
          "Make this address default",
          style: GoogleFonts.poppins(
            color: Colors.blue,
            fontSize: 14 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
            decorationColor: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget addressTypeToggle(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() {
                selectedAddressType = "home";
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: selectedAddressType == "home"
                    ? const Color(0xFF001A2C)
                    : Colors.white,

                borderRadius: BorderRadius.circular(14),

                border: Border.all(
                  color: selectedAddressType == "home"
                      ? const Color(0xFF001A2C)
                      : Colors.grey.shade300,
                ),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.home_rounded,
                    size: 20,

                    color: selectedAddressType == "home"
                        ? Colors.white
                        : Colors.black,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    "Home",

                    style: GoogleFonts.urbanist(
                      color: selectedAddressType == "home"
                          ? Colors.white
                          : Colors.black,

                      fontSize: 14 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() {
                selectedAddressType = "office";
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),

              decoration: BoxDecoration(
                color: selectedAddressType == "office"
                    ? const Color(0xFF001A2C)
                    : Colors.white,

                borderRadius: BorderRadius.circular(14),

                border: Border.all(
                  color: selectedAddressType == "office"
                      ? const Color(0xFF001A2C)
                      : Colors.grey.shade300,
                ),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.business_rounded,
                    size: 20,

                    color: selectedAddressType == "office"
                        ? Colors.white
                        : Colors.black,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    "Office",

                    style: GoogleFonts.urbanist(
                      color: selectedAddressType == "office"
                          ? Colors.white
                          : Colors.black,

                      fontSize: 14 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget currentLocationButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: InkWell(
        onTap: () async {
          await getCurrentLocation();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF001A2C),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.my_location_rounded,
                color: Colors.white,
                size: 18,
              ),

              const SizedBox(width: 8),

              Text(
                "Use Current Location",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget button(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF001A2C),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          isLoading = true;
          stateError = '';
          cityError = '';
          addressError = '';
          pincodeError = '';

          addressBloc.add(
            EditSubmitAddressEvent(
              widget.addressModel.id,
              latitude,
              longitude,
              addressController.text,
              state,
              city,
              pincode,
              nameController.text,
              homeController.text,
              landmarkController.text,
              isDefaultAddress,
              selectedAddressType,
            ),
          );
        },
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                "Click To Edit",
                style: GoogleFonts.albertSans(
                  fontSize: 16 / Constant.getTextScale(context),
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  successPopUpMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: EdgeInsets.only(left: 25, right: 25),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'Images/Sticker.png',
                height: MediaQuery.of(context).size.height * 0.1,
                width: MediaQuery.of(context).size.height * 0.1,
              ),
              const SizedBox(height: 10),
              Text(
                "Address Updated",
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Now you can booked on your address',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.canPop(context)) {
        Navigator.pushAndRemoveUntil(
          context,
          PageTransition(
            child: BottomNavBar(selectedIndex: 3),
            type: PageTransitionType.fade,
          ),
          (route) => false,
        );
      }
    });
  }
}
