import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:swap_me/core/deep_link/ad_link.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/features/ads/presentation/views/ad_image_view.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/app_divider.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_state.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/features/ads/data/ad_options.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_card.dart';
import 'package:swap_me/features/ads/presentation/widgets/ad_meta_widgets.dart';
import 'package:swap_me/core/auth/app_session.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/inputs/app_text_field.dart';
import 'package:swap_me/core/widgets/snackbars/app_toast.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/moderation/data/model/moderation_models.dart';
import 'package:swap_me/features/moderation/presentation/widgets/report_sheet.dart';

class AdDetailsView extends StatefulWidget {
  const AdDetailsView({super.key});
  static const String routeName = AppPaths.adDetails;

  @override
  State<AdDetailsView> createState() => _AdDetailsViewState();
}

class _AdDetailsViewState extends State<AdDetailsView> {
  int _imageIndex = 0;
  bool _ownerStatsRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ownerStatsRequested) return;
    _ownerStatsRequested = true;
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final cubit = SwapCubit.get(context);
    // Real owner rating/completed-swaps from the public records.
    cubit.loadUserStats(screenArgs?.adsModel?.iD);
    final ad = screenArgs?.adsModel;
    if (ad != null) {
      // One view per open, other users only (cubit enforces).
      cubit.recordAdView(ad);
      // Local recently-viewed shortcut (any ad, incl. my own).
      cubit.recordRecentlyViewed(ad);
      if (ad.iD == AppSession.userId) {
        // Incoming-request count for my own ad stats.
        cubit.getSwapRequestsData();
      } else if (cubit.userAds.isEmpty) {
        // For the approximate distance from my ad's coordinates,
        // when both ads have hand-entered coordinates.
        cubit.getMyAdsData(AppSession.userId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenArgs =
        ModalRoute.of(context)?.settings.arguments as ScreenArgs?;
    final ads = screenArgs?.adsModel;
    if (screenArgs == null || ads == null) {
      return Scaffold(body: Center(child: Text(context.l10n.noData)));
    }
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      CarouselSlider(
                        items: [
                          for (final (index, url) in ads.allImages.indexed)
                            Padding(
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
                                      imageIndex: index,
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AppNetworkImage(
                                    imageUrl: url,
                                    width: 105,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          if (ads.allImages.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: const AppNetworkImage(
                                  imageUrl: '',
                                  width: 105,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                        ],
                        options: CarouselOptions(
                          height: 300,
                          enlargeCenterPage: false,
                          disableCenter: true,
                          viewportFraction: 0.7,
                          enableInfiniteScroll: ads.allImages.length > 1,
                          onPageChanged: (index, _) =>
                              setState(() => _imageIndex = index),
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
                          context.l10n.mainDetails,
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Gaps.h12,
                        Row(
                          children: [
                            Text(
                              context.l10n.section,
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
                              context.l10n.subSection,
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
                        const AppDivider(padding: 6),
                        _detailRow(
                          context,
                          context.l10n.locationLabel,
                          adLocationLabel(context, ads),
                        ),
                        const AppDivider(),
                        _detailRow(
                          context,
                          context.l10n.itemCondition,
                          conditionLabel(context, ads.condition),
                        ),
                        const AppDivider(),
                        _detailRow(
                          context,
                          context.l10n.cashDifference,
                          cashDifferenceLabel(context, ads),
                        ),
                        if (ads.hasCoordinates) ...[
                          const AppDivider(),
                          _detailRow(
                            context,
                            context.l10n.adCoordinates,
                            '${ads.latitude}, ${ads.longitude}',
                          ),
                        ],
                        BlocBuilder<SwapCubit, SwapStates>(
                          builder: (context, state) {
                            final distance = _distanceFromMyAd(context, ads);
                            if (distance == null) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              children: [
                                const AppDivider(),
                                _detailRow(
                                  context,
                                  context.l10n.locationLabel,
                                  context.l10n.approxDistanceFromYourAd(
                                    distance.toStringAsFixed(1),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const AppDivider(padding: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.l10n.description,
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
                        if (ads.iD != AppSession.userId) ...[
                          Gaps.h16,
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: context.colors.secondary
                                  .withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.safetyTipsTitle,
                                  style: context.textStyles.title,
                                ),
                                Gaps.h8,
                                for (final tip in [
                                  context.l10n.safetyTipPublicPlace,
                                  context.l10n.safetyTipInspect,
                                  context.l10n.safetyTipNoAdvancePayment,
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppIcon(
                                          AppAssets.iconCheck,
                                          size: 18,
                                          color: context.colors.secondary,
                                        ),
                                        Gaps.w8,
                                        Expanded(
                                          child: Text(
                                            tip,
                                            style: context.textStyles.body,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 130),
                        if (ads.iD == AppSession.userId) ...[
                          Row(
                            children: [
                              AppIcon(
                                AppAssets.iconStats,
                                size: 20,
                                color: context.colors.accent,
                              ),
                              Gaps.w8,
                              Text(
                                context.l10n.adStats,
                                style: GoogleFonts.cairo(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Gaps.h12,
                          BlocBuilder<SwapCubit, SwapStates>(
                            builder: (context, state) => AdStatsRow(
                              ad: ads,
                              incomingRequestsCount: SwapCubit.get(context)
                                  .incomingRequestsCountForAd(ads.adId),
                            ),
                          ),
                          Gaps.h8,
                          Text(
                            context.l10n.adStatsNote,
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: context.colors.muted,
                            ),
                          ),
                          Gaps.h16,
                        ],
                        AdMetaChips(ad: ads),
                        Gaps.h12,
                        AdStatusChip(ad: ads),
                        if (ads.isHidden) ...[
                          Gaps.h12,
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  context.colors.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                AppIcon(
                                  AppAssets.iconEyeOff,
                                  color: context.colors.error,
                                ),
                                Gaps.w8,
                                Expanded(
                                  child: Text(
                                    context.l10n.adHiddenNote,
                                    style: context.textStyles.body,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        Gaps.h12,
                        BlocBuilder<SwapCubit, SwapStates>(
                          builder: (context, state) {
                            final blockedOwner =
                                SwapCubit.get(context).isBlocked(ads.iD);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (blockedOwner &&
                                    ads.iD != AppSession.userId) ...[
                                  Text(
                                    context.l10n.swapBlockedNote,
                                    style: context.textStyles.body.copyWith(
                                      color: context.colors.muted,
                                    ),
                                  ),
                                  Gaps.h8,
                                ],
                                AppButton.accent(
                                  iconPath: AppAssets.iconSwap,
                                  label: ads.isHidden
                                      ? context.l10n.adHiddenByAdmin
                                      : ads.isSwapped
                                          ? context.l10n.alreadySwapped
                                          : ads.iD == AppSession.userId
                                              ? context.l10n.yourAd
                                              : context.l10n.requestSwap,
                                  onPressed: (ads.isSwapped ||
                                          ads.isHidden ||
                                          blockedOwner ||
                                          ads.iD == AppSession.userId)
                                      ? null
                                      : () =>
                                          _showSwapRequestSheet(context, ads),
                                ),
                              ],
                            );
                          },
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
                        constraints: const BoxConstraints(minWidth: 47),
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
                            AppIcon(
                              AppAssets.iconEye,
                              color: context.colors.muted,
                            ),
                            SizedBox(width: 5),
                            BlocBuilder<SwapCubit, SwapStates>(
                              builder: (context, state) => Text(
                                '${ads.viewsCount}',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 5,
                        ),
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
                                AppIcon(AppAssets.iconClock),
                                SizedBox(width: 5),
                                Text(
                                  '${context.l10n.since} ${AppDateFormatter.daysBetween(DateTime.tryParse(ads.dateTime) ?? DateTime.now(), languageCode: Localizations.localeOf(context).languageCode)}',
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
                          AppIcon(AppAssets.iconUser, size: 28),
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
                          const AppDivider(width: 1, height: 30),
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
                          AppIcon(AppAssets.iconLocation),
                          SizedBox(width: 30),
                          Expanded(
                            child: Text(
                              adLocationLabel(context, ads),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          SizedBox(width: 23),
                          const AppDivider(width: 1, height: 30),
                          SizedBox(width: 23),
                          AppIcon(AppAssets.iconStar),
                          Gaps.w8,
                          Expanded(
                            child: BlocBuilder<SwapCubit, SwapStates>(
                              builder: (context, state) {
                                final stats = SwapCubit.get(context)
                                    .userStatsById[ads.iD];
                                final label = stats == null
                                    ? context.l10n.ownerRating
                                    : stats.hasRatings
                                        ? '${stats.averageLabel} '
                                            '(${stats.ratingsCount} '
                                            '${context.l10n.ratingsCount})'
                                            ' · ${stats.completedSwapsCount} '
                                            '${context.l10n.successfulSwaps}'
                                        : '${context.l10n.noRatingsYet}'
                                            ' · ${stats.completedSwapsCount} '
                                            '${context.l10n.successfulSwaps}';
                                return Text(
                                  label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                );
                              },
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
                  tooltip: context.l10n.back,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Container(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AppIcon(AppAssets.iconBack),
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
                  child: Row(
                    children: [
                      const AppIcon(AppAssets.iconCamera),
                      Text(
                        ads.allImages.isEmpty
                            ? '0/0'
                            : '${_imageIndex + 1}/${ads.allImages.length}',
                      ),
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
                      tooltip: context.l10n.moreActions,
                      onPressed: ads.iD == AppSession.userId
                          ? null
                          : () => _showAdActionsSheet(context, ads),
                      icon: Container(
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppIcon(AppAssets.iconMore),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FavoriteButton(ad: ads),
                    ),
                    IconButton(
                      tooltip: context.l10n.shareAd,
                      onPressed: ads.adId.isEmpty
                          ? null
                          : () => _showShareSheet(context, ads),
                      icon: Container(
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppIcon(AppAssets.iconShare),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _detailRow(BuildContext context, String label, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 110,
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: context.colors.muted,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );
}

/// Approximate distance from one of my own ads with coordinates to
/// [ad], only when both sides really have hand-entered coordinates.
double? _distanceFromMyAd(BuildContext context, AdsModel ad) {
  if (!ad.hasCoordinates || ad.iD == AppSession.userId) return null;
  for (final mine in SwapCubit.get(context).userAds) {
    final distance = AdOptions.approximateDistanceKm(
      mine.latitude,
      mine.longitude,
      ad.latitude,
      ad.longitude,
    );
    if (distance != null) return distance;
  }
  return null;
}

/// Phase E share sheet: share the ad (localized text + landing
/// link `?ad=<id>`) through the system share sheet via share_plus,
/// or copy the same link. The link opens the landing page, whose
/// shared-ad banner bridges into the app (`baddilha://ad/<id>`).
void _showShareSheet(BuildContext context, AdsModel ad) {
  final l10n = context.l10n;
  final isArabic = Localizations.localeOf(context).languageCode == 'ar';
  showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.shareAd, style: sheetContext.textStyles.title),
              Gaps.h12,
              ListTile(
                leading: AppIcon(
                  AppAssets.iconShare,
                  color: sheetContext.colors.accent,
                ),
                title: Text(l10n.shareAd),
                subtitle: Text(AdLink.landingUrl(ad.adId)),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  try {
                    await SharePlus.instance.share(
                      ShareParams(
                        text: AdLink.shareText(ad, isArabic: isArabic),
                        subject: AdLink.shareSubject(ad, isArabic: isArabic),
                      ),
                    );
                  } catch (_) {
                    showAppToast(
                      text: l10n.shareFailed,
                      state: AppToastState.error,
                    );
                  }
                },
              ),
              ListTile(
                leading: AppIcon(
                  AppAssets.iconBookmark,
                  color: sheetContext.colors.accent,
                ),
                title: Text(l10n.copyAdLink),
                onTap: () async {
                  await Clipboard.setData(
                    ClipboardData(text: AdLink.landingUrl(ad.adId)),
                  );
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  showAppToast(
                    text: l10n.adLinkCopied,
                    state: AppToastState.success,
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Bottom sheet to send a swap request for [targetAd]: pick one of
/// my available ads to offer, add an optional message, send. The
/// receiver gets the request in «طلبات المقايضة» and a notification.
void _showSwapRequestSheet(BuildContext context, AdsModel targetAd) {
  final cubit = SwapCubit.get(context);
  if (cubit.userAds.isEmpty) {
    cubit.getMyAdsData(AppSession.userId);
  }
  AdsModel? offered;
  final messageController = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final l10n = sheetContext.l10n;
          final myAvailableAds =
              cubit.userAds.where((ad) => ad.isAvailable).toList();
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.chooseYourAd, style: sheetContext.textStyles.title),
                Gaps.h12,
                if (myAvailableAds.isEmpty)
                  Text(
                    l10n.noAdsToOffer,
                    style: sheetContext.textStyles.body.copyWith(
                      color: sheetContext.colors.muted,
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: myAvailableAds.length,
                      separatorBuilder: (_, __) => Gaps.h8,
                      itemBuilder: (context, index) {
                        final ad = myAvailableAds[index];
                        final selected = offered?.adId == ad.adId;
                        return Material(
                          color: selected
                              ? sheetContext.colors.accent.withValues(
                                  alpha: 0.14,
                                )
                              : sheetContext.colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: AppNetworkImage(
                                imageUrl: ad.image,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(ad.name),
                            subtitle: Text(
                              [
                                ad.categoryName,
                                ad.productName,
                              ].where((value) => value.isNotEmpty).join(' • '),
                            ),
                            trailing: selected
                                ? AppIcon(
                                    AppAssets.iconCheck,
                                    color: sheetContext.colors.accent,
                                  )
                                : null,
                            onTap: () => setSheetState(() => offered = ad),
                          ),
                        );
                      },
                    ),
                  ),
                Gaps.h16,
                AppTextField(
                  controller: messageController,
                  maxLines: 2,
                  hintText: l10n.swapMessageHint,
                ),
                Gaps.h16,
                AppButton.accent(
                  iconPath: AppAssets.iconSwap,
                  label: l10n.sendRequest,
                  isLoading: cubit.swapRequestSending,
                  onPressed: offered == null
                      ? null
                      : () async {
                          final sent = await cubit.sendSwapRequest(
                            targetAd: targetAd,
                            offeredAd: offered!,
                            message: messageController.text,
                          );
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);
                          showAppToast(
                            text: sent ? l10n.requestSent : l10n.requestFailed,
                            state: sent
                                ? AppToastState.success
                                : AppToastState.error,
                          );
                        },
                ),
              ],
            ),
          );
        },
      );
    },
  ).whenComplete(messageController.dispose);
}

/// Phase C actions for someone else's ad: report the ad, report
/// its owner, or block/unblock the owner. Blocking hides their ads
/// and requests from me and stops swap requests between us.
void _showAdActionsSheet(BuildContext context, AdsModel ad) {
  final cubit = SwapCubit.get(context);
  // The owner's name is not readable (profiles are owner-only), so
  // reports/blocks snapshot no invented name for them.
  const ownerName = '';
  showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      final blocked = cubit.isBlocked(ad.iD);
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.moreActions, style: sheetContext.textStyles.title),
            Gaps.h12,
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppIcon(
                AppAssets.iconFlag,
                color: sheetContext.colors.error,
              ),
              title: Text(l10n.reportAd),
              onTap: () {
                Navigator.pop(sheetContext);
                showReportSheet(
                  context,
                  targetType: ReportTargetType.ad,
                  targetId: ad.adId,
                  targetOwnerId: ad.iD,
                  targetTitle: ad.name,
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppIcon(
                AppAssets.iconFlag,
                color: sheetContext.colors.error,
              ),
              title: Text(l10n.reportUser),
              onTap: () {
                Navigator.pop(sheetContext);
                showReportSheet(
                  context,
                  targetType: ReportTargetType.user,
                  targetId: ad.iD,
                  targetOwnerId: ad.iD,
                  targetTitle: ownerName,
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppIcon(
                AppAssets.iconBan,
                color: sheetContext.colors.accent,
              ),
              title: Text(blocked ? l10n.unblockUser : l10n.blockUser),
              onTap: () async {
                Navigator.pop(sheetContext);
                if (blocked) {
                  final done = await cubit.unblockUser(ad.iD);
                  if (!context.mounted) return;
                  showAppToast(
                    text: done ? l10n.userUnblocked : l10n.somethingWentWrong,
                    state: done ? AppToastState.success : AppToastState.error,
                  );
                  return;
                }
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l10n.blockConfirmTitle),
                    content: Text(l10n.blockConfirmBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(
                          l10n.blockUser,
                          style: TextStyle(
                            color: dialogContext.colors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !context.mounted) return;
                final done = await cubit.blockUser(
                  uid: ad.iD,
                  name: ownerName,
                );
                if (!context.mounted) return;
                showAppToast(
                  text: done ? l10n.userBlocked : l10n.somethingWentWrong,
                  state: done ? AppToastState.success : AppToastState.error,
                );
              },
            ),
          ],
        ),
      );
    },
  );
}
