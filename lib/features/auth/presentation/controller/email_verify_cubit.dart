import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/features/auth/presentation/controller/email_verify_state.dart';

class EmailVerificationCubit extends Cubit<EmailVerificationStates> {
  EmailVerificationCubit() : super(EmailVerificationInitialState());

  static EmailVerificationCubit get(context) => BlocProvider.of(context);

  // send email verification
  bool isEmailSent = false;

  void sendEmailVerification() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(SendVerificationErrorState('No signed-in user'));
      return;
    }
    emit(SendVerificationLoadingState());
    user.sendEmailVerification().then((value) {
      isEmailSent = true;
      emit(SendVerificationSuccessState());
    }).catchError((error) {
      emit(SendVerificationErrorState(error.toString()));
    });
  }

// reload user
  bool isEmailVerified = false;

  Future<void> reloadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(ReloadErrorState('No signed-in user'));
      return;
    }
    emit(ReloadLoadingState());
    await user.reload().then((value) {
      if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
        isEmailVerified = true;
      }

      emit(ReloadSuccessState());
    }).catchError((error) {
      emit(ReloadErrorState(error.toString()));
    });
  }
}
