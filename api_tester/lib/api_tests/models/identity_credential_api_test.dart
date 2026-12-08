import 'package:purchases_flutter/object_wrappers.dart';

// ignore_for_file: unused_element
// ignore_for_file: unused_local_variable
class _IdentityCredentialApiTest {
  void _checkConstructor(IdentitySource source, String token, String? email) {
    IdentityCredential credential =
        IdentityCredential(source: source, token: token);
    IdentityCredential credentialWithEmail =
        IdentityCredential(source: source, token: token, email: email);
  }

  void _checkProperties(IdentityCredential credential) {
    IdentitySource source = credential.source;
    String token = credential.token;
    String? email = credential.email;
  }

  void _checkIdentitySource(IdentitySource source) {
    IdentitySource signInWithApple = IdentitySource.signInWithApple;
    IdentitySource oidc = IdentitySource.oidc;
    IdentitySource google = IdentitySource.google;
    IdentitySource firebase = IdentitySource.firebase;
    IdentitySource facebook = IdentitySource.facebook;
    String value = source.value;
  }
}
