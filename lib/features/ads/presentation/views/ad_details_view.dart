import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/ads/presentation/views/ad_image_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/app_divider.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/routing/app_paths.dart';

class AdDetailsView extends StatelessWidget {
  const AdDetailsView({super.key});
  static const String routeName = AppPaths.adDetails;

  @override
  Widget build(BuildContext context) {
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final ads = screenArgs?.adsModel;
    if (screenArgs == null || ads == null) {
      return const Scaffold(body: Center(child: Text('لا توجد بيانات')));
    }
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        CarouselSlider(
                          items: List.generate(
                            3,
                            (index) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AdImageView.routeName,
                                    arguments: ScreenArgs(
                                      adsModel: ads,
                                      productModel: screenArgs.productModel,
                                      categoryMainModel:
                                          screenArgs.categoryMainModel,
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: AppNetworkImage(
                                      imageUrl: ads.image,
                                      width: 105,
                                      fit: BoxFit.fill,
                                    )),
                              ),
                            ),
                          ),
                          options: CarouselOptions(
                            height: 300,
                            enlargeCenterPage: false,
                            disableCenter: true,
                            viewportFraction: 0.7,
                            autoPlay: true,
                            autoPlayCurve: Curves.fastOutSlowIn,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 160),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'التفاصيل الرئيسيه',
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Gaps.h12,
                          Row(
                            children: [
                              Text(
                                'القسم',
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.muted,
                                ),
                              ),
                              SizedBox(width: 50),
                              Text(
                                ads.productName,
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                          const AppDivider(),
                          Row(
                            children: [
                              Text(
                                'القسم الفرعي',
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.muted,
                                ),
                              ),
                              SizedBox(width: 40),
                              Text(
                                ads.categoryName,
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                          const AppDivider(
                            padding: 6,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'الوصف',
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.muted,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                ads.desc,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 130),
                          AppButton.primary(
                            label: 'مقايضة',
                            // Swap requests arrive in a later phase.
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  // top: 391,
                  top: 228,
                  left: 18,
                  right: 18,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    height: 240,
                    width: 392,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 47,
                          height: 27,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.remove_red_eye_outlined,
                                color: context.colors.muted,
                              ),
                              SizedBox(width: 5),
                              Text(
                                '5',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ads.name,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.cairo(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.watch_later_outlined,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'منذ ${AppDateFormatter.daysBetween(DateTime.tryParse(ads.dateTime) ?? DateTime.now())}',
                                    style: GoogleFonts.cairo(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const AppDivider(),
                        Row(
                          children: [
                            SvgPicture.asset('assets/images/Group 517.svg'),
                            SizedBox(width: 30),
                            Text(
                              (SwapCubit.get(context).userModel?.fullName ?? '')
                                  .toUpperCase(),
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 23),
                            const AppDivider(
                              width: 1,
                              height: 30,
                            ),
                            SizedBox(width: 23),
                            Text(
                              SwapCubit.get(context).userModel?.phone ?? '',
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const AppDivider(),
                        Row(
                          children: [
                            Icon(
                              FontAwesomeIcons.locationDot,
                            ),
                            SizedBox(width: 30),
                            Text(
                              'القاهره ،مصر',
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 23),
                            const AppDivider(
                              width: 1,
                              height: 30,
                            ),
                            SizedBox(width: 23),
                            Icon(
                              Icons.star,
                            ),
                            Gaps.w8,
                            Text(
                              'تقييم (0.0)',
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  // top: 391,
                  top: 10,
                  left: 10,

                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Container(
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  // top: 391,
                  top: 180,
                  left: 180,

                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.camera_alt,
                        ),
                        Text('1/2')
                      ],
                    ),
                  ),
                ),
                Positioned(
                  // top: 391,
                  top: 10,
                  right: 10,
                  child: Column(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Container(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.more_vert_sharp,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Container(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Container(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.share_sharp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
