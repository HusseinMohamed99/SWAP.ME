import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/features/auth/presentation/controller/reset_password_state.dart';
import 'package:swap_me/core/logs/app_logs.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordStates> {
  ResetPasswordCubit() : super(ResetPasswordInitialState());

  static ResetPasswordCubit get(context) => BlocProvider.of(context);

  void resetPassword({
    required String email,
  }) {
    emit(ResetPasswordLoadingState());

    FirebaseAuth.instance
        .sendPasswordResetEmail(
      email: email,
    )
        .then((value) {
      emit(ResetPasswordSuccessState());
    }).catchError((error) {
      AppLogs.error('operation failed', error);
      emit(ResetPasswordErrorState());
    });
  }
}
