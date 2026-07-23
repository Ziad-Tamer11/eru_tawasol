# شرح تفصيلي — Core Infrastructure
## AI Connect / ERU Tawasol — Flutter Frontend

---

# جدول المحتويات

1. [نظرة عامة على طبقة الـ Infrastructure](#1-نظرة-عامة)
2. [Storage Layer — طبقة التخزين المزدوجة](#2-storage-layer)
3. [Network Layer — Dio + Interceptors + Errors](#3-network-layer)
4. [SessionCubit — مصدر الحقيقة للـ Auth State](#4-sessioncubit)
5. [Service Locator — GetIt وترتيب التسجيل](#5-service-locator)
6. [GoRouter — الـ Routing الكامل](#6-gorouter)
7. [SettingsCubit — Theme + Locale](#7-settingscubit)
8. [Theme System — الألوان والـ Theme](#8-theme-system)
9. [Localization — Arabic & English](#9-localization)
10. [AnnouncementChangeNotifier — Event Bus](#10-announcementchangenotifier)
11. [AuthFlowService — First Login Logic](#11-authflowservice)
12. [خريطة التدفق الكاملة من `main()` للـ HomeView](#12-خريطة-التدفق-من-main-للـ-homeview)

---

# 1. نظرة عامة

الـ Core Infrastructure هي كل الكود الذي تعتمد عليه جميع الـ features ولكنه لا ينتمي لأي feature بعينه. هي "عظام" التطبيق:

```
core/
├── errors/
│   └── network_exception.dart      ← تحويل Dio errors لرسائل مقروءة
├── events/
│   └── announcement_change_notifier.dart  ← event bus بين الشاشات
├── extensions/
│   └── context_ext.dart            ← BuildContext extensions (colors, sizes)
├── localization/
│   ├── app_localizations.dart      ← abstract class + delegate
│   ├── app_localizations_ar.dart   ← النسخة العربية
│   └── app_localizations_en.dart   ← النسخة الإنجليزية
├── network/
│   ├── api_constants.dart          ← كل الـ API endpoints في مكان واحد
│   ├── auth_interceptor.dart       ← JWT injection + 401 handling
│   └── dio_client.dart             ← إعداد Dio الوحيد
├── services/
│   ├── auth_flow_service.dart      ← قرار ما بعد الـ Login
│   ├── local_storage_services.dart ← SharedPreferences (غير حساس)
│   ├── secure_storage_service.dart ← FlutterSecureStorage (JWT tokens)
│   └── service_locator.dart        ← GetIt setup
├── session/
│   ├── app_role.dart               ← enum لدور المستخدم
│   ├── session_cubit.dart          ← global auth state
│   └── session_state.dart          ← Initial / Authenticated / Unauthenticated
├── settings/
│   └── cubit/
│       ├── settings_cubit.dart     ← theme + locale management
│       └── settings_state.dart
├── design/
│   ├── app_radius.dart             ← border radius tokens
│   ├── app_shadows.dart            ← box shadow tokens
│   └── app_spacing.dart            ← spacing tokens
├── theme/
│   ├── app_colors.dart             ← كل الألوان + context_ext export
│   ├── app_text_styles.dart        ← text styles tokens
│   └── app_theme.dart              ← ThemeData light + dark
└── utils/
    └── app_router.dart             ← GoRouter configuration
```

---

# 2. Storage Layer — طبقة التخزين المزدوجة

التطبيق يستخدم **مخزنين مختلفين** لأغراض مختلفة، وهذا قرار أمني مهم:

| المخزن | الـ Package | الاستخدام | مستوى الأمان |
|--------|------------|-----------|--------------|
| `SecureStorageService` | `flutter_secure_storage` | JWT token، userId، userType | مشفر (AES على Android، Keychain على iOS) |
| `LocalStorageService` | `shared_preferences` | isLoggedIn، rememberMe، email، theme، locale، onboarding | غير مشفر (plain text) |

## 2.1 `SecureStorageService` — الأكثر أماناً

```dart
class SecureStorageService {
  // المفاتيح كـ static const — لا أرقام سحرية (magic strings) في الكود
  static const _keyAccessToken = 'access_token';
  static const _keyUserId      = 'user_id';
  static const _keyUserType    = 'user_type';

  const SecureStorageService(this._storage);
  final FlutterSecureStorage _storage;
}
```

### إعداد Android في `setupServiceLocator()`:

```dart
const secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
);
```

`encryptedSharedPreferences: true` يُجبر Android على استخدام `EncryptedSharedPreferences` بدلاً من الـ SharedPreferences العادية. هذا يُشفر البيانات بمفتاح يُحفظ في Android Keystore.

### API المتاح:

```dart
// Token
Future<void> saveAccessToken(String token) → _storage.write(key: _keyAccessToken, value: token)
Future<String?> getAccessToken()            → _storage.read(key: _keyAccessToken)
Future<void> deleteAccessToken()

// Identity
Future<void> saveUserId(int userId)         → يُحفظ كـ String
Future<int?> getUserId()                    → يُقرأ ويُحول لـ int بـ int.tryParse
Future<void> saveUserType(String typeCode)  // 'ST', 'DR', 'TA', 'ADM'
Future<String?> getUserType()

// Cleanup
Future<void> clearAll()                     → _storage.deleteAll() — يُستدعى عند الـ logout
Future<bool> hasToken()                     → token != null && token.isNotEmpty
```

**لماذا `getUserId()` يُعيد `int?` وليس `String?`؟**

الـ ID دائماً يُستخدم كـ int في الـ API calls. بدلاً من إجراء `int.parse()` في عشرات الأماكن، نُجري التحويل مرة واحدة هنا. `int.tryParse` (وليس `int.parse`) لأن `null` قد يُعيد مشكلة إذا الـ storage فارغ.

## 2.2 `LocalStorageService` — البيانات غير الحساسة

```dart
class LocalStorageService {
  static const _keyRememberMe       = 'rememberMe';
  static const _keyEmail            = 'savedEmail';
  static const _keyIsLoggedIn       = 'isLoggedIn';
  static const _keyHasSeenOnboarding = 'hasSeenOnboarding';
  static const _keyThemeMode        = 'themeMode';
  static const _keyLocale           = 'locale';
  
  // مفتاح per-user لحالة تغيير كلمة المرور الأولى
  static String _keyPasswordChanged(int userId) => 'password_changed_$userId';
}
```

### المجموعات المتاحة:

**Remember Me** — للـ Login screen:
```dart
saveRememberMe(bool value)
getRememberMe()       → bool (default: false)
saveEmail(String)
getSavedEmail()       → String (default: '')
clearSavedEmail()
```

**Session** — هل المستخدم "مسجل دخول دائم"؟:
```dart
saveIsLoggedIn(bool)
getIsLoggedIn()       → bool (default: false)
clearIsLoggedIn()
```

**First Login** — per-user key:
```dart
savePasswordChanged(userId: int, value: bool)
getPasswordChanged(int userId)  → bool (default: false)
```

**لماذا `password_changed_$userId` وليس مفتاح ثابت؟**

لو كان المفتاح ثابتاً (`password_changed`)، وتسجّل مستخدم آخر على نفس الجهاز، سيقرأ علامة المستخدم الأول ويتخطى شاشة تغيير كلمة المرور بشكل خاطئ. الـ per-user key يعزل كل مستخدم.

**Onboarding**:
```dart
saveHasSeenOnboarding(bool)
getHasSeenOnboarding()  → bool (default: false)
```

**Theme + Locale** — يُستخدمان من `SettingsCubit`:
```dart
saveThemeMode(ThemeMode mode)   // يُحفظ كـ mode.name ('light', 'dark', 'system')
getThemeMode()                  → ThemeMode (default: ThemeMode.light)

saveLocale(Locale locale)       // يُحفظ كـ locale.languageCode ('ar', 'en')
getLocale()                     → Locale (default: Locale('en'))
```

## 2.3 الفرق الجوهري بين المخزنين

```
SecureStorage  →  "لا يجب أن يقرأه أحد غير التطبيق"
                  JWT token إذا سُرق → يمكن الوصول للـ API
                  userId/userType → بيانات هوية حساسة

LocalStorage   →  "مريح للقراءة من أي مكان"
                  ThemeMode مثلاً ليس سراً
                  isLoggedIn لا يكفي وحده للـ authentication
                  email محفوظ للـ UX فقط
```

**قاعدة**: أي شيء يمكن استخدامه للوصول للـ backend = SecureStorage. أي شيء يُحسّن الـ UX فقط = LocalStorage.

---

# 3. Network Layer — Dio + Interceptors + Errors

## 3.1 `ApiConstants` — سجل الـ Endpoints

```dart
class ApiConstants {
  ApiConstants._();  // private constructor — لا يمكن إنشاء instance

  static const String baseUrl = 'http://10.0.2.2:8000';
  //  10.0.2.2 = localhost من داخل Android emulator (يُحيلك لجهاز الكمبيوتر)
  //  http://alfred-dell.local:8000 للـ physical device على نفس الشبكة

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  // receiveTimeout أكبر لأن Quiz generation يأخذ وقتاً من Gemini AI
}
```

### Static Methods للـ Dynamic Endpoints:

```dart
// endpoints تأخذ parameters
static String studentMaterials(int userId) => '/materials/student/$userId';
static String chatHistory(int userId1, int userId2) => '/chat/history/$userId1/$userId2';
static String chatPin(int partnerId) => '/chat/pin/$partnerId';

// WebSocket URLs — تحويل http → ws تلقائي
static String wsChat(int userId) =>
    '${baseUrl.replaceFirst('http://', 'ws://')}/chat/ws/$userId';
static String wsAnnouncements(int userId) =>
    '${baseUrl.replaceFirst('http://', 'ws://')}/announcements/ws/$userId';
```

**لماذا method بدلاً من String template؟**

- Type safety: الـ compiler يتحقق من نوع `userId` وليس مجرد string interpolation
- سهولة التغيير: لو تغير الـ endpoint pattern، تغيره في مكان واحد
- قابلية الاختبار: يمكن اختبار الـ method بمعطيات مختلفة

## 3.2 `DioClient` — الـ HTTP Client الوحيد

```dart
class DioClient {
  DioClient(SecureStorageService storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
        
        // ← هذا القرار الأهم في إعداد Dio
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _dio.interceptors.add(AuthInterceptor(storage));
  }

  late final Dio _dio;
  Dio get dio => _dio;
}
```

### `validateStatus: (status) => status < 500` — لماذا؟

Dio's السلوك الافتراضي: أي status code >= 400 يُعامَل كـ `DioException` ويذهب لـ `onError` في الـ interceptors.

بـ `validateStatus`:
- 200-499 → يمر كـ Response عادية (يذهب لـ `onResponse`)
- 500+ → `DioException` (يذهب لـ `onError`)

**لماذا نريد 4xx كـ Response وليس Error؟**

لأن `AuthInterceptor` يحتاج يرى 401 في `onResponse` لكي يتعامل معه بشكل خاص. لو كان 401 يذهب لـ `onError` فقط، سيكون الـ handling أصعب وأكثر تكراراً.

## 3.3 `AuthInterceptor` — حارس كل Request

```dart
class AuthInterceptor extends Interceptor {
  const AuthInterceptor(this._storage);
  final SecureStorageService _storage;
  
  // ── onRequest: حقن الـ JWT Token ─────────────────────────────────────────
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    
    // هذه الـ endpoints لا تحتاج token (قبل تسجيل الدخول)
    final publicPaths = {
      ApiConstants.login,
      ApiConstants.forgotPassword,
      ApiConstants.verifyOtp,
      ApiConstants.resetPassword,
    };
    
    if (!publicPaths.contains(options.path)) {
      final token = await _storage.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    
    handler.next(options);  // أكمل الـ request
  }
  
  // ── onResponse: اكتشاف 401 ────────────────────────────────────────────────
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // validateStatus < 500 يجعل 401 يصل هنا كـ response عادية
    if (response.statusCode == 401) {
      _handleExpiredSession();
    }
    handler.next(response);
  }
  
  // ── onError: للـ 500+ errors ───────────────────────────────────────────────
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _handleExpiredSession();
    }
    handler.next(err);
  }
  
  // ── معالجة انتهاء الـ Session ─────────────────────────────────────────────
  void _handleExpiredSession() {
    _storage.clearAll();                     // 1. امسح الـ JWT من SecureStorage
    LocalStorageService().clearIsLoggedIn(); // 2. امسح isLoggedIn من LocalStorage
    getIt<SessionCubit>().clear();           // 3. أطلق SessionUnauthenticated
    // GoRouter في HomeView يسمع SessionUnauthenticated → يُوجه للـ Login تلقائياً
  }
}
```

### تدفق كل Request:

```
كود الـ Feature يُرسل API call
    ↓
DioClient.dio (BaseOptions: baseUrl, timeouts, validateStatus)
    ↓
AuthInterceptor.onRequest
    ├── public path? → لا تُضف token
    └── protected path? → أضف "Authorization: Bearer {jwt}"
    ↓
Backend
    ↓
إذا status < 500 → AuthInterceptor.onResponse
    ├── 200-399: handler.next(response) → الكود يستلم Response
    ├── 401: _handleExpiredSession() + handler.next(response) → الكود يستلم 401 ويُعالجه
    └── 400, 403, 404, 422: handler.next(response) → الكود يستلم Response

إذا status >= 500 → AuthInterceptor.onError
    └── 5xx: handler.next(err) → DioException يُرمى
```

## 3.4 `NetworkException` — تحويل الأخطاء لرسائل مقروءة

```dart
class NetworkException implements Exception {
  const NetworkException(this.message);
  final String message;

  @override
  String toString() => message;  // cubits تستخدم e.toString() مباشرة

  factory NetworkException.fromDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('Connection timed out...');
      
      case DioExceptionType.connectionError:
        return const NetworkException('Cannot reach the server...');
      
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      
      case DioExceptionType.cancel:
        return const NetworkException('Request was cancelled.');
      
      default:
        return NetworkException(e.message ?? 'An unexpected error occurred.');
    }
  }
  
  // تحويل HTTP status codes لرسائل
  static NetworkException _fromResponse(Response? response) {
    if (response == null) return const NetworkException('Empty server response.');
    
    // FastAPI ترجع {"detail": "..."} — نستخرجه
    final data = response.data;
    String? detail;
    if (data is Map<String, dynamic>) {
      final raw = data['detail'];
      if (raw is String) detail = raw;
      if (raw is List && raw.isNotEmpty) {
        // Pydantic validation errors = List of {msg: "..."}
        final first = raw.first;
        if (first is Map) detail = first['msg']?.toString();
      }
    }
    
    switch (response.statusCode) {
      case 400: return NetworkException(detail ?? 'Bad request.');
      case 401: return NetworkException(detail ?? 'Invalid email or password.');
      case 403: return NetworkException(detail ?? 'Access denied.');
      case 404: return NetworkException(detail ?? 'Resource not found.');
      case 409: return NetworkException(detail ?? 'Conflict with existing data.');
      case 422: return NetworkException(detail ?? 'Validation error.');
      case 429: return NetworkException(detail ?? 'Too many requests. Please wait.');
      case 500:
      case 502:
      case 503: return NetworkException(detail ?? 'Server error. Please try again.');
      default:  return NetworkException(detail ?? 'Unexpected error (${response.statusCode}).');
    }
  }
}
```

### أين يُستخدم؟

في كل **datasource** (الحد بين الـ network والتطبيق):

```dart
// مثال في ChatRemoteDatasource:
try {
  final response = await _dio.get('/chat/conversations');
  return (response.data['conversations'] as List).map(ChatConversation.fromJson).toList();
} on DioException catch (e) {
  throw NetworkException.fromDioError(e);  // ← تحويل هنا
}
```

**لماذا في الـ datasource وليس في الـ repo أو الـ cubit؟**

- الـ datasource هو الوحيد الذي يتعامل مع Dio مباشرة
- الـ repo و الـ cubit لا يعرفان شيئاً عن Dio — يتلقيان `Exception` عادية
- السبب: `NetworkException.toString()` = `message` مباشرة، لذا `e.toString()` في الـ cubit يُعطي الرسالة المقروءة

---

# 4. SessionCubit — مصدر الحقيقة للـ Auth State

## 4.1 `SessionState` — الحالات الثلاث

```dart
sealed class SessionState {}

// حالة البداية — قبل التحقق من الـ storage
final class SessionInitial extends SessionState {}

// مستخدم مسجل دخول — الـ role و الـ userId متاحان
final class SessionAuthenticated extends SessionState {
  final AppRole role;     // student / doctor / teachingAssistant / admin
  final int userId;
}

// لا session — يجب تسجيل الدخول
final class SessionUnauthenticated extends SessionState {}
```

## 4.2 `AppRole` — أدوار المستخدمين

```dart
// app_role.dart
enum AppRole {
  student,
  doctor,
  teachingAssistant,
  admin;

  static AppRole fromTypeCode(String code) {
    switch (code) {
      case 'ST':  return AppRole.student;
      case 'DR':  return AppRole.doctor;
      case 'TA':  return AppRole.teachingAssistant;
      case 'ADM': return AppRole.admin;
      default:    return AppRole.student;  // fallback آمن
    }
  }
}
```

## 4.3 `SessionCubit` — المتحكم الرئيسي

```dart
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._storage) : super(SessionInitial());
  final SecureStorageService _storage;
  
  // ── 1. استعادة الـ Session من الـ Storage (عند بدء التطبيق) ──────────────
  Future<void> restoreFromStorage() async {
    final typeCode = await _storage.getUserType();
    final userId   = await _storage.getUserId();
    
    if (typeCode == null || userId == null) {
      emit(SessionUnauthenticated());
      return;
    }
    emit(SessionAuthenticated(
      role:   AppRole.fromTypeCode(typeCode),
      userId: userId,
    ));
  }
  
  // ── 2. تهيئة Session بعد Login ناجح ─────────────────────────────────────
  void initFromAuth({required String typeCode, required int userId}) {
    emit(SessionAuthenticated(
      role:   AppRole.fromTypeCode(typeCode),
      userId: userId,
    ));
  }
  
  // ── 3. مسح الـ Session عند Logout ────────────────────────────────────────
  void clear() => emit(SessionUnauthenticated());
  // ملاحظة: مسح الـ Storage يتم في AuthRepo.logout() — هذا فقط يمسح الذاكرة
}
```

## 4.4 كيف يتحكم الـ SessionCubit في كل التطبيق؟

`SessionCubit` يُسجَّل في `getIt` ويُوفَّر في **جذر** شجرة الـ widgets:

```dart
// في main.dart أو app.dart:
BlocProvider(
  create: (_) => getIt<SessionCubit>(),
  child: MaterialApp.router(...),
)
```

بذلك أي widget في أي مكان يمكنه:
```dart
context.read<SessionCubit>().state  // قراءة الحالة
context.watch<SessionCubit>().state // الاستماع للتغييرات
```

### دورة حياة الـ Session:

```
بدء التطبيق
    ↓ SplashCubit.init()
    ↓ SessionCubit.restoreFromStorage()
    ├── وجد token+userId → SessionAuthenticated → HomeView
    └── لا يوجد → SessionUnauthenticated → OnBoarding أو Login

Login ناجح
    ↓ LoginCubit
    ↓ SessionCubit.initFromAuth(typeCode, userId)
    → SessionAuthenticated → HomeView

401 Response (token منتهي)
    ↓ AuthInterceptor._handleExpiredSession()
    ↓ SessionCubit.clear()
    → SessionUnauthenticated
    ↓ HomeViewBody يسمع SessionUnauthenticated
    → pushReplacement(LoginView)

Logout
    ↓ ProfileCubit.logout()
    ↓ AuthRepo.logout() (server blacklist + storage clear)
    ↓ SessionCubit.clear()
    → SessionUnauthenticated → LoginView
```

---

# 5. Service Locator — GetIt وترتيب التسجيل

## 5.1 لماذا GetIt؟

GetIt هو **service locator** (وليس dependency injection framework كامل). يُحل مشكلة واحدة: كيف تُنشئ instance واحدة من service وتُوفرها لكل الكود؟

البدائل:
- **Singletons بـ static**: يصعب الاختبار، coupling صلب
- **Provider/InheritedWidget**: مناسب للـ UI، غير مناسب للـ Services خارج شجرة الـ Widgets
- **GetIt**: خفيف، يعمل خارج شجرة الـ Widgets، مناسب جداً للـ Services

## 5.2 `setupServiceLocator()` — ترتيب التسجيل

```dart
final getIt = GetIt.instance;  // Global instance

Future<void> setupServiceLocator() async {
  // ── 1. Storage (أولاً — كل شيء يعتمد عليه) ──────────────────────────────
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final storageService = SecureStorageService(secureStorage);
  getIt.registerSingleton<SecureStorageService>(storageService);

  // ── 2. Network (يعتمد على Storage لقراءة الـ JWT) ────────────────────────
  final dioClient = DioClient(storageService);
  getIt.registerSingleton<DioClient>(dioClient);

  // ── 3. Auth (يعتمد على Network + Storage) ────────────────────────────────
  final authDatasource = AuthRemoteDatasource(dio: dioClient.dio, storage: storageService);
  getIt.registerSingleton<AuthRemoteDatasource>(authDatasource);
  getIt.registerSingleton<AuthRepo>(AuthRepoImpl(authDatasource));

  // ── 4. Profile ────────────────────────────────────────────────────────────
  final profileDatasource = ProfileRemoteDatasource(dioClient.dio);
  getIt.registerSingleton<ProfileRemoteDatasource>(profileDatasource);
  getIt.registerSingleton<ProfileRepo>(ProfileRepoImpl(profileDatasource));

  // ── 5. Session (يعتمد على Storage — لا يعتمد على Network) ───────────────
  getIt.registerSingleton<SessionCubit>(SessionCubit(storageService));

  // ── 6. Course ─────────────────────────────────────────────────────────────
  final courseDatasource = CourseRemoteDatasource(dio: dioClient.dio, storage: storageService);
  getIt.registerSingleton<CourseRemoteDatasource>(courseDatasource);
  getIt.registerSingleton<CourseRepo>(CourseRepoImpl(courseDatasource));

  // ── 7. Chat (يشمل WebSocket + Audio) ─────────────────────────────────────
  final chatDatasource = ChatRemoteDatasource(dio: dioClient.dio, storage: storageService);
  getIt.registerSingleton<ChatRemoteDatasource>(chatDatasource);
  getIt.registerSingleton<ChatRepo>(ChatRepoImpl(chatDatasource));
  getIt.registerSingleton<ChatWebSocketService>(ChatWebSocketService(storageService));
  getIt.registerSingleton<VoiceRecorderService>(VoiceRecorderService());
  getIt.registerSingleton<AudioPlayerService>(AudioPlayerService());

  // ── 8. Events (قبل Announcements — AnnouncementWsService قد يُطلق events) ─
  getIt.registerSingleton<AnnouncementChangeNotifier>(AnnouncementChangeNotifier());

  // ── 9. Announcements ──────────────────────────────────────────────────────
  final announDs = AnnounRemoteDatasource(dioClient.dio);
  getIt.registerSingleton<AnnounRepo>(AnnounRepoImpl(announDs));
  getIt.registerSingleton<AnnouncementWsService>(AnnouncementWsService(storageService));

  // ── 10. Assignments ───────────────────────────────────────────────────────
  getIt.registerSingleton<AssignmentRepo>(AssignmentRepoImpl(AssignmentRemoteDatasource(dioClient.dio)));

  // ── 11. Quiz (AI) ─────────────────────────────────────────────────────────
  getIt.registerSingleton<QuizRepo>(QuizRepoImpl(QuizRemoteDatasource(dioClient.dio)));

  // ── 12. Settings (Theme + Language) — مستقل تماماً ──────────────────────
  getIt.registerSingleton<SettingsCubit>(SettingsCubit(LocalStorageService()));
}
```

## 5.3 `registerSingleton` vs `registerLazySingleton`

| النوع | التهيئة | الاستخدام |
|-------|---------|-----------|
| `registerSingleton` | فوراً عند التسجيل | للـ services التي يجب أن تكون جاهزة قبل أول استخدام |
| `registerLazySingleton` | عند أول `getIt<T>()` | للـ services الثقيلة التي قد لا تُستخدم دائماً |

هذا التطبيق يستخدم `registerSingleton` لكل شيء — لأن الـ `setupServiceLocator()` يُستدعى مرة واحدة في `main()` قبل `runApp()`.

## 5.4 كيف يُستخدم `getIt`؟

```dart
// في أي مكان في الكود (ليس شرطاً أن يكون داخل widget tree)
final repo = getIt<ChatRepo>();
final wsService = getIt<ChatWebSocketService>();
final sessionCubit = getIt<SessionCubit>();

// في البناء عبر BlocProvider:
BlocProvider(
  create: (_) => CoursesCubit(getIt<CourseRepo>())..loadForRole(role),
  child: ...,
)
```

---

# 6. GoRouter — الـ Routing الكامل

## 6.1 لماذا GoRouter وليس Navigator مباشرة؟

| الميزة | GoRouter | Navigator مباشرة |
|--------|---------|-----------------|
| Deep linking | نعم | يحتاج كود إضافي |
| Web URLs | نعم | لا |
| Type-safe routes | نعم (بـ constants) | لا |
| Back button handling | تلقائي | يدوي |
| State restoration | نعم | يحتاج جهد |

## 6.2 `AppRouter` — كل الـ Routes

```dart
class AppRouter {
  // Constants للـ paths — لا magic strings في الكود
  static const kLoginView                = '/loginView';
  static const kOnBoardingView           = '/onBoardingView';
  static const kHomeView                 = '/homeView';
  static const kProfileView              = '/profileView';
  static const kChangePasswordView       = '/changePasswordView';
  static const kForgetPasswordView       = '/forgetPasswordView';
  static const kOtpView                  = '/otpView';
  static const kResetPasswordView        = '/resetPasswordView';
  static const kAddAnnouncementView      = '/addAnnouncementView';
  static const kAnnouncementDetailsView  = '/announcementDetailsView';
  static const kCourseDetailsView        = '/courseDetailsView';
  static const kContentDetailsView       = '/contentDetailsView';
  static const kFirstLoginChangePasswordView = '/firstLoginChangePasswordView';
  static const kQuizView                 = '/quizView';

  static final GoRouter router = GoRouter(
    routes: [
      // ── Root: Splash ────────────────────────────────────────────────────
      GoRoute(path: '/', builder: (context, state) => SplashView()),
      
      // ── Auth Flow ────────────────────────────────────────────────────────
      GoRoute(path: kOnBoardingView, builder: (_, __) => OnBoardingView()),
      GoRoute(path: kLoginView, builder: (_, __) => const LoginView()),
      GoRoute(path: kForgetPasswordView, builder: (_, __) => const ForgetPasswordView()),
      
      // OTP: يستلم email عبر state.extra
      GoRoute(
        path: kOtpView,
        builder: (context, state) => OtpView(email: state.extra as String),
      ),
      
      // Reset Password: يستلم resetToken عبر state.extra
      GoRoute(
        path: kResetPasswordView,
        builder: (context, state) => ResetPasswordView(resetToken: state.extra as String),
      ),
      
      // First Login Change Password: يستلم userId عبر state.extra
      GoRoute(
        path: kFirstLoginChangePasswordView,
        builder: (context, state) => ChangePasswordView(
          mode: ChangePasswordMode.firstLogin,
          userId: state.extra as int?,
        ),
      ),
      
      // ── Main App ────────────────────────────────────────────────────────
      GoRoute(path: kHomeView, builder: (_, __) => HomeView()),
      GoRoute(path: kProfileView, builder: (_, __) => const ProfileView()),
      GoRoute(path: kChangePasswordView, builder: (_, __) => const ChangePasswordView()),
      
      // ── Announcement ─────────────────────────────────────────────────────
      GoRoute(
        path: kAddAnnouncementView,
        builder: (context, state) {
          final extra = state.extra;
          // يدعم مرور AddAnnounArgs (للتعديل) أو AnnounRole القديم (للإنشاء)
          if (extra is AddAnnounArgs) {
            return AddAnnounView(role: extra.role, announcementToEdit: extra.announcementToEdit);
          }
          return AddAnnounView(role: extra as AnnounRole);
        },
      ),
      GoRoute(
        path: kAnnouncementDetailsView,
        builder: (context, state) => AnnounDetailsView(
          announcement: state.extra as Announcement,
        ),
      ),
      
      // ── Course ───────────────────────────────────────────────────────────
      GoRoute(
        path: kCourseDetailsView,
        builder: (context, state) => CourseDetailsView(args: state.extra as CourseDetailsArgs),
      ),
      
      // ── Content Details (shared view) ────────────────────────────────────
      GoRoute(
        path: kContentDetailsView,
        builder: (context, state) => ContentDetailsView(item: state.extra as ContentDisplayItem),
      ),
      
      // ── Quiz ─────────────────────────────────────────────────────────────
      GoRoute(
        path: kQuizView,
        builder: (context, state) => QuizView(args: state.extra as QuizArgs),
      ),
    ],
  );
}
```

## 6.3 `state.extra` — تمرير البيانات بين الشاشات

GoRouter يُوفر `state.extra` لتمرير أي `Object` عند الـ navigation:

```dart
// الإرسال:
context.push(AppRouter.kOtpView, extra: 'user@example.com');
context.push(AppRouter.kQuizView, extra: QuizArgs(fileId: 42, lectureTitle: 'Chapter 3'));
context.go(AppRouter.kFirstLoginChangePasswordView, extra: userId);

// الاستقبال:
state.extra as String    // email
state.extra as QuizArgs  // quiz args
state.extra as int?      // userId
```

**لماذا `extra` بدلاً من query parameters؟**

Query parameters (`?id=42`) تكون مرئية في الـ URL وتُحفظ في الـ history. `extra` لا تظهر في الـ URL ويمكنها حمل objects كاملة (مثل `Announcement` model بكل بياناتها).

## 6.4 `context.go` vs `context.push`

```dart
context.go('/homeView')    // يستبدل كل الـ stack — لا يوجد back button
context.push('/profileView') // يضيف فوق الـ stack — يوجد back button
Navigator.push(...)        // قديم، يُستخدم فقط للـ PrivateChatView (يحتاج await للـ pop result)
```

---

# 7. SettingsCubit — Theme + Locale

## 7.1 `SettingsState`

```dart
class SettingsState extends Equatable {
  final ThemeMode themeMode;  // light / dark / system
  final Locale locale;        // ar / en

  const SettingsState({
    this.themeMode = ThemeMode.light,  // default: فاتح
    this.locale = const Locale('en'),  // default: إنجليزي
  });

  SettingsState copyWith({ThemeMode? themeMode, Locale? locale}) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
  );

  @override
  List<Object?> get props => [themeMode, locale];  // Equatable للمقارنة
}
```

## 7.2 `SettingsCubit`

```dart
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._storage) : super(const SettingsState());
  final LocalStorageService _storage;

  // يُستدعى في main() قبل runApp()
  Future<void> loadSettings() async {
    final themeMode = await _storage.getThemeMode();
    final locale    = await _storage.getLocale();
    emit(SettingsState(themeMode: themeMode, locale: locale));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.saveThemeMode(mode);  // 1. احفظ أولاً
    emit(state.copyWith(themeMode: mode));  // 2. ثم حدّث الـ UI
  }

  Future<void> setLocale(Locale locale) async {
    await _storage.saveLocale(locale);
    emit(state.copyWith(locale: locale));
  }
}
```

## 7.3 كيف يُطبَّق على التطبيق؟

في الـ `MaterialApp.router`:

```dart
BlocBuilder<SettingsCubit, SettingsState>(
  builder: (context, settings) => MaterialApp.router(
    routerConfig: AppRouter.router,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: settings.themeMode,     // ← يُطبَّق هنا
    locale: settings.locale,           // ← يُطبَّق هنا
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ),
)
```

كل تغيير في `SettingsCubit` يُعيد بناء `MaterialApp.router` فقط — Flutter يُعيد render التطبيق كاملاً بالـ theme/locale الجديد تلقائياً.

---

# 8. Theme System — الألوان والـ Theme

## 8.1 `AppColors` — Single Source of Truth للألوان

```dart
abstract class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary      = Color(0xff003096);  // أزرق داكن (pre-login)
  static const Color accent       = Color(0xff3D6FFF);  // أزرق فاتح (post-login)
  
  // ── Light Surface ──────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xffF0F4FF);  // خلفية فاتحة
  static const Color surfaceLight    = Colors.white;        // كروت/حوارات
  
  // ── Dark Surface ───────────────────────────────────────────────────────────
  static const Color backgroundDark1 = Color(0xff000D24);  // خلفية داكنة جداً
  static const Color surfaceDark     = Color(0xff0A0E1A);  // كروت داكنة
  
  // ── Status ─────────────────────────────────────────────────────────────────
  static const Color success = Color(0xff10B981);
  static const Color error   = Color(0xffFF4757);
  static const Color warning = Color(0xffF59E0B);
  
  // ── Chat ───────────────────────────────────────────────────────────────────
  static const Color sentBubble     = primary;        // فقاعة الرسالة المُرسلة
  static const Color receivedBubble = Color(0xffF1F5F9);  // فقاعة الرسالة المستلمة
  
  // ── Role Colors ────────────────────────────────────────────────────────────
  static const Color roleStudent = Color(0xff2563EB);  // أزرق
  static const Color roleDoctor  = Color(0xff7C3AED);  // بنفسجي
  static const Color roleAdmin   = Color(0xffDC2626);  // أحمر
}
```

**ملاحظة مهمة**: `AppColors` هي `abstract` — لا يمكن إنشاء instance منها. كل الألوان `static const` لأنها ثوابت لا تتغير.

## 8.2 `context_ext.dart` — Adaptive Colors

المشكلة: يوجد light mode و dark mode. كيف يختار كل widget اللون المناسب تلقائياً؟

الحل: BuildContext extension يُعطيك اللون الصحيح بناءً على الـ ThemeMode الحالي:

```dart
extension ContextExt on BuildContext {
  // هل الوضع الحالي داكن؟
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // ── Adaptive Colors ──────────────────────────────────────────────────────

  /// خلفية الصفحات
  Color get colorBackground =>
      isDark ? AppColors.backgroundDark1 : AppColors.backgroundLight;

  /// خلفية الكروت والـ sheets
  Color get colorSurface =>
      isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

  /// خلفية الكروت المرفوعة (مستوى إضافي)
  Color get colorSurfaceCard =>
      isDark ? AppColors.surfaceDarkCard : AppColors.surfaceLight;

  /// خلفية حقول الإدخال
  Color get colorInputBg =>
      isDark ? AppColors.fieldDark : AppColors.inputBgLight;

  /// نص رئيسي
  Color get colorTextPrimary =>
      isDark ? AppColors.textOnDark : AppColors.textPrimary;

  /// نص ثانوي
  Color get colorTextSecondary =>
      isDark ? const Color(0xff8B9DC3) : AppColors.textSecondary;

  /// حدود الـ containers
  Color get colorBorder =>
      isDark ? const Color(0xff1E2A40) : AppColors.borderLight;
  
  // ── Screen Info ──────────────────────────────────────────────────────────
  Size get screenSize    => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get bottomInset => MediaQuery.viewInsetsOf(this).bottom;
  bool get isTablet      => screenWidth >= 600;
  
  // ── Helpers ──────────────────────────────────────────────────────────────
  void hideKeyboard() => FocusScope.of(this).unfocus();
}
```

### الاستخدام في الكود:

```dart
// بدلاً من:
color: isDark ? AppColors.backgroundDark1 : AppColors.backgroundLight,

// تكتب:
color: context.colorBackground,

// أو في Scaffold:
Scaffold(backgroundColor: context.colorBackground, ...)
```

## 8.3 `AppTheme` — ThemeData

```dart
abstract class AppTheme {
  
  // ── Dark Theme (pre-login screens: splash, onboarding, auth) ──────────────
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: AppColors.accent,       // في dark mode: accent (أزرق فاتح)
      surface: AppColors.surfaceDark,
      ...
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark1,
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    
    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surfaceDark,
      elevation: 0,
      scrolledUnderElevation: 0,  // لا يتغير لون الـ AppBar عند الـ scroll
    ),
    
    // ElevatedButton
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        minimumSize: const Size(double.infinity, 52),  // كل الزرار full-width بـ 52px height
      ),
    ),
    
    // Card
    cardTheme: CardThemeData(
      color: AppColors.surfaceDarkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlarge),
      margin: EdgeInsets.zero,  // المسافات تُتحكم فيها يدوياً
    ),
    ...
  );

  // ── Light Theme (post-login: home, chat, courses, profile) ────────────────
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,    // في light mode: primary (أزرق داكن)
      secondary: AppColors.accent,
      surface: AppColors.surfaceLight,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    ...
  );
}
```

**لماذا داكن للـ pre-login وفاتح للـ post-login؟**

قرار تصميمي: شاشات ما قبل الدخول (Splash, Onboarding, Login) تُعطي إحساساً بالعمق والجدية بالخلفية الداكنة. شاشات التطبيق الرئيسية فاتحة للقراءة الطويلة والاستخدام اليومي.

لكن الـ ThemeMode الفعلي يتحكم فيه المستخدم عبر `SettingsCubit`. ما سبق هو القيم الافتراضية.

---

# 9. Localization — Arabic & English

## 9.1 كيف تعمل الـ Localization في Flutter؟

Flutter يستخدم نظام `Localizations` المدمج:
1. تُعرّف `LocalizationsDelegate` الذي يعرف كيف يُحمّل ترجمات كل لغة
2. `MaterialApp` يأخذ قائمة الـ delegates والـ locales المدعومة
3. أي widget يستطيع الوصول للترجمات عبر `AppLocalizations.of(context)`

## 9.2 `AppLocalizations` — الـ Abstract Class

```dart
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  // الطريقة الوحيدة للوصول للترجمات
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  // الـ Delegate الذي يعرف كيف يُحمّل الترجمات
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // قائمة الـ Delegates المطلوبة (تشمل Material و Cupertino)
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,   // تواريخ، أرقام Material
    GlobalCupertinoLocalizations.delegate,  // iOS style
    GlobalWidgetsLocalizations.delegate,    // اتجاه النص (RTL/LTR)
  ];

  // اللغات المدعومة
  static const List<Locale> supportedLocales = [
    Locale('ar'),  // Arabic
    Locale('en'),  // English
  ];

  // ── كل الـ Strings كـ abstract getters ──────────────────────────────────
  String get appName;
  String get login;
  String get logout;
  String get announcements;
  String get courses;
  String get chat;
  // ... (200+ string)
  
  // ── Strings مع parameters ────────────────────────────────────────────────
  String quizScore(int correct, int total);
  // en: "{correct} / {total} Correct"
  // ar: "{correct} / {total} صحيح"
  
  String noUsersFoundFor(String query);
  // en: 'No users found for "{query}"'
  
  String conversations(int count);
  // en: "{count} conversations"
  
  String visibleToStudentsIn(String parts);
  // en: "Visible to students in {parts}"
}
```

## 9.3 `_AppLocalizationsDelegate` — من يُحمّل الترجمات؟

```dart
class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    // SynchronousFuture: لا await، فوري — لأن الترجمات compile-time constants
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
  // false: لا داعي لإعادة تحميل الترجمات — هي ثوابت
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }
  throw FlutterError('Unsupported locale: $locale');
}
```

## 9.4 الاستخدام في الكود

```dart
// في أي widget:
final l10n = AppLocalizations.of(context);

Text(l10n.login)             // 'Login' / 'تسجيل الدخول'
Text(l10n.announcements)     // 'Announcements' / 'الإعلانات'
Text(l10n.quizScore(8, 10))  // '8 / 10 Correct' / '8 / 10 صحيح'
```

## 9.5 دعم RTL — Arabic Layout

عند تغيير اللغة للعربية، `GlobalWidgetsLocalizations.delegate` يُخبر Flutter باتجاه النص RTL. Flutter تلقائياً:
- يُعكس اتجاه `Row` و `ListView` و `Column` ذات اتجاه
- يُعكس `Padding.left/right` → `Padding.start/end`
- يُغير `TextDirection` لكل الـ text

لذلك استخدام `EdgeInsets.symmetric` و `Padding.only(start/end)` بدلاً من `left/right` يضمن عمل RTL صحيح.

---

# 10. AnnouncementChangeNotifier — Event Bus

## 10.1 المشكلة التي يحلها

عندما يكون المستخدم في شاشتين في نفس الوقت (مثلاً: `CourseDetailsView` و `AnnounDetailsView` مفتوحتان على الـ navigation stack)، كيف تُخبر شاشة الأخرى بتغيير؟

**الخيارات**:
- Stream مشترك: معقد، يحتاج cleanup
- GetIt singleton: يعمل ولكن ليس reactive
- ChangeNotifier: خفيف، reactive، موجود في Flutter نفسه ← **الاختيار المثالي**

## 10.2 التطبيق

```dart
class AnnouncementChangeNotifier extends ChangeNotifier {
  // الحالة الحالية للحدث — فقط واحد منها غير null في كل وقت
  Announcement? _replaced;
  String?       _deletedId;
  String?       _markedReadId;
  Announcement? _added;

  Announcement? get replaced     => _replaced;
  String?       get deletedId    => _deletedId;
  String?       get markedReadId => _markedReadId;
  Announcement? get added        => _added;

  void notifyReplace(Announcement ann) {
    _replaced    = ann;
    _deletedId   = null;  // امسح الباقي
    _markedReadId = null;
    _added       = null;
    notifyListeners();    // ← يُخبر كل المستمعين
  }

  void notifyDelete(String id) {
    _deletedId   = id;
    _replaced    = null;
    _markedReadId = null;
    _added       = null;
    notifyListeners();
  }

  void notifyMarkRead(String id) {
    _markedReadId = id;
    _replaced    = null;
    _deletedId   = null;
    _added       = null;
    notifyListeners();
  }

  void notifyNew(Announcement ann) {
    _added       = ann;
    _replaced    = null;
    _deletedId   = null;
    _markedReadId = null;
    notifyListeners();
  }
}
```

**لماذا نمسح الباقي عند كل notify؟**

لأن الـ `ChangeNotifier.notifyListeners()` يُخبر المستمع بأن "شيئاً تغيّر" — لا يُحدد ماذا. المستمع سيقرأ كل الـ getters. لو لم نمسح القيم القديمة، قد يُعالج المستمع حدثاً قديماً عند كل تغيير جديد.

## 10.3 كيف يُستخدم؟

**المُرسِل** (مثلاً AnnounDetailsView بعد التعديل):

```dart
// تعديل إعلان
await repo.updateAnnouncement(updated);
cubit.replaceAnnouncement(updated);  // تحديث محلي في AnnounDetailsView
getIt<AnnouncementChangeNotifier>().notifyReplace(updated);  // أخبر بقية الشاشات
```

**المستمع** (مثلاً CourseDetailsBody):

```dart
@override
void initState() {
  super.initState();
  getIt<AnnouncementChangeNotifier>().addListener(_onAnnouncementChanged);
}

void _onAnnouncementChanged() {
  if (!mounted) return;
  final notifier = getIt<AnnouncementChangeNotifier>();
  final cubit = context.read<CourseDetailsCubit>();

  if (notifier.deletedId != null) {
    cubit.removeContent(notifier.deletedId!);
  } else if (notifier.replaced != null) {
    cubit.updateAnnouncementContent(notifier.replaced!);
  } else if (notifier.markedReadId != null) {
    cubit.localMarkAnnouncementRead(notifier.markedReadId!);
  }
}

@override
void dispose() {
  getIt<AnnouncementChangeNotifier>().removeListener(_onAnnouncementChanged);
  super.dispose();
}
```

**الشاشات التي تستمع**:
- `CourseDetailsBody` — لتحديث المحتوى عند تعديل إعلان من شاشة التفاصيل
- `AnnounViewBody` — لتحديث القائمة عند تعديل/حذف إعلان من شاشة التفاصيل

---

# 11. AuthFlowService — First Login Logic

## 11.1 المشكلة

عندما يدخل مستخدم لأول مرة، الـ backend يُعطيه كلمة مرور مؤقتة (`isTemporaryPassword: true`). يجب إجباره على تغييرها قبل دخول التطبيق.

لكن هناك تعقيد: إذا خرج ثم رجع، لا يجب إجباره مجدداً (هو غير كلمة المرور بالفعل). يحتاج الكود لتتبع هذا.

## 11.2 التطبيق

```dart
class AuthFlowService {
  const AuthFlowService(this._storage);
  final LocalStorageService _storage;

  /// يُحدد إلى أين يذهب المستخدم بعد الـ Login
  Future<String> resolvePostLoginRoute(AuthUserModel user) async {
    // لو backend قال "ليس مؤقتاً" → مباشرة للـ Home
    if (!user.isTemporaryPassword) return AppRouter.kHomeView;
    
    // لو مؤقت، لكن المستخدم غيّره من قبل على هذا الجهاز → مباشرة للـ Home
    final alreadyChanged = await _storage.getPasswordChanged(user.userId);
    if (alreadyChanged) return AppRouter.kHomeView;
    
    // مؤقت ولم يُغير بعد → شاشة تغيير كلمة المرور الإجبارية
    return AppRouter.kFirstLoginChangePasswordView;
  }

  /// يُسجَّل بعد تغيير كلمة المرور بنجاح
  Future<void> markPasswordChanged(int userId) =>
      _storage.savePasswordChanged(userId: userId, value: true);
}
```

## 11.3 تدفق أول تسجيل دخول

```
LoginCubit.login()
    ↓ Backend response: {isTemporaryPassword: true, userId: 42}
    ↓ AuthFlowService.resolvePostLoginRoute(user)
        ↓ user.isTemporaryPassword = true
        ↓ getPasswordChanged(42) = false (أول مرة)
        → return kFirstLoginChangePasswordView
    ↓ LoginListener
    → context.go(kFirstLoginChangePasswordView, extra: 42)

ChangePasswordView (mode: firstLogin, PopScope: canPop = false)
    ↓ المستخدم يغيّر كلمة المرور
    ↓ AuthFlowService.markPasswordChanged(42) → localStorage
    → context.go(kHomeView)

تسجيل دخول مرة ثانية بنفس المستخدم:
    ↓ AuthFlowService.resolvePostLoginRoute(user)
        ↓ user.isTemporaryPassword = true (الـ backend لا يعرف بعد)
        ↓ getPasswordChanged(42) = true ← من الـ localStorage
        → return kHomeView ← تخطي شاشة التغيير
```

---

# 12. خريطة التدفق الكاملة من `main()` للـ HomeView

## 12.1 `main()` — ترتيب التهيئة

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();  // 1. تهيئة Flutter engine

  await setupServiceLocator();  // 2. تسجيل كل الـ services في GetIt

  // 3. تحميل الإعدادات المحفوظة (theme + locale) قبل runApp
  await getIt<SettingsCubit>().loadSettings();

  runApp(const MyApp());  // 4. بدء التطبيق
}
```

**لماذا `loadSettings()` قبل `runApp()`؟**

لو أطلقنا التطبيق بـ default theme ثم غيّرناه في `initState`، سيرى المستخدم وميضاً (flash) من الـ light mode قبل تطبيق الـ dark mode. تحميل الإعدادات أولاً يضمن أن أول frame يُرسم بالـ theme الصحيح.

## 12.2 `MyApp` — جذر شجرة الـ Widgets

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SessionCubit>()),    // Auth state
        BlocProvider.value(value: getIt<SettingsCubit>()),   // Theme + Locale
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) => MaterialApp.router(
          routerConfig: AppRouter.router,          // GoRouter
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,           // من SettingsCubit
          locale: settings.locale,                 // من SettingsCubit
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }
}
```

## 12.3 التدفق الكامل من بدء التطبيق

```
main()
    ├── WidgetsFlutterBinding.ensureInitialized()
    ├── setupServiceLocator()
    │   ├── SecureStorageService   (Singleton)
    │   ├── DioClient              (Singleton)
    │   ├── AuthRepo               (Singleton)
    │   ├── ProfileRepo            (Singleton)
    │   ├── SessionCubit           (Singleton)
    │   ├── CourseRepo             (Singleton)
    │   ├── ChatRepo + WS          (Singletons)
    │   ├── AnnouncementChangeNotifier (Singleton)
    │   ├── AnnounRepo + WS        (Singletons)
    │   ├── QuizRepo               (Singleton)
    │   └── SettingsCubit          (Singleton)
    ├── SettingsCubit.loadSettings()
    │   └── LocalStorage → ThemeMode + Locale
    └── runApp(MyApp())

MyApp
    └── MultiBlocProvider [SessionCubit, SettingsCubit]
        └── MaterialApp.router
            ├── theme: light | dark | system (من SettingsCubit)
            ├── locale: ar | en (من SettingsCubit)
            └── routerConfig: AppRouter.router
                └── '/' → SplashView

SplashView (3 ثوانٍ animation)
    └── SplashCubit.init()
        ├── LocalStorage.getHasSeenOnboarding()
        │   └── false → OnBoardingView (أول مرة)
        ├── LocalStorage.getIsLoggedIn()
        │   └── false → LoginView
        └── SessionCubit.restoreFromStorage()
            ├── SecureStorage.getUserType() + getUserId()
            ├── found → SessionAuthenticated → HomeView
            └── not found → SessionUnauthenticated → LoginView

HomeView
    └── BlocConsumer<SessionCubit>
        ├── SessionAuthenticated → BNB بـ role-appropriate tabs
        └── SessionUnauthenticated → pushReplacement(LoginView)
            (يحدث لو AuthInterceptor أطلق SessionCubit.clear() بسبب 401)
```

---

## ملخص طبقات الـ Infrastructure وعلاقاتها

```
┌─────────────────────────────────────────────────────────────┐
│                       Presentation Layer                    │
│          Widgets ← BlocProvider ← Cubits                    │
└────────────────────────┬────────────────────────────────────┘
                         │ getIt<Repo>()
┌────────────────────────▼────────────────────────────────────┐
│                      Domain Layer                           │
│                  Repos (interfaces)                         │
└────────────────────────┬────────────────────────────────────┘
                         │ DioClient.dio
┌────────────────────────▼────────────────────────────────────┐
│                      Data Layer                             │
│  Datasources → NetworkException → API Response → Models     │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│                   Infrastructure Layer                      │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ DioClient    │  │SessionCubit  │  │ SettingsCubit    │  │
│  │ + Interceptor│  │(global auth) │  │ (theme + locale) │  │
│  └──────┬───────┘  └──────┬───────┘  └────────┬─────────┘  │
│         │                 │                    │            │
│  ┌──────▼─────────────────▼────────────────────▼─────────┐  │
│  │                    GetIt (service_locator)            │  │
│  └───────────────────────────────────────────────────────┘  │
│         │                 │                    │            │
│  ┌──────▼───────┐  ┌──────▼───────┐  ┌────────▼─────────┐  │
│  │ DioClient    │  │SecureStorage │  │ LocalStorage     │  │
│  │ (HTTP/WS)    │  │ (JWT tokens) │  │ (prefs/settings) │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              AppRouter (GoRouter)                    │   │
│  │  '/' → Splash → OnBoarding/Login/Home               │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  AppColors · AppTheme · context_ext · AppLocalizations│  │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

*الملف يُغطي كل طبقة الـ Infrastructure: Storage المزدوج، Network layer مع Interceptors، SessionCubit كـ global auth state، GetIt كـ service locator، GoRouter، SettingsCubit للـ theme والـ locale، نظام الألوان والـ theme، الـ localization، AnnouncementChangeNotifier كـ event bus، وAuthFlowService لمنطق أول تسجيل دخول.*
