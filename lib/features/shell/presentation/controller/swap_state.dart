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

class GetAdsImagePickedSuccessState extends SwapStates {}

class GetAdsImagePickedErrorState extends SwapStates {}

class CreateAdsLoadingState extends SwapStates {}

class CreateAdsSuccessState extends SwapStates {}

class CreateAdsErrorState extends SwapStates {}

class RemoveAdsImageSuccessState extends SwapStates {}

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
