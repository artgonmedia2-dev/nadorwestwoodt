import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/exceptions.dart';
import 'package:nador_mobile/core/errors/error_handler.dart';
import 'package:nador_mobile/domain/entities/user_entity.dart';
import 'package:nador_mobile/domain/repositories/auth_repository.dart';
import 'package:nador_mobile/core/services/notification_service.dart';

// ── Events ──────────────────────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested(this.email, this.password);

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

class AuthOTPVerified extends AuthEvent {
  final String phone;
  final String code;

  const AuthOTPVerified(this.phone, this.code);

  @override
  List<Object?> get props => [phone, code];
}

class AuthSocialLoginRequested extends AuthEvent {
  final String provider;
  final String token;
  final String? name;
  final String? avatarUrl;

  const AuthSocialLoginRequested({
    required this.provider,
    required this.token,
    this.name,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [provider, token, name, avatarUrl];
}

class AuthLogoutRequested extends AuthEvent {}

// ── States ──────────────────────────────────────────────────────────

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// ── Bloc ────────────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    // on<AuthOTPRequested>(_onOTPRequested);
    on<AuthOTPVerified>(_onOTPVerified);
    on<AuthSocialLoginRequested>(_onSocialLoginRequested);
    on<AuthLogoutRequested>(_onLoggedOut);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      final friendlyMessage = ErrorHandler.getErrorMessage(e);
      emit(AuthFailure(friendlyMessage));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.register(
        event.name,
        event.email,
        event.password,
      );

      // Notification for successful registration
      await NotificationService.addLocalNotification(
        title: 'Bienvenue ${event.name} ! 🎉',
        body: 'Votre compte a été créé avec succès. Explorez notre catalogue de produits.',
        data: {'type': 'auth'},
      );

      emit(AuthAuthenticated(user));
    } catch (e) {
      final friendlyMessage = ErrorHandler.getErrorMessage(e);
      emit(AuthFailure(friendlyMessage));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.login(event.email, event.password);

      // Notification for successful login
      await NotificationService.addLocalNotification(
        title: 'Connexion réussie 👋',
        body: 'Bon retour ${user.name ?? 'chez Nador Westwood'} ! Découvrez nos dernières nouveautés.',
        data: {'type': 'auth'},
      );

      emit(AuthAuthenticated(user));
    } catch (e) {
      // Use ErrorHandler to get a user-friendly French message
      // instead of showing raw DioException.toString()
      final friendlyMessage = ErrorHandler.getErrorMessage(e);
      emit(AuthFailure(friendlyMessage));
    }
  }

  // Placeholder for _onOTPVerified, assuming it will be implemented
  Future<void> _onOTPVerified(
    AuthOTPVerified event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // TODO: Implement OTP verification when backend endpoint is ready.
      // Expected flow:
      //   final user = await _authRepository.verifyOtp(event.phone, event.code);
      //   emit(AuthAuthenticated(user));
      emit(const AuthFailure(
        'La vérification OTP n\'est pas encore disponible. Veuillez utiliser email/mot de passe.',
      ));
    } catch (e) {
      final friendlyMessage = ErrorHandler.getErrorMessage(e);
      emit(AuthFailure(friendlyMessage));
    }
  }

  Future<void> _onSocialLoginRequested(
    AuthSocialLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.socialLogin(
        provider: event.provider,
        token: event.token,
        name: event.name,
        avatarUrl: event.avatarUrl,
      );
      emit(AuthAuthenticated(user));
    } catch (e) {
      final friendlyMessage = ErrorHandler.getErrorMessage(e);
      emit(AuthFailure(friendlyMessage));
    }
  }

  Future<void> _onLoggedOut(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
    } catch (_) {
      // Silently fail — redirect to unauthenticated anyway
    }

    // Notification for logout
    await NotificationService.addLocalNotification(
      title: 'Déconnexion 🔒',
      body: 'Vous avez été déconnecté. À bientôt !',
      data: {'type': 'auth'},
    );

    emit(AuthUnauthenticated());
  }
}
