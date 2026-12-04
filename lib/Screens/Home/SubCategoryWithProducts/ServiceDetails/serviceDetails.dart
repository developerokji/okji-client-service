import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/ServiceModel.dart';
import 'package:okji/Screens/Cart/cart.dart';
import 'package:okji/Screens/Home/SubCategoryWithProducts/ServiceDetails/serviceDetailsBloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class ServiceDetails extends StatefulWidget {
  final int serviceId;
  const ServiceDetails({super.key, required this.serviceId});

  @override
  State<ServiceDetails> createState() => _ServiceDetailsState();
}

class _ServiceDetailsState extends State<ServiceDetails> {
  ServiceDetailsBloc serviceDetailsBloc = ServiceDetailsBloc();

  bool isLoading = false;
  bool isButtonLoading = false;

  // 0 = Included, 1 = Excluded
  int _activeTab = 0;

  ServiceModel? serviceModel;

  @override
  void initState() {
    super.initState();
    serviceDetailsBloc.add(ServiceDetailsLoadEvent(widget.serviceId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => serviceDetailsBloc,
      child: BlocListener<ServiceDetailsBloc, ServiceDetailsState>(
        listener: (context, state) {
          if (state is ServiceDetailsLoadingState) {
            setState(() => isLoading = true);
          }
          if (state is ServiceDetailsLoadedState) {
            setState(() {
              isLoading = false;
              serviceModel = state.serviceModel;
            });
          }
          if (state is ServiceDetailsAddCartSuccessState) {
            setState(() => isButtonLoading = false);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Cart()),
            );
          }
          if (state is ServiceDetailsAddCartErrorState) {
            setState(() => isButtonLoading = false);
          }
        },
        child: BlocBuilder<ServiceDetailsBloc, ServiceDetailsState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: Column(
                children: [
                  _buildHeroImage(context),
                  Expanded(child: _buildDetailsSection(context)),
                ],
              ),
              bottomNavigationBar: _buildAddToCartButton(context),
            );
          },
        ),
      ),
    );
  }

  // ─── Hero Image ───────────────────────────────────────────────────────────

  Widget _buildHeroImage(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Image ──
          serviceModel != null && serviceModel!.imagePath.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: serviceModel!.imagePath,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(color: Colors.grey.shade300),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                      color: Colors.grey,
                    ),
                  ),
                )
              : Container(color: Colors.grey.shade300),

          // ── Dark gradient at bottom ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 160,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.75),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Back button ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          // ── Title + rating overlaid on image ──
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: serviceModel == null
                ? Shimmer.fromColors(
                    baseColor: Colors.grey.shade600,
                    highlightColor: Colors.grey.shade400,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 22, width: 200, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(height: 14, width: 140, color: Colors.white),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceModel!.name,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Row(
                      //   children: [
                      //     ...List.generate(
                      //       5,
                      //       (i) => const Icon(
                      //         Icons.star,
                      //         color: Color(0xFFFFB800),
                      //         size: 14,
                      //       ),
                      //     ),
                      //     const SizedBox(width: 6),
                      //     Text(
                      //       '4.9  (2,341 reviews)',
                      //       style: GoogleFonts.poppins(
                      //         color: Colors.white,
                      //         fontSize: 12 / Constant.getTextScale(context),
                      //         fontWeight: FontWeight.w500,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ─── Details Section ──────────────────────────────────────────────────────

  Widget _buildDetailsSection(BuildContext context) {
    if (serviceModel == null) {
      return _buildShimmerDetails();
    }

    final double originalPrice = serviceModel!.price;
    final double salePrice = serviceModel!.salePrice;
    final int discountPercent = originalPrice > salePrice
        ? ((originalPrice - salePrice) / originalPrice * 100).round()
        : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Price row ──────────────────────────────────────────────────
          Text(
            'SERVICE COST',
            style: GoogleFonts.poppins(
              fontSize: 10 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '₹${salePrice.toInt()}',
                style: GoogleFonts.poppins(
                  fontSize: 28 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/visit',
                style: GoogleFonts.poppins(
                  fontSize: 13 / Constant.getTextScale(context),
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (discountPercent > 0) ...[
                Text(
                  '₹${originalPrice.toInt()}',
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    color: Colors.grey.shade500,
                    decoration: TextDecoration.lineThrough,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$discountPercent% OFF',
                    style: GoogleFonts.poppins(
                      fontSize: 11 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: appRedContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 16),

          // ── Trust badges ───────────────────────────────────────────────

          // Row(
          //   children: [
          //     _trustBadge(Icons.verified_user_outlined, 'Verified Pro',
          //         const Color(0xFF1565C0)),
          //     const SizedBox(width: 8),
          //     _trustBadge(Icons.check_circle_outline, 'Insured',
          //         const Color(0xFF2E7D32)),
          //     const SizedBox(width: 8),
          //     _trustBadge(Icons.replay_outlined, 'Free Revisit',
          //         const Color(0xFF1565C0)),
          //   ],
          // ),

          // const SizedBox(height: 20),
          // const Divider(height: 1, color: Color(0xFFF0F0F0)),
          // const SizedBox(height: 16),

          // ── Included / Excluded toggle ─────────────────────────────────
          _buildTabToggle(context),
          const SizedBox(height: 14),

          // ── Bullet list ────────────────────────────────────────────────
          _buildBulletList(context),
        ],
      ),
    );
  }


  Widget _buildTabToggle(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _tabItem(context, 0, '✓  What\'s Included'),
          _tabItem(context, 1, '✕  What\'s Excluded'),
        ],
      ),
    );
  }

  Widget _tabItem(BuildContext context, int index, String label) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? (_activeTab == 0 ? Colors.black87 : appRedContainer)
                  : Colors.grey.shade500,
            ),
          ),
        ),
      ),
    );
  }

  /// Extracts clean text items from an HTML string.
  /// Handles &lt;li&gt;…&lt;/li&gt; lists and falls back to stripping all tags.
  List<String> _parseHtmlItems(String html) {
    if (html.trim().isEmpty) return [];

    // 1. Try to extract <li> content first
    final liRegex = RegExp(r'<li[^>]*>(.*?)<\/li>', dotAll: true);
    final liMatches = liRegex.allMatches(html);

    if (liMatches.isNotEmpty) {
      return liMatches
          .map((m) => _stripTags(m.group(1) ?? '').trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    // 2. Fallback: strip all tags then split by newline/semicolon
    final plain = _stripTags(html);
    return plain
        .split(RegExp(r'[\n;]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  /// Strips all HTML tags and decodes common HTML entities.
  String _stripTags(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  Widget _buildBulletList(BuildContext context) {
    final String raw = _activeTab == 0
        ? (serviceModel?.serviceIncluded ?? '')
        : (serviceModel?.serviceExcluded ?? '');

    final List<String> items = _parseHtmlItems(raw);

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No information available.',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade500),
        ),
      );
    }

    final Color bulletColor = _activeTab == 0
        ? const Color(0xFF2E7D32)
        : appRedContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 3),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: bulletColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    _activeTab == 0 ? Icons.check : Icons.close,
                    size: 12,
                    color: bulletColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ─── Shimmer ──────────────────────────────────────────────────────────────

  Widget _buildShimmerDetails() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 10, width: 90, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 32, width: 160, color: Colors.white),
            const SizedBox(height: 16),
            Container(height: 1, color: Colors.white),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Container(height: 38, color: Colors.white)),
                const SizedBox(width: 8),
                Expanded(child: Container(height: 38, color: Colors.white)),
                const SizedBox(width: 8),
                Expanded(child: Container(height: 38, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 20),
            Container(height: 40, color: Colors.white),
            const SizedBox(height: 16),
            ...List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Container(width: 18, height: 18, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 14,
                        width: double.infinity,
                        color: Colors.white,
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

  // ─── Add to Cart Button ───────────────────────────────────────────────────

  Widget _buildAddToCartButton(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: appRedContainer,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: (serviceModel == null || isButtonLoading)
                ? null
                : () async {
                    final prefs = await SharedPreferences.getInstance();
                    final String name = prefs.getString('name') ?? '';
                    final String email = prefs.getString('email') ?? '';

                    if (name.trim().isEmpty || email.trim().isEmpty) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          duration: const Duration(seconds: 4),
                          content: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: appRedContainer,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.account_circle_outlined,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Please complete your profile (name & email) to continue.',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize:
                                          13 / Constant.getTextScale(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() => isButtonLoading = true);
                    serviceDetailsBloc.add(AddToCartEvent(serviceModel!.id, 1));
                  },
            child: isButtonLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        serviceModel != null
                            ? 'Add to Cart — ₹${serviceModel!.salePrice.toInt()}'
                            : 'Add to Cart',
                        style: GoogleFonts.poppins(
                          fontSize: 15 / Constant.getTextScale(context),
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
