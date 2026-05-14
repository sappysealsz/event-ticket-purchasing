import 'package:flutter/material.dart';

// ─── API base URL ─────────────────────────────────────────────────────────────
// Android emulator  →  http://10.0.2.2:8000/api/v1
// iOS simulator     →  http://localhost:8000/api/v1
// Physical device   →  http://<your-machine-LAN-ip>:8000/api/v1
const String kApiBaseUrl = 'http://localhost:8000/api/v1';

// ─── Theme colours ────────────────────────────────────────────────────────────
const Color kPrimaryColor    = Color(0xFF1565C0);
const Color kSecondaryColor  = Color(0xFF039BE5);
const Color kErrorColor      = Color(0xFFC62828);
const Color kSuccessColor    = Color(0xFF2E7D32);
const Color kSurfaceColor    = Color(0xFFF5F7FA);

// ─── Timeouts ─────────────────────────────────────────────────────────────────
const Duration kRequestTimeout = Duration(seconds: 15);

// ─── Secure-storage keys ──────────────────────────────────────────────────────
const String kJwtKey       = 'jwt_token';
const String kUserIdKey    = 'user_id';
const String kUserNameKey  = 'user_name';
const String kUserEmailKey = 'user_email';

// ─── User-facing error strings ───────────────────────────────────────────────
const String kNetworkError = 'Network error. Please check your connection and try again.';
const String kServerError  = 'Something went wrong. Please try again later.';
