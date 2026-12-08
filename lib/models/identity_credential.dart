import '../purchases_flutter.dart';

/// **Experimental**: This API is experimental and may be changed or removed
/// in a future update.
///
/// The identity providers accepted by [Purchases.logInWithIdentity]. New
/// sources may be added.
class IdentitySource {
  /// The value the native SDKs use for this source.
  final String value;

  const IdentitySource._(this.value);

  /// Sign in with Apple.
  static const signInWithApple = IdentitySource._('apple');

  /// A generic OpenID Connect provider.
  static const oidc = IdentitySource._('oidc');

  /// Google Sign-In.
  static const google = IdentitySource._('google');

  /// Firebase Authentication.
  static const firebase = IdentitySource._('firebase');

  /// Facebook Login. Android only for now: iOS fails with
  /// [PurchasesErrorCode.unsupportedError].
  static const facebook = IdentitySource._('facebook');

  @override
  bool operator ==(Object other) =>
      other is IdentitySource && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// **Experimental**: This API is experimental and may be changed or removed
/// in a future update.
///
/// An identity from an external provider, to log in with through IAM.
/// Requires configuring with [PurchasesConfiguration.iamEnabled].
class IdentityCredential {
  /// The provider the user signed in with.
  final IdentitySource source;

  /// The raw ID token the provider returned.
  final String token;

  /// The user's email, for [IdentitySource.facebook] only, if the app was
  /// granted the `email` permission.
  final String? email;

  const IdentityCredential({
    required this.source,
    required this.token,
    this.email,
  });
}
