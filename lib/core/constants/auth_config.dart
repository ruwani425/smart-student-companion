/// OAuth configuration constants for Google Sign-In.
///
/// To enable live Google Sign-In on Android without `google-services.json`,
/// paste your Google Cloud Console **Web application** OAuth 2.0 Client ID
/// below (or pass `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` at build time),
/// and register the Android app package `com.example.smart_student_companion`
/// with your keystore SHA-1 fingerprint.
class AuthConfig {
  AuthConfig._();

  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '1048527848178-rvpp9o6vukcoi20jttkuerktqqit548e.apps.googleusercontent.com',
  );
}
