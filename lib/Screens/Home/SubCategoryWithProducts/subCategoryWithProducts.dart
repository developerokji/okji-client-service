import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/ServiceModel.dart';
import 'package:okji/Model/SubCategoryModel.dart';
import 'package:okji/Screens/Home/SubCategoryWithProducts/ServiceDetails/serviceDetails.dart';
import 'package:okji/Screens/Home/SubCategoryWithProducts/subCategoryWithProductsBloc.dart';
import 'package:shimmer/shimmer.dart';

class SubCategoryWithProducts extends StatefulWidget {
  final int catId;
  final String catName;
  final String name;
  final int id;

  const SubCategoryWithProducts({
    super.key,
    required this.catId,
    required this.catName,
    required this.name,
    required this.id,
  });

  @override
  State<SubCategoryWithProducts> createState() =>
      _SubCategoryWithProductsState();
}

class _SubCategoryWithProductsState extends State<SubCategoryWithProducts> {
  int selectedSubCategoryId = -1;

  bool isLoading = false;

  List<SubCategoryModel> subCategoryModel = [];
  List<ServiceModel> serviceModel = [];

  final ScrollController _scrollController = ScrollController();

  SubCategoryWithProductsBloc subCategoryWithProductsBloc =
      SubCategoryWithProductsBloc();

  @override
  void initState() {
    super.initState();
    subCategoryWithProductsBloc.add(
      SubCategoryWithProductsLoadEvent(widget.catId),
    );
  }

  void setInitialSelection() {
    if (subCategoryModel.any((e) => e.id == widget.id)) {
      selectedSubCategoryId = widget.id;

      final index = subCategoryModel.indexWhere((e) => e.id == widget.id);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(index);
      });

      subCategoryWithProductsBloc.add(
        SubCategoryWithProductsServiceLoadEvent(widget.id),
      );
    }
  }

  void _scrollToIndex(int index) {
    if (!_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(index);
      });
      return;
    }

    double itemWidth = 120;

    _scrollController.animateTo(
      index * itemWidth,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => subCategoryWithProductsBloc,
      child:
          BlocListener<
            SubCategoryWithProductsBloc,
            SubCategoryWithProductsState
          >(
            listener: (context, state) {
              if (state is SubCategoryWithProductsLoadingState) {
                setState(() => isLoading = true);
              }
              if (state is SubCategoryLoadedState) {
                setState(() {
                  isLoading = false;
                  subCategoryModel = state.subCategoryModel;
                });
                setInitialSelection();
              }
              if (state is ServicesLoadedState) {
                setState(() {
                  isLoading = false;
                  serviceModel = state.serviceModel;
                });
              }
              if (state is SubCategoryWithProductsErrorState) {
                setState(() => isLoading = false);
              }
            },
            child:
                BlocBuilder<
                  SubCategoryWithProductsBloc,
                  SubCategoryWithProductsState
                >(
                  builder: (context, state) {
                    return Scaffold(
                      backgroundColor: const Color(0xFFF5F4F0),
                      body: SafeArea(
                        child: Column(
                          children: [
                            _buildHeader(context),
                            const SizedBox(height: 12),
                            _buildChipsRow(context),
                            const SizedBox(height: 10),
                            _buildCountRow(context),
                            const SizedBox(height: 10),
                            _buildGrid(context),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F4F0),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 22,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.catName,
              style: GoogleFonts.poppins(
                fontSize: 20 / Constant.getTextScale(context),
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          // GestureDetector(
          //   onTap: () {},
          //   child: Container(
          //     width: 36,
          //     height: 36,
          //     decoration: BoxDecoration(
          //       color: Colors.white,
          //       shape: BoxShape.circle,
          //       border: Border.all(color: const Color(0xFFE0E0E0)),
          //     ),
          //     child: const Icon(Icons.search, size: 20, color: Colors.black87),
          //   ),
          // ),
        ],
      ),
    );
  }

  // ─── Chips Row ────────────────────────────────────────────────────────────

  Widget _buildChipsRow(BuildContext context) {
    if (isLoading && subCategoryModel.isEmpty) {
      return SizedBox(
        height: 38,
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return SizedBox(
      height: 38,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: subCategoryModel.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final subCategory = subCategoryModel[index];
          final isSelected = subCategory.id == selectedSubCategoryId;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedSubCategoryId = subCategory.id;
              });
              subCategoryWithProductsBloc.add(
                SubCategoryWithProductsServiceLoadEvent(subCategory.id),
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? appRedContainer : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? appRedContainer : const Color(0xFFDDDDDD),
                  width: 1.2,
                ),
              ),
              child: Text(
                subCategory.subCategoryName,
                style: GoogleFonts.poppins(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13 / Constant.getTextScale(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Count + Popular Row ─────────────────────────────────────────────────

  Widget _buildCountRow(BuildContext context) {
    final int count = serviceModel.length;
    final int popularCount = serviceModel
        .where(
          (s) => s.status.toLowerCase() == 'popular' || s.salePrice < s.price,
        )
        .length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            '$count service${count == 1 ? '' : 's'} available',
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          if (popularCount > 0)
            Text(
              '$popularCount popular',
              style: GoogleFonts.poppins(
                fontSize: 12 / Constant.getTextScale(context),
                color: appRedContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ─── Grid ─────────────────────────────────────────────────────────────────

  Widget _buildGrid(BuildContext context) {
    // SHIMMER
    if (isLoading && serviceModel.isEmpty) {
      return Expanded(
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          itemCount: 6,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            return Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            );
          },
        ),
      );
    }

    // EMPTY STATE
    if (!isLoading && serviceModel.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.miscellaneous_services_outlined,
                size: 60,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'No services available',
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // GRID
    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
        itemCount: serviceModel.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (context, index) {
          final service = serviceModel[index];
          return _serviceCard(context, service);
        },
      ),
    );
  }

  // ─── Strip HTML Helper ───────────────────────────────────────────────────

  String _stripHtml(String html) {
    if (html.isEmpty) return '';
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
        .replaceAll(
          RegExp(r'</?(p|div|li|h[1-6]|tr)[^>]*>', caseSensitive: false),
          ' ',
        )
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&middot;', '·')
        .replaceAll('&bull;', '•')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // ─── Service Card ─────────────────────────────────────────────────────────

  Widget _serviceCard(
    BuildContext context,
    ServiceModel service,
  ) {
    final String cleanDescription = _stripHtml(service.serviceDescription);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceDetails(serviceId: service.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image with badges ──
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: service.imagePath,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    memCacheWidth: 400,
                    memCacheHeight: 240,
                    placeholder: (_, __) =>
                        Container(height: 120, color: Colors.grey.shade200),
                    errorWidget: (_, __, ___) => Container(
                      height: 120,
                      color: Colors.grey.shade200,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey.shade400,
                        size: 30,
                      ),
                    ),
                  ),

                  // Price badge (bottom-right)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: appRedContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '₹${(service.salePrice > 0 ? service.salePrice : service.price).toInt()}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Text content ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        height: 1.25,
                      ),
                    ),
                    if (cleanDescription.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          cleanDescription,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11 / Constant.getTextScale(context),
                            color: Colors.grey.shade600,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    const SizedBox(height: 6),

                    // Book Now button
                    SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ServiceDetails(serviceId: service.id),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: appRedContainer,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Book Now',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
