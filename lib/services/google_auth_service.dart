import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) => GoogleAuthService());

class GoogleAuthService {
  static const MethodChannel _channel = MethodChannel('com.spacelesssyndicate/cloud_backup');
  static const String signedInGoogleEmailKey = 'signed_in_google_email';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveAppdataScope,
    ],
  );

  final StreamController<String?> _emailController = StreamController<String?>.broadcast();
  String? _persistedEmail;

  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
  
  String? get currentEmail => _googleSignIn.currentUser?.email ?? _persistedEmail;

  Stream<GoogleSignInAccount?> get onCurrentUserChanged => _googleSignIn.onCurrentUserChanged;

  Stream<String?> get onEmailChanged => _emailController.stream;

  Future<String?> getSignedInEmail() async {
    if (_googleSignIn.currentUser?.email != null) {
      return _googleSignIn.currentUser!.email;
    }
    if (_persistedEmail != null) {
      return _persistedEmail;
    }
    final prefs = await SharedPreferences.getInstance();
    _persistedEmail = prefs.getString(signedInGoogleEmailKey);
    return _persistedEmail;
  }

  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        _persistedEmail = account.email;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(signedInGoogleEmailKey, account.email);
        _emailController.add(account.email);
        return account;
      }
    } catch (e) {
      debugPrint('Error signing in with GoogleSignIn: $e');
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final email = await _channel.invokeMethod<String>('pickGoogleAccount');
        if (email != null && email.isNotEmpty) {
          _persistedEmail = email;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(signedInGoogleEmailKey, email);
          _emailController.add(email);
        }
      } catch (e) {
        debugPrint('Error picking Google account via channel: $e');
      }
    }

    return _googleSignIn.currentUser;
  }

  Future<GoogleSignInAccount?> signInSilently() async {
    try {
      final account = await _googleSignIn.signInSilently();
      if (account != null) {
        _persistedEmail = account.email;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(signedInGoogleEmailKey, account.email);
        _emailController.add(account.email);
        return account;
      }
    } catch (e) {
      debugPrint('Error signing in silently: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    _persistedEmail = prefs.getString(signedInGoogleEmailKey);
    if (_persistedEmail != null) {
      _emailController.add(_persistedEmail);
    }
    return null;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Error in Google signOut: $e');
    }
    _persistedEmail = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(signedInGoogleEmailKey);
    _emailController.add(null);
  }

  Future<http.Client?> getAuthenticatedClient() async {
    final account = _googleSignIn.currentUser;
    if (account == null) return null;

    final authHeaders = await account.authHeaders;
    return GoogleHttpClient(authHeaders);
  }
}

class GoogleHttpClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleHttpClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}
