import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/auth_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class SignInWithEmail extends AuthEvent {
  final String email;
  final String password;
  SignInWithEmail({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class SignUpWithEmail extends AuthEvent {
  final String email;
  final String password;
  final String name;
  SignUpWithEmail({required this.email, required this.password, required this.name});
  @override
  List<Object?> get props => [email, password, name];
}

class SignInWithGoogle extends AuthEvent {}

class SendPhoneOTP extends AuthEvent {
  final String phoneNumber;
  SendPhoneOTP(this.phoneNumber);
  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyPhoneOTP extends AuthEvent {
  final String verificationId;
  final String otp;
  final String phoneNumber;
  VerifyPhoneOTP({required this.verificationId, required this.otp, required this.phoneNumber});
  @override
  List<Object?> get props => [verificationId, otp, phoneNumber];
}

class ResetPassword extends AuthEvent {
  final String email;
  ResetPassword(this.email);
  @override
  List<Object?> get props => [email];
}

class SignOut extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final AuthUser user;
  AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}
class AuthUnauthenticated extends AuthState {}
class AuthOTPSent extends AuthState {
  final String verificationId;
  final String phoneNumber;
  AuthOTPSent({required this.verificationId, required this.phoneNumber});
  @override
  List<Object?> get props => [verificationId, phoneNumber];
}
class AuthPasswordResetSent extends AuthState {
  final String email;
  AuthPasswordResetSent(this.email);
  @override
  List<Object?> get props => [email];
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc({required this.repository}) : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SignInWithEmail>(_onSignInWithEmail);
    on<SignUpWithEmail>(_onSignUpWithEmail);
    on<SignInWithGoogle>(_onSignInWithGoogle);
    on<SendPhoneOTP>(_onSendPhoneOTP);
    on<VerifyPhoneOTP>(_onVerifyPhoneOTP);
    on<ResetPassword>(_onResetPassword);
    on<SignOut>(_onSignOut);
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final user = await repository.getCurrentUser();
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignInWithEmail(SignInWithEmail event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.signInWithEmailPassword(email: event.email, password: event.password);
    result.fold((failure) => emit(AuthError(failure.message)), (user) => emit(AuthAuthenticated(user)));
  }

  Future<void> _onSignUpWithEmail(SignUpWithEmail event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.signUpWithEmailPassword(email: event.email, password: event.password, name: event.name);
    result.fold((failure) => emit(AuthError(failure.message)), (user) => emit(AuthAuthenticated(user)));
  }

  Future<void> _onSignInWithGoogle(SignInWithGoogle event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.signInWithGoogle();
    result.fold((failure) => emit(AuthError(failure.message)), (user) => emit(AuthAuthenticated(user)));
  }

  Future<void> _onSendPhoneOTP(SendPhoneOTP event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.sendPhoneOTP(phoneNumber: event.phoneNumber);
    result.fold((failure) => emit(AuthError(failure.message)), (id) => emit(AuthOTPSent(verificationId: id, phoneNumber: event.phoneNumber)));
  }

  Future<void> _onVerifyPhoneOTP(VerifyPhoneOTP event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.verifyPhoneOTP(verificationId: event.verificationId, otp: event.otp, phoneNumber: event.phoneNumber);
    result.fold((failure) => emit(AuthError(failure.message)), (user) => emit(AuthAuthenticated(user)));
  }

  Future<void> _onResetPassword(ResetPassword event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.resetPassword(email: event.email);
    result.fold((failure) => emit(AuthError(failure.message)), (_) => emit(AuthPasswordResetSent(event.email)));
  }

  Future<void> _onSignOut(SignOut event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await repository.signOut();
    result.fold((failure) => emit(AuthError(failure.message)), (_) => emit(AuthUnauthenticated()));
  }
}