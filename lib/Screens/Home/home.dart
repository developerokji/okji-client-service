import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:location/location.dart' as loc;
import 'package:lottie/lottie.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/CategoryModel.dart';
import 'package:okji/Model/ProfileModel.dart';
import 'package:okji/Model/SliderModel.dart';
import 'package:okji/Model/SubCategoryModel.dart';
import 'package:okji/Screens/Cart/cart.dart';
import 'package:okji/Screens/Home/CategoryWithSubCategory/categoryWithSubCategory.dart';
import 'package:okji/Screens/Home/SubCategoryWithProducts/subCategoryWithProducts.dart';
import 'package:okji/Screens/Home/homeBloc.dart';
import 'package:okji/Screens/SearchPage/searchPage.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:text_scroll/text_scroll.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future<String> getAddress() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      loc.Location location = loc.Location();

      serviceEnabled = await location.requestService();

      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return "Turn on location";
      }
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return "PERMISSION_DENIED";
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return "PERMISSION_DENIED_FOREVER";
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final place = placemarks.first;

      // ✅ Build full address safely
      List<String> addressParts = [
        ?place.name,
        ?place.street,
        ?place.administrativeArea,
        ?place.subLocality, // Shakti Nagar
        ?place.locality, // Mumbai
        ?place.administrativeArea,
      ];

      // Remove null or empty values
      addressParts.removeWhere((element) => element.trim().isEmpty);

      String fullAddress = addressParts.join(", ");

      return fullAddress;
    } catch (e) {
      return "ERROR_GETTING_LOCATION";
    }
  }

  final List<String> sliders = [
    'Images/slider1.png',
    'Images/slider2.png',
    'Images/slider3.png',
  ];

  List<SliderModel> sliderModel = [];
  List<CategoryModel> categoryModel = [];
  List<SubCategoryModel> subCategoryModel = [];
  ProfileModel profileModel = ProfileModel.object();

  HomeBloc homeBloc = HomeBloc();

  bool isLoading = false;
  String address = "";

  void loadSavedAddress() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? savedAddress = prefs.getString("address");

    if (savedAddress != null && savedAddress.isNotEmpty) {
      if (!mounted) return;
      setState(() {
        address = savedAddress;
      });
    }
  }

  void loadLocation() async {
    String result = await getAddress();

    if (!mounted) return;

    if (result == "PERMISSION_DENIED" ||
        result == "PERMISSION_DENIED_FOREVER" ||
        result == "ERROR_GETTING_LOCATION" ||
        result == "Turn on location") {
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("address", result);

    if (!mounted) return;
    setState(() {
      address = result;
    });
  }

  @override
  void initState() {
    super.initState();

    loadSavedAddress(); // ✅ First show old saved address
    loadLocation(); // ✅ Then try updating with current location

    homeBloc.add(HomeLoadEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => homeBloc,
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) async {
          if (state is HomeLoadingState) {
            isLoading = true;
          }

          if (state is HomeLoadedState) {
            isLoading = false;
            sliderModel = state.homeSlider;
            categoryModel = state.serviceModel;
            profileModel = state.profileModel;
            final bool isProfileCompleted =
                profileModel.name.trim().isNotEmpty &&
                profileModel.mail.trim().isNotEmpty;

            final prefs = await SharedPreferences.getInstance();

            await prefs.setString('name', profileModel.name);
            await prefs.setString('email', profileModel.mail);
            await prefs.setString('phone', profileModel.phone);
            await prefs.setString(
              'isProfileCompleted',
              isProfileCompleted ? 'yes' : 'no',
            );
          }

          if (state is SubSuccessState) {
            isLoading = false;
            subCategoryModel = state.subCategoryModel;
            selectSubCategory(context);
          }
        },
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: newGrey,
              appBar: AppBar(
                toolbarHeight: 80, // ✅ increase height here
                automaticallyImplyLeading: false,
                surfaceTintColor: Colors.transparent,
                backgroundColor: Color(0xFF001A2C),
                elevation: 0,
                title: Padding(
                  padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome, ${profileModel.name} 👋",
                                style: GoogleFonts.inter(
                                  fontSize: 16 / Constant.getTextScale(context),
                                  fontWeight: FontWeight.w700,
                                  color: whiteText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.location_solid,
                                    size: 14 / Constant.getTextScale(context),
                                    color: whiteText,
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 220,
                                    child: Text(
                                      address.isEmpty
                                          ? "Fetching location..."
                                          : address,
                                      style: GoogleFonts.inter(
                                        fontSize:
                                            12 / Constant.getTextScale(context),
                                        fontWeight: FontWeight.w400,
                                        color: whiteText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Cart(),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Image.asset(
                              'Images/cart.png',
                              height: 22, // ✅ control size properly
                              width: 22,
                              color: whiteText,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              body: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                    topHeading(context),
                    searchBar(context),
                    showMore(context),
                    services(context),
                    sliderTop(context),
                    // lottieAnimation(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String getGreeting() {
    final int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "Good Morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening";
    } else {
      return "Good Night";
    }
  }

  Widget topHeading(BuildContext context) {
    final String greeting = getGreeting();
    final String userName = profileModel.name.trim();
    final String titleText = userName.isNotEmpty
        ? "$greeting, $userName"
        : greeting;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 12),
      child: Center(
        child: Column(
          children: [
            Text(
              textAlign: TextAlign.center,
              titleText,
              style: GoogleFonts.poppins(
                fontSize: 16 / Constant.getTextScale(context),
                fontWeight: FontWeight.w400,
                color: headColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              textAlign: TextAlign.center,
              "What are you looking to get done today?",
              style: GoogleFonts.inter(
                fontSize: 26 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
                color: headColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget searchBar(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          PageTransition(type: PageTransitionType.fade, child: SearchPage()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Image.asset(
              'Images/Search.png',
              height: 20, // ✅ control size properly
              width: 20,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Text(
              "Search for services",
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontSize: 14 / Constant.getTextScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget sliderTop(BuildContext context) {
  //   if (sliderModel.isEmpty) {
  //     return sliderShimmer(context); // ✅ Show shimmer while loading
  //   }
  //
  //   return Padding(
  //     padding: EdgeInsets.all(16.0),
  //     child: CarouselSlider(
  //       items: sliderModel.map((url) {
  //         return Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 6.0),
  //           child: ClipRRect(
  //             borderRadius: BorderRadius.circular(10),
  //             child: CachedNetworkImage(
  //               imageUrl: url.imagesLink,
  //               fit: BoxFit.cover,
  //               width: double.infinity,
  //               memCacheWidth: 800,
  //               memCacheHeight: 400,
  //
  //               placeholder: (context, url) {
  //                 return Container(
  //                   color: Colors.grey[300],
  //                   child: Center(
  //                     child: SizedBox(
  //                       height: 18,
  //                       width: 18,
  //                       child: CircularProgressIndicator(
  //                         strokeWidth: 2,
  //                         color: Colors.grey.shade400,
  //                       ),
  //                     ),
  //                   ),
  //                 );
  //               },
  //
  //               errorWidget: (context, url, error) {
  //                 return Container(
  //                   color: Colors.grey[300],
  //                   child: const Icon(Icons.image_not_supported),
  //                 );
  //               },
  //             ),
  //           ),
  //         );
  //       }).toList(),
  //       options: CarouselOptions(
  //         viewportFraction: 1,
  //         height: MediaQuery.of(context).size.height * 0.20,
  //         autoPlay: true,
  //         autoPlayInterval: Duration(seconds: 3),
  //         autoPlayAnimationDuration: Duration(milliseconds: 1000),
  //         autoPlayCurve: Curves.fastOutSlowIn,
  //       ),
  //     ),
  //   );
  // }

  Widget sliderTop(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: CarouselSlider(
        items: sliderModel.map((url) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                url.imagesLink,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          );
        }).toList(),
        options: CarouselOptions(
          viewportFraction: 1,
          height: MediaQuery.of(context).size.height * 0.20,
          enlargeCenterPage: false,
          autoPlay: true,
          autoPlayInterval: Duration(seconds: 3),
          autoPlayAnimationDuration: Duration(milliseconds: 1000),
          autoPlayCurve: Curves.fastOutSlowIn,
        ),
      ),
    );
  }

  Widget statusCart(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [greenGradientOne, greenGradientTwo],
            begin: Alignment.bottomLeft,
            end: Alignment.centerRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: TextScroll(
                '🎉 Flat 20% OFF up to ₹50 • 🚚 Free Delivery in Mira Road • 💳 Use Code: DELLA20 • 📦 Order now!',
                mode: TextScrollMode.endless,
                velocity: const Velocity(
                  pixelsPerSecond: Offset(50, 0),
                ), // smoother
                delayBefore: const Duration(milliseconds: 500),
                pauseBetween: const Duration(milliseconds: 100),
                style: GoogleFonts.figtree(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget showMore(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: newGrey),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 0, 8),
            child: Text(
              "Our Services",
              style: GoogleFonts.inter(
                fontSize: 16 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 16, 8),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  PageTransition(
                    type: PageTransitionType.fade,
                    child: CategoryWithSubcategory(),
                  ),
                );
              },
              child: Text(
                "View All",
                style: GoogleFonts.inter(
                  color: Colors.red,
                  fontSize: 12 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget services(BuildContext context) {
    return Container(
      color: newGrey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SizedBox(
        height: 110,
        child: categoryModel.isEmpty
            ? ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5, // shimmer items
                itemBuilder: (context, index) {
                  return Container(
                    width: 90,
                    margin: const EdgeInsets.only(right: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 85,
                            width: 85,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 10,
                            width: 60,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            : ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categoryModel.length,
                itemBuilder: (context, index) {
                  final service = categoryModel[index];
                  return InkWell(
                    onTap: () {
                      homeBloc.add(SubCategoryLoadEvent(service.id));
                    },
                    child: Container(
                      width: 90,
                      margin: const EdgeInsets.only(right: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 85,
                            width: 85,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: service.imagePath,
                              fit: BoxFit.contain,
                              memCacheWidth: 170,
                              memCacheHeight: 170,

                              placeholder: (context, url) => const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),

                              errorWidget: (context, url, error) {
                                return const Icon(Icons.image_not_supported);
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            service.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 12 / Constant.getTextScale(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  void selectSubCategory(BuildContext context) {
    int selectedIndex = -1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.55,
              ),
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    height: 5,
                    width: 60,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  Expanded(
                    child: isLoading
                        ? subCategoryShimmer() // 👈 shimmer
                        : GridView.builder(
                            itemCount: subCategoryModel.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 18,
                                  childAspectRatio: 0.75,
                                ),
                            itemBuilder: (context, index) {
                              final item = subCategoryModel[index];
                              final isSelected = selectedIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedIndex = index;
                                  });

                                  Navigator.pop(context, item);

                                  Navigator.push(
                                    context,
                                    PageTransition(
                                      type: PageTransitionType.fade,
                                      child: SubCategoryWithProducts(
                                        catId: item.categoryId,
                                        catName: item.categoryName,
                                        name: item.subCategoryName,
                                        id: item.id,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    // 🔹 Image Card
                                    Container(
                                      height: 110,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.purple
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: CachedNetworkImage(
                                          imageUrl: item.subCategoryImage,
                                          fit: BoxFit.cover,
                                          memCacheWidth: 250,
                                          memCacheHeight: 200,

                                          placeholder: (context, url) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: Center(
                                                child: SizedBox(
                                                  height: 18,
                                                  width: 18,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors
                                                            .grey
                                                            .shade400,
                                                      ),
                                                ),
                                              ),
                                            );
                                          },

                                          errorWidget: (context, url, error) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                Icons.image_not_supported,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      item.subCategoryName,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget subCategoryShimmer() {
    return GridView.builder(
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 18,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        return Column(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(height: 10, width: 60, color: Colors.white),
            ),
          ],
        );
      },
    );
  }

  Widget lottieAnimation(BuildContext context) {
    return Container(
      height: 220,
      width: 350,
      child: Lottie.asset('Images/deliveryGuy.json'),
    );
  }

  Widget sliderShimmer(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.20,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (context, index) {
            return Container(
              width: MediaQuery.of(context).size.width * 0.9,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(color: Colors.white),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
