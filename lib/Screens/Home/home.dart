import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:okjihomeservice/Constant/colors.dart';
import 'package:okjihomeservice/Constant/constant.dart';
import 'package:okjihomeservice/Model/ServiceModel.dart';
import 'package:okjihomeservice/Model/SliderModel.dart';
import 'package:okjihomeservice/Screens/Home/homeBloc.dart';
import 'package:text_scroll/text_scroll.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<ServiceModel> servicesList = [
    ServiceModel(
      id: "1",
      title: "Electrician",
      image: "Images/electrician.png",
    ),
    ServiceModel(id: "1", title: "Plumber", image: "Images/salonService.svg"),
    ServiceModel(id: "1", title: "Carpenter", image: "Images/salonService.svg"),
    ServiceModel(id: "1", title: "Painter", image: "Images/salonService.svg"),
    ServiceModel(id: "1", title: "Cleaning", image: "Images/salonService.svg"),
  ];

  // final List<String> sliders = [
  //   'Images/slider.png',
  //   'Images/slider.png',
  //   'Images/slider.png',
  // ];

  List<SliderModel> sliderModel = [];

  HomeBloc homeBloc = HomeBloc();

  bool isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    homeBloc.add(HomeLoadEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => homeBloc,
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is HomeLoadingState) {
            isLoading = true;
          }
          if (state is HomeLoadedState) {
            isLoading = false;
            sliderModel = state.homeSlider;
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
                backgroundColor: Colors.transparent,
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
                                "Welcome, Alex 👋",
                                style: GoogleFonts.inter(
                                  fontSize: 18 / Constant.getTextScale(context),
                                  fontWeight: FontWeight.w700,
                                  color: blackText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.location_solid,
                                    size: 14 / Constant.getTextScale(context),
                                    color: blackText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Lokhandwala andheri, Mumbai",
                                    style: GoogleFonts.inter(
                                      fontSize:
                                          14 / Constant.getTextScale(context),
                                      fontWeight: FontWeight.w400,
                                      color: darkGreyText,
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
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) => const NotificationScreen(),
                          //   ),
                          // );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Image.asset(
                              'Images/noti.png',
                              height: 20, // ✅ control size properly
                              width: 20,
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

  Widget topHeading(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 12),
      child: Center(
        child: Column(
          children: [
            Text(
              textAlign: TextAlign.center,
              "Good Morning, Alex",
              style: GoogleFonts.poppins(
                fontSize: 16 / Constant.getTextScale(context),
                fontWeight: FontWeight.w400,
                color: headColor,
              ),
            ),
            SizedBox(height: 8),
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
    return Container(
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
    );
  }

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
                // Navigator.push(
                //   context,
                //   PageTransition(
                //     type: PageTransitionType.fade,
                //     child: AllCategory(),
                //   ),
                // );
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
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: servicesList.length,
          itemBuilder: (context, index) {
            final service = servicesList[index];

            return InkWell(
              onTap: () {
                // Navigator.push(
                //   context,
                //   PageTransition(
                //     type: PageTransitionType.fade,
                //     child: SubCategoryWithProducts(),
                //   ),
                // );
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
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child:
                          // Container(),
                          Image.asset(
                            'Images/electrician.png',
                            fit: BoxFit.contain,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      service.title,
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

  Widget lottieAnimation(BuildContext context) {
    return Container(
      height: 220,
      width: 350,
      child: Lottie.asset('Images/deliveryGuy.json'),
    );
  }
}
