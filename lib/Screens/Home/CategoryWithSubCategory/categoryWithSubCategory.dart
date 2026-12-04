import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/CategoryModel.dart';
import 'package:okji/Screens/Home/CategoryWithSubCategory/categoryWithSubcategoryBloc.dart';
import 'package:okji/Screens/Home/SubCategoryWithProducts/subCategoryWithProducts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

class CategoryWithSubcategory extends StatefulWidget {
  const CategoryWithSubcategory({super.key});

  @override
  State<CategoryWithSubcategory> createState() =>
      _CategoryWithSubcategoryState();
}

class _CategoryWithSubcategoryState extends State<CategoryWithSubcategory> {
  CategoryWithSubcategoryBloc categoryWithSubcategoryBloc =
      CategoryWithSubcategoryBloc();

  bool isLoading = false;

  List<CategoryModel> serviceModel = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    categoryWithSubcategoryBloc.add(CategoryWithSubcategoryLoadEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => categoryWithSubcategoryBloc,
      child:
          BlocListener<
            CategoryWithSubcategoryBloc,
            CategoryWithSubcategoryState
          >(
            listener: (context, state) {
              if (state is CategoryWithSubcategoryLoadingState) {
                isLoading = true;
              }
              if (state is CategoryWithSubcategoryLoadedState) {
                isLoading = false;
                serviceModel = state.serviceModel;
              }
            },
            child:
                BlocBuilder<
                  CategoryWithSubcategoryBloc,
                  CategoryWithSubcategoryState
                >(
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
                              icon: Icon(
                                Icons.arrow_back,
                                color: appBlackContainer,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Category',
                                    style: GoogleFonts.urbanist(
                                      color: appBlackContainer,
                                      fontSize:
                                          18 / Constant.getTextScale(context),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      body: Column(
                        children: [
                          Expanded(
                            child: isLoading
                                ? categoryShimmer()
                                : categoryWithSubCategory(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          ),
    );
  }

  Widget categoryWithSubCategory() {
    return ListView.builder(
      cacheExtent: 1000,
      itemCount: serviceModel.length,
      itemBuilder: (context, index) {
        final service = serviceModel[index];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Category Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  service.name,
                  style: GoogleFonts.urbanist(
                    color: appBlackContainer,
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 🔹 Subcategory Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: service.subCategories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, subIndex) {
                  final subService = service.subCategories[subIndex]; // ✅ FIX

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        PageTransition(
                          type: PageTransitionType.fade,
                          child: SubCategoryWithProducts(
                            catId: service.id,
                            catName: service.name,
                            name: subService.subCategoryName,
                            id: subService.id,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(),
                      child: Column(
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: subService.subCategoryImage,
                                fit: BoxFit.contain,
                                memCacheWidth: 120,
                                memCacheHeight: 120,

                                placeholder: (context, url) {
                                  return Center(
                                    child: SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  );
                                },

                                errorWidget: (context, url, error) {
                                  return const Icon(
                                    Icons.broken_image,
                                    size: 20,
                                  );
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            subService.subCategoryName, // ✅ FIX
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.urbanist(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget categoryShimmer() {
    return Container(
      color: whiteText,
      width: double.infinity,
      child: ListView.builder(
        itemCount: 6, // fake categories
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Title shimmer
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 16,
                      width: 120,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // 🔹 Grid shimmer
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: 2, // fake items
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.75,
                  ),
                  itemBuilder: (context, subIndex) {
                    return Column(
                      children: [
                        Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 10,
                            width: 50,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
