abstract class SwapStates {}

class SwapInitialState extends SwapStates {}

class GetUserDataLoadingState extends SwapStates {}

class GetUserDataSuccessState extends SwapStates {}

class GetUserDataErrorState extends SwapStates {
  final String error;

  GetUserDataErrorState(this.error);
}

class ShowPasswordState extends SwapStates {}

class ChangeBottomNavBarState extends SwapStates {}

class GetProDataLoadingState extends SwapStates {}

class GetProDataSuccessState extends SwapStates {}

class GetProDataErrorState extends SwapStates {
  final String error;

  GetProDataErrorState(this.error);
}

class GetDataLoadingState extends SwapStates {}

class GetDataSuccessState extends SwapStates {}

class GetDataErrorState extends SwapStates {
  final String error;

  GetDataErrorState(this.error);
}

class GetProductDataLoadingState extends SwapStates {}

class GetProductDataSuccessState extends SwapStates {}

class GetProductDataErrorState extends SwapStates {
  final String error;

  GetProductDataErrorState(this.error);
}

class CreateAdsLoadingState extends SwapStates {}

/// Photo upload progress while publishing/editing an ad.
class AdImagesUploadProgressState extends SwapStates {
  final int done;
  final int total;

  AdImagesUploadProgressState(this.done, this.total);
}

class CreateAdsSuccessState extends SwapStates {}

class CreateAdsErrorState extends SwapStates {
  final String? error;

  CreateAdsErrorState([this.error]);
}

class GetCategoryDataSuccessState extends SwapStates {}

class GetCategoryDataErrorState extends SwapStates {
  final String error;

  GetCategoryDataErrorState(this.error);
}

class GetDataProSuccessState extends SwapStates {}

class GetDataProErrorState extends SwapStates {
  final String error;

  GetDataProErrorState(this.error);
}

class GetAdsDataSuccessState extends SwapStates {}

class GetAdsDataErrorState extends SwapStates {
  final String error;

  GetAdsDataErrorState(this.error);
}

class GetMyAdsDataSuccessState extends SwapStates {}

class GetMyAdsDataErrorState extends SwapStates {
  final String error;

  GetMyAdsDataErrorState(this.error);
}

class UpdateProfileLoadingState extends SwapStates {}

class UpdateProfileSuccessState extends SwapStates {}

class UpdateProfileErrorState extends SwapStates {
  final String error;

  UpdateProfileErrorState(this.error);
}

class GetFavoritesLoadingState extends SwapStates {}

class GetFavoritesSuccessState extends SwapStates {}

class GetFavoritesErrorState extends SwapStates {
  final String error;

  GetFavoritesErrorState(this.error);
}

class ToggleFavoriteSuccessState extends SwapStates {}

class ToggleFavoriteErrorState extends SwapStates {
  final String error;

  ToggleFavoriteErrorState(this.error);
}

class GetNotificationsLoadingState extends SwapStates {}

class GetNotificationsSuccessState extends SwapStates {}

class GetNotificationsErrorState extends SwapStates {
  final String error;

  GetNotificationsErrorState(this.error);
}

class MarkNotificationReadState extends SwapStates {}

class AdsSearchChangedState extends SwapStates {}

// ---- Phase 4: swap requests, ad status, edit/delete my ads ----

class GetSwapRequestsLoadingState extends SwapStates {}

class GetSwapRequestsSuccessState extends SwapStates {}

class GetSwapRequestsErrorState extends SwapStates {
  final String error;

  GetSwapRequestsErrorState(this.error);
}

class SendSwapRequestLoadingState extends SwapStates {}

class SendSwapRequestSuccessState extends SwapStates {}

class SendSwapRequestErrorState extends SwapStates {
  final String error;

  SendSwapRequestErrorState(this.error);
}

class RespondSwapRequestLoadingState extends SwapStates {}

class RespondSwapRequestSuccessState extends SwapStates {}

class RespondSwapRequestErrorState extends SwapStates {
  final String error;

  RespondSwapRequestErrorState(this.error);
}

class UpdateAdLoadingState extends SwapStates {}

class UpdateAdSuccessState extends SwapStates {}

class UpdateAdErrorState extends SwapStates {
  final String error;

  UpdateAdErrorState(this.error);
}

class DeleteAdLoadingState extends SwapStates {}

class DeleteAdSuccessState extends SwapStates {}

class DeleteAdErrorState extends SwapStates {
  final String error;

  DeleteAdErrorState(this.error);
}

// ---- Phase 5: Cloudinary images ----

class UpdateProfileImageLoadingState extends SwapStates {}

class UpdateProfileImageSuccessState extends SwapStates {}

class UpdateProfileImageErrorState extends SwapStates {
  final String error;

  UpdateProfileImageErrorState(this.error);
}

// ---- Phase A: chat, completion confirmation, ratings ----

class GetChatsLoadingState extends SwapStates {}

