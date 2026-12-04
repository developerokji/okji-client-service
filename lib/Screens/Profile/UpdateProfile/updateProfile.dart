import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/ProfileModel.dart';
import 'package:okji/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:okji/Screens/Profile/UpdateProfile/updateProfileBloc.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateProfile extends StatefulWidget {
  final ProfileModel profileModel;

  const UpdateProfile({super.key, required this.profileModel});

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  UpdateProfileBloc updateProfileBloc = UpdateProfileBloc();

  TextEditingController nameController = TextEditingController();
  TextEditingController mailController = TextEditingController();
  TextEditingController mobileController = TextEditingController();

  bool isLoading = false;

  String nameError = '';
  String mailError = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nameController.text = widget.profileModel.name.toString();
    mailController.text = widget.profileModel.mail.toString();
    mobileController.text = widget.profileModel.phone.toString();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => updateProfileBloc,
      child: BlocListener<UpdateProfileBloc, UpdateProfileState>(
        listener: (context, state) {
          if (state is UpdateProfileLoadingState) {
            isLoading = true;
          }

          if (state is UpdateProfileSuccessState) {
            SharedPreferences.getInstance().then((prefs) {
              prefs.setString('name', nameController.text.trim());
              prefs.setString('email', mailController.text.trim());
              final bool isProfileCompleted =
                  nameController.text.trim().isNotEmpty &&
                  mailController.text.trim().isNotEmpty;
              prefs.setString(
                'isProfileCompleted',
                isProfileCompleted ? 'yes' : 'no',
              );
            });
            successPopUpMessage(context);
          }

          if (state is UpdateProfileErrorsState) {
            nameError = state.nameError;
            mailError = state.mailError;
          }
        },
        child: BlocBuilder<UpdateProfileBloc, UpdateProfileState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: appWhiteContainer,
              appBar: AppBar(
                backgroundColor: appWhiteContainer,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: appBlackContainer),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 22.0),
                        upperContent(),
                        const SizedBox(height: 22.0),
                        registrationForm(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),

              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [button(context), const SizedBox(height: 8)],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget upperContent() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Complete Your Profile',
            style: GoogleFonts.urbanist(
              fontSize: 20 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              color: appBlackContainer,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2.0),
          Text(
            'Help us personalize your intercity ride experience. It only takes a minute.',
            style: GoogleFonts.urbanist(
              fontSize: 12 / Constant.getTextScale(context),
              fontWeight: FontWeight.w400,
              color: appBlackContainer,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget registrationForm() {
    return Column(
      children: [
        Image.asset("Images/profile.png", scale: 3),

        SizedBox(height: 4),

        Text(
          'Upload Photo',
          style: GoogleFonts.urbanist(
            fontSize: 13 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
            color: appBlackContainer,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 16.0),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Full Name',
                  style: GoogleFonts.urbanist(
                    color: appBlackContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 1),
                Text(
                  '*',
                  style: GoogleFonts.urbanist(
                    color: appRedContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: 'Enter full name',
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
              ),
            ),
          ],
        ),

        // const SizedBox(width: 12), // gap between fields
        // Expanded(
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Row(
        //         children: [
        //           Text(
        //             'Last Name',
        //             style: GoogleFonts.urbanist(
        //               color: appBlackContainer,
        //               fontSize: 14 / Constant.getTextScale(context),
        //               fontWeight: FontWeight.w500,
        //             ),
        //           ),
        //           const SizedBox(width: 1),
        //           Text(
        //             '*',
        //             style: GoogleFonts.urbanist(
        //               color: appRedContainer,
        //               fontSize: 14 / Constant.getTextScale(context),
        //               fontWeight: FontWeight.w500,
        //             ),
        //           ),
        //         ],
        //       ),
        //       const SizedBox(height: 5),
        //       TextField(
        //         decoration: InputDecoration(
        //           hintText: 'Enter last name',
        //           enabledBorder: OutlineInputBorder(
        //             borderRadius: BorderRadius.circular(10),
        //             borderSide: BorderSide(color: borderGrey, width: 1),
        //           ),
        //           focusedBorder: OutlineInputBorder(
        //             borderRadius: BorderRadius.circular(10),
        //             borderSide: BorderSide(color: borderGrey, width: 1),
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        SizedBox(height: 16.0),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Email',
                  style: GoogleFonts.urbanist(
                    color: appBlackContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 1),
                Text(
                  '*',
                  style: GoogleFonts.urbanist(
                    color: appRedContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            TextField(
              controller: mailController,
              decoration: InputDecoration(
                hintText: 'Enter Email',
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 16.0),

        // Mobile number field
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Mobile Number',
                  style: GoogleFonts.urbanist(
                    color: appBlackContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 1),
                Text(
                  '*',
                  style: GoogleFonts.urbanist(
                    color: appRedContainer,
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            TextField(
              controller: mobileController,
              readOnly: true,
              decoration: InputDecoration(
                hintStyle: GoogleFonts.urbanist(
                  color: appBlackContainer,
                  fontWeight: FontWeight.w400,
                  fontSize: 13 / Constant.getTextScale(context),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: borderGrey, width: 1),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.0),
      ],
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
          updateProfileBloc.add(
            UpdateProfileSubmitEvent(nameController.text, mailController.text),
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
                "Complete Profile",
                style: GoogleFonts.dmSans(
                  fontSize: 14 / Constant.getTextScale(context),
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
                "Profile Updated",
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Profile update successfully',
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
      if (context.mounted && Navigator.canPop(context)) {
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
