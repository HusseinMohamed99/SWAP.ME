import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/features/auth/presentation/controller/sign_in_state.dart';

class SignInCubit extends Cubit<SignInStates> {
  SignInCubit() : super(SignInInitialState());

  static SignInCubit get(context) => BlocProvider.of(context);

  ///START : SignIn With E-mail & Password
  Future<void> userSignIn({
    required String email,
    required String password,
  }) async {
    emit(SignInLoadingState());
    await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password)
        .then((value) {
      final uid = value.user?.uid;
      if (uid == null) {
        emit(SignInErrorState('No user returned'));
      } else {
        emit(SignInSuccessState(uid));
      }
    }).catchError((error) {
      emit(SignInErrorState(error.toString()));
    });
  }

  ///END : SignIn With E-mail & Password

  ///START : Show Password
  bool isPassword = true;
  void showPassword() {
    isPassword = !isPassword;

    emit(ShowPasswordState());
  }

  ///END : Show Password
}