class GetChatsSuccessState extends SwapStates {}

class GetChatsErrorState extends SwapStates {
  final String error;

  GetChatsErrorState(this.error);
}

class GetChatMessagesLoadingState extends SwapStates {}

class GetChatMessagesSuccessState extends SwapStates {}

class GetChatMessagesErrorState extends SwapStates {
  final String error;

  GetChatMessagesErrorState(this.error);
}

class SendChatMessageLoadingState extends SwapStates {}

class SendChatMessageSuccessState extends SwapStates {}

class SendChatMessageErrorState extends SwapStates {
  final String error;

  SendChatMessageErrorState(this.error);
}

class ConfirmSwapLoadingState extends SwapStates {}

class ConfirmSwapSuccessState extends SwapStates {}

class ConfirmSwapErrorState extends SwapStates {
  final String error;

  ConfirmSwapErrorState(this.error);
}

class SubmitRatingLoadingState extends SwapStates {}

class SubmitRatingSuccessState extends SwapStates {}

class SubmitRatingErrorState extends SwapStates {
  final String error;

  SubmitRatingErrorState(this.error);
}

class GetUserStatsLoadingState extends SwapStates {}

class GetUserStatsSuccessState extends SwapStates {}

class GetUserStatsErrorState extends SwapStates {
  final String error;

  GetUserStatsErrorState(this.error);
}

// ---- Phase B: ad location/condition/cash terms + stats ----

class AdStatsChangedState extends SwapStates {}

// ---- Phase C: reports, blocking, spam limits, admin panel ----

class GetBlockedLoadingState extends SwapStates {}

class GetBlockedSuccessState extends SwapStates {}

class GetBlockedErrorState extends SwapStates {
  final String error;

  GetBlockedErrorState(this.error);
}

class BlockUserSuccessState extends SwapStates {}

class BlockUserErrorState extends SwapStates {
  final String error;

  BlockUserErrorState(this.error);
}

class SubmitReportLoadingState extends SwapStates {}

class SubmitReportSuccessState extends SwapStates {}

class SubmitReportErrorState extends SwapStates {
  final String error;

  SubmitReportErrorState(this.error);
}

class GetReportsLoadingState extends SwapStates {}

class GetReportsSuccessState extends SwapStates {}

class GetReportsErrorState extends SwapStates {
  final String error;

  GetReportsErrorState(this.error);
}

class AdminActionSuccessState extends SwapStates {}

class AdminActionErrorState extends SwapStates {
  final String error;

  AdminActionErrorState(this.error);
}

class GetAdminCategoriesLoadingState extends SwapStates {}

class GetAdminCategoriesSuccessState extends SwapStates {}

class GetAdminCategoriesErrorState extends SwapStates {
  final String error;

  GetAdminCategoriesErrorState(this.error);
}

// ---- Phase D: push settings, smart matching, saved searches ----

class GetSavedSearchesLoadingState extends SwapStates {}

class GetSavedSearchesSuccessState extends SwapStates {}

class GetSavedSearchesErrorState extends SwapStates {
  final String error;

  GetSavedSearchesErrorState(this.error);
}

class SaveSearchSuccessState extends SwapStates {}

class SaveSearchErrorState extends SwapStates {
  final String error;

  SaveSearchErrorState(this.error);
}

class DeleteSavedSearchSuccessState extends SwapStates {}

class DeleteSavedSearchErrorState extends SwapStates {
  final String error;

  DeleteSavedSearchErrorState(this.error);
}

class NotificationPreferencesChangedState extends SwapStates {}

class NotificationPreferencesErrorState extends SwapStates {
  final String error;

  NotificationPreferencesErrorState(this.error);
}

class PushRegistrationChangedState extends SwapStates {}

class DiscoveryAlertsCheckedState extends SwapStates {}

class StartTripleSwapLoadingState extends SwapStates {}

class StartTripleSwapSuccessState extends SwapStates {}

class StartTripleSwapErrorState extends SwapStates {
  final String error;

  StartTripleSwapErrorState(this.error);
}

class TripleChainChangedState extends SwapStates {}

// ---- Phase F: account deletion ----

class DeleteAccountLoadingState extends SwapStates {}

class DeleteAccountSuccessState extends SwapStates {}

class DeleteAccountErrorState extends SwapStates {
  final String error;

  DeleteAccountErrorState(this.error);
}

// ---- Discovery: sort, search history, recently viewed ----

class AdsSortChangedState extends SwapStates {}

class SearchHistoryChangedState extends SwapStates {}

class RecentlyViewedChangedState extends SwapStates {}

// ---- Lifecycle: expiry/renewal, draft ----

class RenewAdLoadingState extends SwapStates {}

class RenewAdSuccessState extends SwapStates {}

class RenewAdErrorState extends SwapStates {
  final String error;

  RenewAdErrorState(this.error);
}

class AdDraftChangedState extends SwapStates {}
