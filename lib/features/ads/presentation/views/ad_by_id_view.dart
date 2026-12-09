import 'package:flutter/material.dart';
import 'package:swap_me/core/deep_link/ad_link.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/routing/app_paths.dart';
import 'package:swap_me/core/routing/screen_args.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/buttons/app_button.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/loaders/app_shimmer_list.dart';
import 'package:swap_me/features/ads/presentation/views/ad_details_view.dart';
import 'package:swap_me/features/catalog/data/model/category_model.dart';
import 'package:swap_me/features/catalog/data/model/product_model.dart';
import 'package:swap_me/features/shell/presentation/controller/swap_cubit.dart';

/// Phase E deep-link target: opens one ad by id
/// (`baddilha://ad/<id>`, or the landing share link bridged into
/// the app). Loads the ad fresh from Firestore; a missing, hidden,
/// blocked-owner or malformed id lands on the honest
/// not-available state instead of a blank or guessed page.
class AdByIdView extends StatefulWidget {
  const AdByIdView({super.key, this.adId});
  static const String routeName = AppPaths.adById;

  /// Set when pushed directly; otherwise the route argument (a
  /// String id) is used.
  final String? adId;

  @override
  State<AdByIdView> createState() => _AdByIdViewState();
}

enum _LoadState { loading, notFound, error }

class _AdByIdViewState extends State<AdByIdView> {
  _LoadState _state = _LoadState.loading;
  String? _adId;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final argument = ModalRoute.of(context)?.settings.arguments;
    _adId = widget.adId ?? (argument is String ? argument : null);
    _load();
  }

  Future<void> _load() async {
    final adId = _adId?.trim() ?? '';
    if (!AdLink.isValidAdId(adId)) {
      setState(() => _state = _LoadState.notFound);
      return;
    }
    setState(() => _state = _LoadState.loading);
    try {
      final ad = await SwapCubit.get(context).fetchAdById(adId);
      if (!mounted) return;
      if (ad == null) {
        setState(() => _state = _LoadState.notFound);
        return;
      }
      Navigator.pushReplacementNamed(
        context,
        AdDetailsView.routeName,
        arguments: ScreenArgs(
          adsModel: ad,
          categoryMainModel: CategoryMainModel(
            cId: '',
            name: ad.categoryName,
            image: '',
          ),
          productModel: ProductModel(
            pId: '',
            name: ad.productName,
            image: '',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _LoadState.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shareAd, style: context.textStyles.headline),
      ),
      body: switch (_state) {
        _LoadState.loading => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  l10n.openingSharedAd,
                  style: context.textStyles.body,
                ),
              ),
              const Expanded(child: AppShimmerList()),
            ],
          ),
        _LoadState.notFound => _message(
            context,
            title: l10n.adNotFoundTitle,
            body: l10n.adNotFoundBody,
          ),
        _LoadState.error => _message(
            context,
            title: l10n.somethingWentWrong,
            body: l10n.adNotFoundBody,
            onRetry: _load,
          ),
      },
    );
  }

  Widget _message(
    BuildContext context, {
    required String title,
    required String body,
    VoidCallback? onRetry,
  }) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(AppAssets.iconEyeOff, size: 88),
            Gaps.h20,
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.title,
            ),
            Gaps.h8,
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.textStyles.body,
            ),
            if (onRetry != null) ...[
              Gaps.h16,
              AppButton.primary(label: l10n.retry, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
