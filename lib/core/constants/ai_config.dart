/// Compile-time AI endpoint configuration (no secret keys hardcoded in source).
///
/// Recommended production setup: deploy a tiny serverless proxy (e.g. Cloudflare
/// Worker) that holds your Gemini API key securely as a server secret and pass
/// `--dart-define=GEMINI_PROXY_URL=https://...` or enter it in AI Setup.
class AiConfig {
  AiConfig._();

  static const String geminiProxyUrl = String.fromEnvironment(
    'GEMINI_PROXY_URL',
    defaultValue: 'https://smart-student-ai.ruwanielv.workers.dev',
  );

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String geminiModel = 'gemini-3.5-flash-lite';
}
