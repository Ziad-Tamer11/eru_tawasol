# شرح تفصيلي — Splash · Onboarding · Home
### AI Connect — ERU Tawasol

> **الهدف من الملف ده:** إنك إنت والتيم تبقوا عارفين كل سطر كود وكل قرار اتعمل في الـ 3 features دول — ليه اتعمل كده، إيه البديل، وإيه الفرق.

---

## فهرس المحتوى

1. [نظرة عامة على البنية قبل ما نبدأ](#1-نظرة-عامة-على-البنية-قبل-ما-نبدأ)
2. [Core Files المرتبطة بالـ 3 Features](#2-core-files-المرتبطة-بالـ-3-features)
3. [Feature 1 — Splash](#3-feature-1--splash)
4. [Feature 2 — Onboarding](#4-feature-2--onboarding)
5. [Feature 3 — Home](#5-feature-3--home)
6. [الـ Flow الكامل من أول ما التطبيق بيفتح](#6-الـ-flow-الكامل-من-أول-ما-التطبيق-بيفتح)

---

## 1. نظرة عامة على البنية قبل ما نبدأ

### إزاي التطبيق بيبدأ؟

أول حاجة بتحصل لما حد بيفتح التطبيق هي ملف `main.dart`. خليني أشرحه سطر سطر:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
```
**ليه السطر ده؟**
Flutter بيبدأ الـ widget tree بعد ما `main()` تخلص. لو إنت عايز تعمل حاجة `async` قبل ما الـ UI يظهر (زي Firebase أو SharedPreferences)، لازم تقول لـ Flutter "استني متحركش"، وده بالظبط اللي `ensureInitialized()` بتعمله. من غيره هتاخد exception.

```dart
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```
بيشغل Firebase. التطبيق عنده `firebase_core` و `firebase_auth` — مش بيستخدمهم للـ login لكن Firebase موجود للمستقبل (Push Notifications). الـ `options` جاية من `firebase_options.dart` (ملف auto-generated من Firebase Console).

```dart
  await setupServiceLocator();
```
ده أهم سطر في `main()`. بيبني كل الـ singletons بتاعة التطبيق. يعني بعد السطر ده، أي حاجة تقول `getIt<SessionCubit>()` هتلاقيها. شرحه الكامل في Section 2.

```dart
  await getIt<SettingsCubit>().loadSettings();
```
بيجيب الـ theme والـ language اللي المستخدم اختارهم من قبل (محفوظين في SharedPreferences). لازم يتعمل ده **قبل** `runApp()` عشان أول frame في التطبيق يظهر بالسيتنج الصح — مش يظهر بالـ default الأول وبعدين يتغير.

```dart
  runApp(const AiEruTawasol());
}
```
بيشغل التطبيق. من هنا الـ Flutter framework يبدأ يبني الـ widget tree.

---

### كلاس `AiEruTawasol`

```dart
class AiEruTawasol extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SessionCubit>()),
        BlocProvider.value(value: getIt<SettingsCubit>()),
      ],
```
**ليه `BlocProvider.value` مش `BlocProvider`؟**
الفرق بينهم مهم جداً:
- `BlocProvider(create: (_) => MyCubit())` — بيعمل الـ Cubit وبيقفله لما الـ widget يتشال من الشجرة.
- `BlocProvider.value(value: existingCubit)` — بيوفر Cubit اتعمل قبل كده، ومش بيقفله. إحنا عايزين كده لأن `SessionCubit` و `SettingsCubit` اتعملوا في `setupServiceLocator()` وعايزينهم يفضلوا شغالين طول عمر التطبيق.

**ليه في الـ Root؟**
`SessionCubit` بيحتاجه HomeView، ProfileView، AnnounView، ChatView — يعني كل الـ features. لو حطيناه جوه feature واحدة، الـ features التانية مش هتوصله. بنحطه في الـ root عشان يكون accessible في أي مكان في الشجرة بـ `context.read<SessionCubit>()`.

```dart
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) => MaterialApp.router(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: settings.locale,
```
الـ `BlocBuilder` ده بيلف الـ `MaterialApp` بأكملها. لما المستخدم يغير الـ theme من الـ Profile، `SettingsCubit` بيعمل emit لـ state جديدة، الـ BlocBuilder ده بيعيد بناء الـ `MaterialApp` بالـ themeMode الجديد — وعلى الطول كل التطبيق بيتغير theme من غير ما تحتاج تعمل أي حاجة تانية.

```dart
          routerConfig: AppRouter.router,
```
بيربط التطبيق بـ GoRouter. من هنا، أول route هو `/` = `SplashView`. يعني أول ما التطبيق يفتح، Flutter بيروح لـ `/` ويعرض `SplashView`.

---

## 2. Core Files المرتبطة بالـ 3 Features

### `AppColors` — `lib/core/theme/app_colors.dart`

ملف بيعرف كل ألوان التطبيق كـ `static const`. 

**ليه `static const` مش variables عادية؟**
`const` في Dart يعني الـ value اتحسبت وقت الـ compilation مش وقت الـ runtime. ده أسرع وبيوفر memory.

**الألوان المهمة للـ 3 features دول:**

| الاسم | القيمة | استخدامه في |
|-------|--------|-------------|
| `backgroundDark1` | `#000D24` | Splash background + Onboarding background |
| `backgroundDark2` | `#001440` | Gradient stop |
| `primaryDark` | `#001E6B` | Gradient stop |
| `accent` | `#3D6FFF` | Logo glow + Page indicator + Loader dots |
| `accentLight` | `#4A7AFF` | Button gradient |
| `accentGradientEnd` | `#A8C8FF` | Title text gradient (ShaderMask) |
| `primary` | `#003096` | Home BNB active color |
| `textOnDark` | `white` | كل النصوص على الخلفية الداكنة |

**الـ Context Extension:**
الملف ده بيعمل `export` للـ `context_ext.dart`:
```dart
export 'package:ai_eru_tawasol/core/extensions/context_ext.dart';
```
يعني لما أي widget يعمل `import 'app_colors.dart'`، بياخد معاه تلقائياً الـ `context.colorSurface`، `context.colorBackground` وكل الـ extensions — من غير ما يعمل import منفصل.

---

### `context_ext.dart` — `lib/core/extensions/context_ext.dart`

```dart
extension ContextExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get colorBackground =>
      isDark ? AppColors.backgroundDark1 : AppColors.backgroundLight;

  Color get colorSurface =>
      isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
```

**إيه ده ولماذا؟**
بدل ما كل widget يكتب:
```dart
Theme.of(context).brightness == Brightness.dark
    ? AppColors.backgroundDark1
    : AppColors.backgroundLight
```
بنكتب بس:
```dart
context.colorBackground
```

**ليه مش استخدمنا `Theme.of(context).colorScheme.surface` مباشرة؟**
لأن Flutter's built-in color scheme مش بيدينا الألوان بتاعتنا بالظبط — اللي إحنا محددينها في `AppColors`. بدل كده، بنعمل extension بيقرأ الـ `isDark` flag ويرجع الـ color الصح منا.

---

### `AppSpacing` — `lib/core/design/app_spacing.dart`

```dart
abstract class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  // ...
  static const Widget h4 = SizedBox(height: 4);
  static const Widget h8 = SizedBox(height: 8);
  // ...
  static const Widget w8 = SizedBox(width: 8);
```

**ليه `abstract class` مش `class` عادي؟**
عشان نمنع حد يعمل `AppSpacing()`. الكلاس ده مش مفروض يتعمل منه instances — هو بس مكان لنحط فيه الـ constants.

**ليه استخدمنا `SizedBox` constants بدل ما نكتب `SizedBox(height: 8)` في كل مكان؟**
لأن `const` constructor زي `SizedBox(height: 8)` كل مرة بتكتبه بتعمل object جديد في الـ compile time. لما بتعمل `AppSpacing.h8` فإنت بتستخدم نفس الـ object المحفوظ في الـ memory — أكفأ ومع الـ const widgets مش بتتعمل rebuild. أيضاً لو غيرت الـ spacing في مكان واحد (الـ constant نفسه) كل التطبيق بيتغير.

---

### `AppRadius` — `lib/core/design/app_radius.dart`

```dart
abstract class AppRadius {
  static const BorderRadius xsmall = BorderRadius.all(Radius.circular(4));
  static const BorderRadius xlarge = BorderRadius.all(Radius.circular(16));
  static const BorderRadius circular = BorderRadius.all(Radius.circular(999));
  static const BorderRadius bottomSheet = BorderRadius.vertical(top: Radius.circular(20));
  static const BorderRadius messageSent = BorderRadius.only(
    topLeft: Radius.circular(14),
    topRight: Radius.circular(14),
    bottomLeft: Radius.circular(14),
    bottomRight: Radius.circular(4),  // ← الركن الأسفل يمين بيبان "queue tail"
  );
```

**الفكرة:** بدل ما كل developer يكتب `BorderRadius.circular(16)` في كل مكان وبعدين يخرب لما الديزاين يتغير، في مكان واحد بيتحكم فيه كل الأشكال.

الـ `messageSent` و `messageReceived` presets بيعملوا الشكل المعروف لـ chat bubbles — الطرف الأسفل الأقرب للمرسل بيكون حاد (radius صغير) والباقي مدور.

---

### `AppShadows` — `lib/core/design/app_shadows.dart`

```dart
static List<BoxShadow> get soft => [BoxShadow(color: Colors.black.withValues(alpha: 0.05), ...)];
static List<BoxShadow> get card => [BoxShadow(color: Colors.black.withValues(alpha: 0.055), ...)];
static List<BoxShadow> get primaryGlow => [BoxShadow(color: AppColors.primary.withValues(alpha: 0.22), ...)];

static List<BoxShadow> colorGlow(Color color, {double alpha = 0.18}) => [
  BoxShadow(color: color.withValues(alpha: alpha), blurRadius: 20, offset: Offset(0, 6)),
];
```

**ليه `withValues(alpha: ...)` مش `.withOpacity(...)`؟**
في Flutter الجديد (3.x)، `.withOpacity()` اتـ deprecated في بعض السياقات وبيحذر منها. `.withValues(alpha: ...)` هو الـ API الجديد والأنضف.

**الـ `colorGlow` method:** بتاخد color وبتعمل glow بيه. ده بيستخدم في content badges لما كل نوع (PDF، image، assignment) عنده لونه الخاص — بنعمل glow بنفس اللون.

---

### `AppTextStyles` — `lib/core/theme/app_text_styles.dart`

```dart
abstract class AppTextStyles {
  static TextStyle get heading1 => GoogleFonts.plusJakartaSans(
    fontSize: 28, fontWeight: FontWeight.w700, height: 1.25,
  );
  static TextStyle get display => GoogleFonts.plusJakartaSans(
    fontSize: 36, fontWeight: FontWeight.w700, height: 1.15,
  );
```

**ليه `get` methods مش `static const`؟**
`TextStyle` مش `const` في Dart لأن `GoogleFonts.plusJakartaSans()` بيعمل object في الـ runtime. استخدام `get` بيخلي الـ style يتعمل عند أول استخدام.

**ليه Plus Jakarta Sans؟**
خط عصري، واضح، بيشتغل كويس مع الأرقام والنصوص الأكاديمية، وعنده أوزان كتير (400→800) بتديك flexibility في الديزاين.

**الـ `height`:** ده الـ line height. `height: 1.25` يعني ارتفاع السطر = 1.25 × حجم الـ font. الأكبر بيديك مسافة أكبر بين الأسطر وده بيساعد في القراءة.

---

### `SecureStorageService` — `lib/core/services/secure_storage_service.dart`

```dart
class SecureStorageService {
  static const _keyAccessToken = 'access_token';
  static const _keyUserId = 'user_id';
  static const _keyUserType = 'user_type';

  const SecureStorageService(this._storage);
  final FlutterSecureStorage _storage;

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _keyAccessToken, value: token);

  Future<String?> getAccessToken() => _storage.read(key: _keyAccessToken);

  Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAll() => _storage.deleteAll();
}
```

**ليه `flutter_secure_storage` مش `SharedPreferences` للـ token؟**
الـ token هو الـ "مفتاح الدخول" للتطبيق. لو حد وصل ليه، يقدر يتظاهر بأنك إنت وييجي يعمل requests. `SharedPreferences` بيحفظ البيانات في ملف نص عادي ممكن أي app تانية تاكله (على الأجهزة المكسورة). `FlutterSecureStorage`:
- على **Android**: بيستخدم `EncryptedSharedPreferences` مع `AES-256` encryption، المفتاح محفوظ في الـ Android Keystore (hardware-backed على الأجهزة المدعومة).
- على **iOS**: بيحفظ في الـ Keychain — OS-level sandbox مش أي app تانية تقدر تاكله.

**الـ `_key` constants:** بدل ما نكتب `'access_token'` في كل مكان (وإحتمال نغلط في الكتابة)، عندنا constant واحد. لو محتاجين نغير الاسم بعدين، بنغيره في مكان واحد.

---

### `LocalStorageService` — `lib/core/services/local_storage_services.dart`

```dart
class LocalStorageService {
  static const _keyIsLoggedIn = 'isLoggedIn';
  static const _keyHasSeenOnboarding = 'hasSeenOnboarding';
  static const _keyRememberMe = 'rememberMe';

  Future<void> saveIsLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, value);
  }

  static String _keyPasswordChanged(int userId) => 'password_changed_$userId';
```

**ليه `SharedPreferences` هنا مش SecureStorage؟**
البيانات دي مش sensitive. إن المستخدم شاف الـ onboarding أو لا، أو إن هو logged in أو لا — دي معلومات عادية مش محتاجة encryption. استخدام `SecureStorage` لكل حاجة زيادة في complexity بدون سبب.

**الـ `_keyPasswordChanged(int userId)`:**
```dart
static String _keyPasswordChanged(int userId) => 'password_changed_$userId';
```
بدل ما يكون key ثابت `'password_changed'`، بنربطه بالـ userId. ليه؟ لو جهاز واحد فيه أكتر من مستخدم (ممكن في البيت)، كل مستخدم عنده flag منفصلة. لو استخدمنا key ثابت، المستخدم التاني هيلاقي الـ flag متعملة من المستخدم الأول وهيتخطى شاشة تغيير الباسورد الإلزامي بالغلط.

---

### `SessionCubit` — `lib/core/session/session_cubit.dart`

```dart
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._storage) : super(SessionInitial());
  final SecureStorageService _storage;

  Future<void> restoreFromStorage() async {
    final typeCode = await _storage.getUserType();
    final userId = await _storage.getUserId();
    if (typeCode == null || userId == null) {
      emit(SessionUnauthenticated());
      return;
    }
    emit(SessionAuthenticated(role: AppRole.fromTypeCode(typeCode), userId: userId));
  }

  void initFromAuth({required String typeCode, required int userId}) {
    emit(SessionAuthenticated(role: AppRole.fromTypeCode(typeCode), userId: userId));
  }

  void clear() => emit(SessionUnauthenticated());
}
```

**الـ States:**
```dart
sealed class SessionState {}
final class SessionInitial extends SessionState {}
final class SessionAuthenticated extends SessionState {
  final AppRole role;
  final int userId;
}
final class SessionUnauthenticated extends SessionState {}
```

**ليه `sealed`؟**
`sealed class` في Dart يمنع إنشاء subclasses من خارج الملف. يعني مفيش حد يقدر يعمل `class SessionWhatever extends SessionState` في ملف تاني. ده بيضمن إن الـ switch statement على الـ states تكون **exhaustive** — يعني الـ compiler بيتأكد إنك handle كل الـ cases:
```dart
switch (state) {
  case SessionInitial(): ...
  case SessionAuthenticated(): ...
  case SessionUnauthenticated(): ...
  // لو فاتت case، الـ compiler هيعملك error
}
```

**الـ 3 methods:**

1. `restoreFromStorage()` — بتتـ call من `SplashView`. بتقرأ من الـ SecureStorage، لو لاقت data بتعمل emit `SessionAuthenticated`، لو ملاقتش بتعمل `SessionUnauthenticated`.

2. `initFromAuth()` — بتتـ call فوراً بعد الـ login الناجح من `LoginCubit`. مش بتروح تقرأ من الـ storage تاني — الـ data متاحة جوه الـ response الجاي من الـ server.

3. `clear()` — بتتـ call عند الـ logout أو لما الـ AuthInterceptor يشوف 401. بسيطة: emit `SessionUnauthenticated`.

---

### `AppRouter` — `lib/core/utils/app_router.dart`

```dart
class AppRouter {
  static const kLoginView = '/loginView';
  static const kHomeView = '/homeView';
  // ... كل الـ routes

  static final GoRouter router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => SplashView()),
      GoRoute(path: kLoginView, builder: (context, state) => const LoginView()),
      GoRoute(path: kHomeView, builder: (context, state) => HomeView()),
      GoRoute(
        path: kOtpView,
        builder: (context, state) => OtpView(email: state.extra as String),
      ),
```

**ليه GoRouter مش Navigator.push؟**
`Navigator.push` هو **imperative navigation** — إنت بتقول "ادفع الشاشة دي فوق الشاشة الحالية". مشكلته:
- صعب تعمل deep links (روابط بتفتح شاشة معينة جوه التطبيق).
- الـ back stack بتتحكم فيه يدوياً.
- مفيش مكان مركزي تشوف فيه كل الـ routes.

`GoRouter` هو **declarative navigation** — بتعرف routes كـ tree، وبتقول `context.go('/homeView')` وهو بيتحكم في الـ stack. كمان بيدعم الـ web URLs ولو الـ project اتحول لـ Flutter Web.

**`state.extra`:**
GoRouter بيسمح إنك تبعت object مع الـ navigation:
```dart
context.push(AppRouter.kOtpView, extra: 'user@eru.edu.eg');
// في الـ route builder:
OtpView(email: state.extra as String)
```
البديل كان query parameters (`/otp?email=user@...`) بس دي محدودة — مش تقدر تبعت objects معقدة زي `Announcement` أو `CourseDetailsArgs`. الـ `extra` يقبل أي `Object?`.

---

## 3. Feature 1 — Splash

### بنية الـ Folders

```
lib/features/splash/
└── presentation/
    └── view/
        ├── splash_view.dart           ← الـ screen الرئيسية
        └── widgets/
            ├── splash_view_body.dart  ← كل الـ logic والـ animations
            ├── splash_background.dart ← الخلفية المتدرجة مع الـ glow circles
            ├── splash_logo_icon.dart  ← الـ icon المتدرج مع الـ rings
            ├── splash_app_name.dart   ← اسم التطبيق مع الـ gradient text
            └── splash_loader.dart     ← الـ 3 dots animation
```

**ليه مفيش `data/` folder في splash؟**
الـ Splash مش محتاج API calls أو models. كل اللي بيعمله هو يشغل animations ويقرر يروح فين بناءً على معلومات محفوظة محلياً. مفيش حاجة تستدعي layer للـ data.

**ليه مفيش Cubit في splash؟**
الـ Splash مش عنده "state" معقد. بيشغل animation، بيستنى، بيقرأ من storage، وبيروح. ده يعمله `StatefulWidget` عادي أبسط بكتير من Cubit. لو استخدمنا Cubit هنا كنا هنزود complexity من غير سبب.

---

### `splash_view.dart`

```dart
class SplashView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.backgroundDark1,  // #000D24
      body: SplashViewBody(),
    );
  }
}
```

**إيه الدور بتاعه؟**
مجرد wrapper. بيحط الـ `Scaffold` بلون الخلفية الداكن وبيحط فيه `SplashViewBody`.

**ليه `backgroundColor` محددة على الـ Scaffold؟**
لأن الـ `SplashBackground` بيعمل fade in (opacity من 0 إلى 1). لو الـ Scaffold background كانت بيضاء، هيبان وميض أبيض لحظة ما التطبيق يفتح قبل ما الـ animation تبدأ. بتحديد نفس اللون الداكن كـ background للـ Scaffold، الـ fade in يبدأ من نفس اللون ومش بيبان فيه أي transition مفاجئة.

**ليه `StatelessWidget` مش `StatefulWidget`؟**
لأن `SplashView` نفسها مش عندها state — مش بتتغير. كل الـ state والـ animations موجودة في `SplashViewBody`.

---

### `splash_view_body.dart`

ده أهم ملف في الـ Splash feature. بيعمل حاجتين: يشغل الـ animations، ويقرر navigation.

#### الـ Class Definition

```dart
class _SplashViewBodyState extends State<SplashViewBody>
    with SingleTickerProviderStateMixin {
```

**`SingleTickerProviderStateMixin` إيه ده؟**
الـ `AnimationController` في Flutter محتاج **vsync** — ده موفر للـ "نبضات" اللي الـ animation بتتحرك عليها (كل frame). الـ vsync مربوط بالـ screen refresh rate (عادة 60fps أو 120fps). `SingleTickerProviderStateMixin` بيضيف للـ class ده القدرة إنه يكون vsync provider لـ **controller واحد بس**. لو عندك كنت محتاج أكتر من controller، كنت هتستخدم `TickerProviderStateMixin`.

**ليه الـ vsync مهم؟**
من غير vsync، الـ animation ممكن تعمل frames لما الشاشة مش شايفاها (مثلاً لما التطبيق في الـ background) وده waste للـ battery والـ CPU.

---

#### إعداد الـ Animations

```dart
void _setupAnimations() {
  _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
```

كل الـ 6 animations بتشتغل على **controller واحد**. الـ controller زي "عقرب ساعة" بيمشي من 0.0 إلى 1.0 في 1600ms. كل animation بتحدد `Interval` — الجزء من الـ timeline اللي هي بتشتغل فيه.

```dart
  _bgOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    ),
  );
```

**إيه الـ Tween؟**
`Tween<double>(begin: 0.0, end: 1.0)` — بيقول "انتقل من 0 لـ 1". لكن بنفسه ما بيعملش animation. لما بتربطه بـ `CurvedAnimation`، بياخد value الـ controller الحالية ويحولها.

**إيه الـ Interval؟**
`Interval(0.0, 0.35)` يعني "اشتغلي من 0% لـ 35% من الـ timeline". لما الـ controller يكون عند 0.0, animation قيمتها 0.0. لما يكون عند 0.35، قيمتها 1.0. بعد 0.35، بتفضل عند 1.0.

**إيه الـ `Curves.easeOut`؟**
بدل انتقال خطي (linear)، الـ `easeOut` بتبدأ سريعة وبتتباطأ في النهاية — أكثر طبيعية للعين البشرية.

**الـ 6 Animations والـ Timeline:**

```
Timeline (0ms → 1600ms):
│
├─ 0ms→560ms   : _bgOpacity    0.0→1.0 (الخلفية تظهر)
│
├─ 240ms→880ms : _logoScale    0.6→1.0 easeElasticOut (اللوجو يتضخم بـ bounce)
├─ 240ms→720ms : _logoOpacity  0.0→1.0 (اللوجو يظهر)
│
├─ 640ms→1152ms: _nameSlide    (0,0.4)→(0,0) easeOutCubic (الاسم ينزل من فوق)
├─ 640ms→1088ms: _nameOpacity  0.0→1.0 (الاسم يظهر)
│
└─ 1152ms→1600ms: _loaderOpacity 0.0→1.0 (الـ dots تظهر)
```

**ليه `elasticOut` للـ Logo Scale؟**
`elasticOut` بتعمل تأثير "spring" — اللوجو بينزل أكبر من حجمه الأصلي شوية وبعدين يرجع لحجمه الصح. ده بيدي إحساس الـ "pop in" الجميل.

**ليه مش عملنا 6 AnimationControllers؟**
أكتر controllers = أكتر complexity في الـ sync بينهم + استهلاك أكبر للـ memory. بـ controller واحد وـ Intervals، كل حاجة متزامنة تلقائياً.

---

#### منطق الـ Navigation

```dart
Future<void> _navigate() async {
  await Future.delayed(const Duration(milliseconds: 2600));
  if (!mounted) return;
```

**ليه 2600ms مش 1600ms؟**
الـ animation بتخلص في 1600ms، لكن إحنا عايزين المستخدم يشوف الشاشة شوية بعد ما الـ animations تخلص. الـ 1000ms الإضافية هي وقت "الـ breathing" — بيديك feeling إن في إحساس تأمل في الشاشة مش إنها بتفتح وبتقفل فوراً.

**`if (!mounted) return;` — ليه؟**
لو المستخدم عمل hot restart للتطبيق أو التطبيق اتقفل أثناء الـ `Future.delayed`، الـ `State` object بيتـ dispose. لو حاولت تـ navigate بعد كده (تستخدم `context`) هتاخد error. `mounted` بترجع `true` لو الـ widget لسه موجود في الـ tree.

```dart
  final local = LocalStorageService();
  final secure = getIt<SecureStorageService>();

  final hasSeenOnboarding = await local.getHasSeenOnboarding();
  final hasToken = await secure.hasToken();
  final isLoggedIn = await local.getIsLoggedIn();
```

**ليه 3 checks وليس check واحد؟**

| Check | ليه محتاجينه؟ |
|-------|--------------|
| `hasSeenOnboarding` | لو `false`، المستخدم لازم يشوف الـ onboarding الأول |
| `hasToken` | لو `true`، في session قديمة محفوظة |
| `isLoggedIn` | لو `false` مع `hasToken = true`، المستخدم كان logged in بدون "Remember Me" |

```dart
  if (hasToken && isLoggedIn) {
    await getIt<SessionCubit>().restoreFromStorage();
    context.go(AppRouter.kHomeView);
  } else {
    if (hasToken) await secure.clearAll();  // امسح الـ token الـ stale
    context.go(hasSeenOnboarding
        ? AppRouter.kLoginView
        : AppRouter.kOnBoardingView);
  }
```

**الـ Scenario الصعب — `hasToken && !isLoggedIn`:**
المستخدم سجل دخول من غير ما يضغط "Remember Me". التطبيق اتغلق. الـ token اتحفظ في الـ SecureStorage (ده طبيعي)، لكن `isLoggedIn` = false. في الحالة دي، إحنا مش عايزين نستعيد الـ session — المستخدم ما طلبش ده. فبنمسح الـ token (`secure.clearAll()`) وبنبعته للـ Login.

**ليه `context.go` مش `context.push`؟**
`go` بتبدل الـ route الحالية (زي replace). `push` بتضيف route فوق الحالية في الـ stack. من الـ Splash مش عايزين المستخدم يقدر يرجع للـ Splash بضغط الـ back button — فـ `go` هو الصح.

---

#### الـ Build Method

```dart
@override
Widget build(BuildContext context) {
  return AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _bgOpacity,
            child: const SplashBackground(),
          ),
```

**ليه `AnimatedBuilder`؟**
`AnimatedBuilder` بيعيد بناء الـ widget tree كل ما الـ `_controller` يتحدث (كل frame). الـ `builder` parameter بتاخد الـ context والـ child — الـ child هو جزء الـ widget tree اللي مش بيتغير مع الـ animation ومش محتاج يتبني من جديد (هنا هو `null` لأن كل حاجة بتتغير).

**ليه `FadeTransition` مش `Opacity`؟**
`Opacity(opacity: value)` بيعيد رسم الـ widget كله في كل frame — ده يعني الـ GPU شغال وكمان الـ CPU. `FadeTransition` بيستخدم الـ compositor layer في الـ GPU مباشرة ومش محتاج يعيد رسم الـ widget — أسرع بكتير وأكفأ للـ battery.

**نفس المنطق مع `ScaleTransition` و `SlideTransition`** — كلهم compositor-based مش CPU-based.

```dart
          Column(
            children: [
              const Spacer(flex: 2),
              FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: const SplashLogoIcon(),
                ),
              ),
```

**لو عندك `FadeTransition` و `ScaleTransition` على نفس الـ widget:**
بتلف واحدة جوه التانية. Flutter بيطبقهم من برا لجوه — يعني الـ `ScaleTransition` بيحسب الـ scale الأول، وبعدين الـ `FadeTransition` بيطبق الـ opacity. النتيجة هي logo بيكبر وبيظهر في نفس الوقت.

```dart
              const Spacer(flex: 3),
              FadeTransition(
                opacity: _loaderOpacity,
                child: const SplashLoader(),
              ),
              const SizedBox(height: 56),
```

**`Spacer(flex: 2)` و `Spacer(flex: 3)`:**
الـ `Spacer` بياخد مساحة فاضية في الـ Column. الـ `flex` بيحدد نسبة المساحة. `flex: 2` و `flex: 3` يعني المساحة التحتية أكبر من العلوية — ده بيخلي اللوجو يكون في الـ "golden ratio" تقريباً من فوق، مش في وسط الشاشة بالظبط.

---

### `splash_background.dart`

```dart
@override
Widget build(BuildContext context) {
  final size = MediaQuery.of(context).size;
  return Stack(
    fit: StackFit.expand,
    children: [
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.backgroundDark1,  // #000D24 - أزرق كحلي غامق جداً
              AppColors.backgroundDark2,  // #001440 - أزرق كحلي
              AppColors.primaryDark,      // #001E6B - أزرق داكن
              AppColors.backgroundDark4,  // #000A1A - أسود مزرق
            ],
            stops: [0.0, 0.35, 0.70, 1.0],
          ),
        ),
      ),
```

**الـ `stops`:**
بدل ما الـ gradient ينتقل بالتساوي بين الألوان (0%, 33%, 66%, 100%)، إحنا بنحدد يدوياً:
- 0% → 35% : من `#000D24` لـ `#001440` (الانتقال الأبطأ — الجزء العلوي اليسار)
- 35% → 70% : من `#001440` لـ `#001E6B` (الجزء الأوسط)
- 70% → 100% : من `#001E6B` لـ `#000A1A` (ينهي بأسود)

ده بيدي depth أكبر ومش بيبان uniform.

```dart
      Positioned(
        top: size.height * 0.15,
        left: size.width * 0.5 - size.width * 0.55,
        child: Container(
          width: size.width * 1.1,
          height: size.width * 1.1,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.accent.withValues(alpha: 0.13),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
```

**إيه الـ Glow Circles دي؟**
دول 3 دوائر شبه شفافة بتعمل تأثير الـ ambient light (إضاءة خافتة محيطة). الدائرة الكبيرة في الوسط بـ alpha 0.13 (شفافة جداً)، وفيه دوائر تانية في الـ corners. ده بيدي إحساس الـ depth — زي ما لو في مصدر ضوء خلف الشاشة.

**ليه `width: size.width * 1.1`؟**
الدائرة أكبر من عرض الشاشة — وده مقصود. بنريحها في المنتصف فجزء منها بيتقص (clip) من السكرين، وده بيعمل نص دائرة بدل دائرة كاملة — أجمل بصرياً.

**ليه `RadialGradient` مش `BoxDecoration(color: ...)` عادي؟**
الـ `RadialGradient` بينتهي بـ `Colors.transparent` في الحواف — يعني الـ glow بيبدأ في المنتصف وبيختفي تدريجياً. لو استخدمنا لون ثابت كانت الدائرة هتظهر واضحة بحواف حادة وده مش بيحسن المنظر.

---

### `splash_logo_icon.dart`

```dart
Widget build(BuildContext context) {
  return Stack(
    alignment: Alignment.center,
    children: [
      _ring(136, 0.06),  // خارجي - شبه شفاف جداً
      _ring(112, 0.11),  // وسطاني
      Container(
        width: 95, height: 95,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.22)),
        ),
      ),
      Container(
        width: 84, height: 84,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [accentLight, primary, primaryDark]),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          boxShadow: [
            BoxShadow(color: accent.withValues(alpha: 0.50), blurRadius: 36),
            BoxShadow(color: primaryDark.withValues(alpha: 0.55), blurRadius: 18, offset: Offset(0, 10)),
          ],
        ),
        child: Icon(Icons.hub_rounded, size: 42, color: Colors.white),
      ),
    ],
  );
}
```

**الـ Stack design:**
من برا لجوه:
1. Ring بقطر 136px — glow شبه شفاف جداً (alpha 0.06)
2. Ring بقطر 112px — glow أكثر وضوحاً (alpha 0.11)
3. Circle border بقطر 95px — border رفيع بيعمل "orbit ring"
4. الـ icon container نفسه 84px — مربع بـ rounded corners + gradient + 2 shadows

**ليه `BorderRadius.circular(26)` مش `BoxShape.circle` للـ icon container؟**
`BoxShape.circle` بيعمل دائرة كاملة. إحنا عايزين "squircle" (مربع بـ corners دائرية) — ده بيشبه أيقونات الـ apps الحديثة (زي iOS app icons). `borderRadius.circular(26)` على مربع 84×84 بيدي النسب دي.

**الـ 2 BoxShadows:**
- الأول: glow أزرق بيتمدد (blurRadius 36, spreadRadius 2) — الهالة الزرقاء اللي حوالين اللوجو
- الثاني: shadow داكن بـ offset (0, 10) — بيدي elevation، يعني اللوجو بيبان مرفوع عن الخلفية

---

### `splash_app_name.dart`

```dart
Widget build(BuildContext context) {
  return Column(
    children: [
      ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.accentGradientEnd],
        ).createShader(bounds),
        child: Text(
          'AI Connect',
          style: AppTextStyles.display.copyWith(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: Colors.white,  // لازم يكون white عشان الـ shader يشتغل
            letterSpacing: -0.5,
          ),
        ),
      ),
```

**`ShaderMask` — ده إيه؟**
بيطبق gradient كـ "mask" على الـ widget اللي جوه. الـ text بياخد لون الـ pixel المقابل له في الـ gradient.

**لماذا `color: Colors.white` على الـ text؟**
الـ `ShaderMask` بيعمل **blend** بين لون الـ child والـ shader. لو الـ text color كانت حاجة تانية زي أزرق، الـ blend هيخلطها مع الـ gradient وبينتج لون مش متوقع. بـ white، الـ blend بيطلع نفس الـ gradient colors بالظبط.

```dart
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 28, height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, accent.withValues(alpha: 0.7)]),
            ),
          ),
          AppSpacing.w10,
          Text(
            'SMART CAMPUS · ERU',
            style: AppTextStyles.overline.copyWith(
              fontSize: 10.5,
              color: Colors.white.withValues(alpha: 0.50),
              letterSpacing: 2.4,
            ),
          ),
          AppSpacing.w10,
          Container(width: 28, height: 1, ...),  // عكس الأول
        ],
      ),
```

**الـ gradient lines على جانبي "SMART CAMPUS · ERU":**
خط بيبدأ شفاف وينتهي بلون accent، وخط عكسه على الجانب الآخر. ده بيعمل تأثير decoration أنيق حوالين الـ subtitle بدون ما يكون ثقيل.

`letterSpacing: 2.4` على `overline` style بيوسع المسافة بين الحروف — ده classic للـ taglines والـ labels الصغيرة عشان تبان أفخم.

---

### `splash_loader.dart`

```dart
class _SplashLoaderState extends State<SplashLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _scales;
  late List<Animation<double>> _opacities;

  @override
  void initState() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1100),
    )..repeat();  // ← بيكرر للأبد
```

**`..repeat()`:**
الـ `..` في Dart هو cascade operator — يعني "استدعي `repeat()` على نفس الـ object الرجعه `AnimationController`". النتيجة إن الـ controller بيكمل من 0.0 لـ 1.0 ويرجع من 0.0 تاني وهكذا.

```dart
    _scales = List.generate(3, (i) {
      final start = i * 0.22;
      final end = (start + 0.5).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeInOut),
        ),
      );
    });
```

**الـ 3 dots intervals:**
- Dot 0: من 0.00 → 0.50
- Dot 1: من 0.22 → 0.72
- Dot 2: من 0.44 → 0.94

كل dot بيبدأ بعد 22% من الـ timeline بعد الـ dot اللي قبله. ده بيعمل تأثير الـ "wave" — dot 1 وصل لنص الـ animation لما dot 2 بدأ لسه.

**`.clamp(0.0, 1.0)`:**
الـ dot الأخير: `0.44 + 0.5 = 0.94` — ده في الـ range. لو كان هيتعدى 1.0 كنا هنعدي حدود الـ Interval وهيحصل error. الـ `clamp` بيضمن مش هيتعدى 1.0.

```dart
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Opacity(
                opacity: _opacities[i].value,
                child: Transform.scale(
                  scale: _scales[i].value,
                  child: Container(
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.65), ...)],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
```

**`Opacity` هنا مش `FadeTransition`؟**
هنا صح إننا نستخدم `Opacity` بدل `FadeTransition` لأن الـ `Opacity` بالـ `AnimatedBuilder` بيتبني من جديد كل frame، وده مقبول هنا لأن الـ dots صغيرة جداً ومش فيها sub-widgets معقدة. الـ `Transform.scale` كمان لما بيكون جوه `AnimatedBuilder` بيشتغل بكفاءة.

---

## 4. Feature 2 — Onboarding

### بنية الـ Folders

```
lib/features/onboarding/
├── data/
│   └── model/
│       ├── on_boarding_model.dart   ← الـ data class للـ page
│       └── on_boarding_data.dart    ← الـ list الثابتة للـ 5 pages
└── presentation/
    └── view/
        ├── on_boarding_view.dart         ← الـ screen wrapper
        └── widgets/
            ├── on_boarding_view_body.dart    ← كل الـ logic + PageView
            ├── on_boarding_item.dart         ← كل page بـ animations
            ├── on_boarding_button.dart       ← زر "Continue" / "Enter Platform"
            ├── on_boarding_page_indicator.dart ← الـ dots في الأعلى
            ├── on_boarding_background.dart   ← نفس background الـ Splash
            ├── skip_button.dart             ← زر "Skip"
            └── illustrations/
                ├── on_boarding_illus_1.dart  ← Custom drawn illustration 1
                ├── on_boarding_illus_2.dart  ← illustration 2
                ├── on_boarding_illus_3.dart  ← illustration 3
                ├── on_boarding_illus_4.dart  ← illustration 4
                └── on_boarding_illus_5.dart  ← illustration 5
```

**ليه في `data/` folder في Onboarding؟**
لأن عندنا model class (`OnBoardingModel`) وdata list (`onBoardingList`). ده منفصل عن الـ UI حتى لو مفيش API. الفكرة هي إننا لو عايزين نجيب الـ onboarding data من server بعدين، منغيرش في الـ UI — بس نغير مكان جيبها منين.

---

### `on_boarding_model.dart`

```dart
class OnBoardingModel {
  final Widget illustration;
  final String title;
  final String subtitle;

  const OnBoardingModel({
    required this.illustration,
    required this.title,
    required this.subtitle,
  });
}
```

**ليه الـ illustration `Widget` مش `String` (image path أو asset name)؟**
الـ illustrations في التطبيق ده مش صور — هي custom drawn Widgets (كود Dart بيرسم شكل بـ containers وicons). لو حطينا `String` path، كانت هتكون images وأحجامها أكبر (PNG/SVG) ومش بتتكيف مع الـ dark mode ولا الـ colors بتاعتنا.

بـ `Widget`, كل illustration هي Dart code بتستخدم `AppColors.accent` و colors التطبيق — بالتالي لو غيرنا الـ brand color، الـ illustrations كلها بتتغير تلقائياً.

---

### `on_boarding_data.dart`

```dart
final List<OnBoardingModel> onBoardingList = [
  const OnBoardingModel(
    illustration: OnBoardingIllus1(),
    title: 'Smart Campus\nPlatform',
    subtitle: 'Experience university life reimagined\nwith AI-powered tools built for ERU.',
  ),
  // ... 4 pages تانية
];
```

**ملاحظة مهمة — ليه في ملفين للـ data؟**
- `on_boarding_data.dart`: القائمة الثابتة بالنصوص الـ hardcoded (English فقط). **قديم** — كان قبل ما نعمل localization.
- الـ `_buildList(context)` في `OnBoardingViewBody`: بيبني القائمة بنصوص من `AppLocalizations` — ده الـ الجديد الصح.

عندنا الاتنين عشان `onBoardingList.length` بيستخدم في الـ `PageView.builder` كـ `itemCount`. الـ count (5) مش بيتغير مع الـ language، فبنستخدم الـ hardcoded list بس عشان نعد.

---

### `on_boarding_view.dart`

```dart
class OnBoardingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xff000D24),  // نفس backgroundDark1
      body: OnBoardingViewBody(),
    );
  }
}
```

**ليه مكتوب اللون بـ hex مش `AppColors.backgroundDark1`؟**
غالباً لأن الـ developer فضل يكتبه بسرعة. تقنياً المفروض يكون `AppColors.backgroundDark1` عشان الكود يكون consistent — ده نقطة يمكن تتلاحظ لو عايزين نعملها refactor.

---

### `on_boarding_view_body.dart`

```dart
class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
```

**`PageController`:**
بيتحكم في الـ `PageView`. من خلاله بنقدر نروح لـ page معين برمجياً بـ `nextPage()` أو `animateToPage()`. كمان بيديك الـ current page value عن طريق `page` property.

**ليه `_currentPage` منفصل مش بنستخدم `_pageController.page`؟**
`_pageController.page` بيرجع `double?` وممكن تكون `null` قبل ما الـ PageView يتبني. `_currentPage` integer موثوق وسهل نستخدمه في الـ checks زي `_isLastPage`.

```dart
  List<OnBoardingModel> _buildList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnBoardingModel(illustration: const OnBoardingIllus1(), title: l10n.onboarding1Title, ...),
      // ...
    ];
  }
```

**ليه `_buildList` method مش list ثابتة؟**
لأنها محتاجة الـ `context` عشان تجيب الـ localized strings. الـ `AppLocalizations.of(context)` بيرجع translations للـ locale الحالية. لو عملنا list ثابتة من غير context، الـ strings هتكون English دايماً.

```dart
  bool get _isLastPage => _currentPage == onBoardingList.length - 1;
```

**`get` property مش method:**
`_isLastPage` بيتحسب من `_currentPage` وده بيتغير. بـ getter، كل مرة تستخدمه بيحسب القيمة من جديد — مش محتاج نـ update manually.

```dart
  void _goToLogin() async {
    await LocalStorageService().saveHasSeenOnboarding(true);
    if (!mounted) return;
    context.go(AppRouter.kLoginView);
  }
```

**`saveHasSeenOnboarding(true)` — لماذا قبل الـ navigation؟**
عشان لو الـ navigation فشلت لأي سبب (نادر جداً)، الـ flag اتحفظت. الأهم إن حفظ الـ flag يتحصل مرة واحدة بس — لو حصل crash بعدها وفتح التطبيق تاني، الـ splash مش هيبعته للـ onboarding تاني.

```dart
  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeInOutCubic,
    );
  }
```

**480ms و `easeInOutCubic`:**
480ms سريعة بس مش مستعجلة. `easeInOutCubic` بتبدأ بطيئة، بتتسرع في المنتصف، وبترجع بطيئة. ده بيدي إحساس "حركة طبيعية".

---

#### الـ Build Method

```dart
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const OnBoardingBackground(),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 60),  // ← placeholder عشان الـ indicator يكون في المنتصف
                    OnBoardingPageIndicator(count: onBoardingList.length, current: _currentPage),
                    SkipButton(isLastPage: _isLastPage, onSkip: _goToLogin),
                  ],
                ),
              ),
```

**`SizedBox(width: 60)` ليه؟**
الـ Row عنده `mainAxisAlignment: spaceBetween`. عندنا 3 items: placeholder، indicator، skip button. الـ Skip button عرضه تقريباً 60. بحطنا SizedBox بنفس العرض على الجانب التاني عشان الـ indicator يبقى في المنتصف بالظبط. البديل كان نستخدم `Stack` بـ `Align` widgets لكن ده أبسط.

```dart
              Expanded(
                child: PageView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: _pageController,
                  itemCount: onBoardingList.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (ctx, i) => OnBoardingItem(
                    key: ValueKey(i),
                    model: _buildList(context)[i],
                  ),
                ),
              ),
```

**`NeverScrollableScrollPhysics()` — ده كمان مهم جداً:**
بيمنع المستخدم من الـ swipe بين الـ pages. إحنا عمدنا ده عشان:
1. كل page عندها animation بتشتغل لما الـ page تظهر. لو المستخدم swipe بسرعة، الـ animations ممكن تتكسر.
2. Onboarding مفروض يكون sequential — المستخدم يمشي خطوة خطوة، مش يـ skip pages بـ swipe.

**`onPageChanged: (i) => setState(() => _currentPage = i)`:**
لما الـ PageView ينتقل لـ page جديدة، بيـ update `_currentPage`. الـ `setState` بتعمل rebuild للـ Widget، واللي بيتأثر هو `OnBoardingPageIndicator` (بيتغير الـ active dot) و `SkipButton` (بيختفي في الـ last page) و `OnBoardingButton` (بيغير النص).

**`key: ValueKey(i)`:**
كل `OnBoardingItem` محتاج unique key. ليه؟ لأن `OnBoardingItem` هو `StatefulWidget`. لما الـ PageView ينتقل من page 1 لـ page 2، Flutter محتاج يعرف إن ده widget جديد مختلف عن اللي كان — الـ `ValueKey(i)` بيقوله كده. من غيرها، الـ State (والـ animation controller) ممكن تتعمل recycle من page قديمة لـ page جديدة وتحصل مشاكل في الـ animations.

```dart
              OnBoardingButton(
                isLastPage: _isLastPage,
                onPressed: _isLastPage ? _goToLogin : _nextPage,
              ),
              SizedBox(
                height: MediaQuery.of(context).padding.bottom + 36,
              ),
```

**`MediaQuery.of(context).padding.bottom + 36`:**
`padding.bottom` هو ارتفاع الـ home indicator bar على الأجهزة بدون home button (iPhone X+، Android الحديثة). بنضيف 36 فوق كده عشان الزر مش يكون على الحافة. `SafeArea(top: false)` في `HomeBottomNavigationBar` بتعمل نفس الفكرة لكن هنا بنعملها يدوياً عشان عندنا content تاني تحت الزر.

---

### `on_boarding_item.dart`

```dart
class _OnBoardingItemState extends State<OnBoardingItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _illusOpacity;
  late Animation<double> _illusScale;
  late Animation<double> _titleOpacity;
  late Animation<Offset> _titleSlide;
  late Animation<double> _subtitleOpacity;
  late Animation<Offset> _subtitleSlide;
```

**6 animations لكل page بـ 820ms:**

```
0ms→394ms  : illustration opacity 0→1 (easeOut)
0ms→476ms  : illustration scale  0.82→1.0 (easeOutBack ← bounce صغير)
180ms→533ms: title opacity        0→1 (easeOut)
180ms→590ms: title slide          (0,0.28)→(0,0) (easeOutCubic)
328ms→672ms: subtitle opacity     0→1 (easeOut)
328ms→722ms: subtitle slide       (0,0.28)→(0,0) (easeOutCubic)
```

**ليه `_ctrl.forward()` في `initState`؟**
كل ما page جديدة بتظهر، بيتعمل instance جديد من `_OnBoardingItemState`، والـ `initState` بيتـ call، والـ animation بتبدأ من تلقاء نفسها. ده هو السبب برضو إننا محتاجين `ValueKey` — بدونها Flutter ممكن يعيد استخدام الـ State القديمة اللي عندها animation خلصت.

**ليه `easeOutBack` للـ illustration scale؟**
`easeOutBack` بيتعدى الـ target value قبل ما يرجعله — يعني الـ illustration بتكبر لأكبر من 1.0 ثم بترجع لـ 1.0. ده بيدي "bounce" ناعم. الـ title وـ subtitle مش عندهم ده عشان النص مش بيحتاج bounce — bounce على النص ممكن يبان غريب.

```dart
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (ctx, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              Expanded(
                flex: 11,
                child: Center(
                  child: FadeTransition(
                    opacity: _illusOpacity,
                    child: ScaleTransition(
                      scale: _illusScale,
                      child: widget.model.illustration,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 9,
                child: Column(
                  children: [
                    FadeTransition(
                      opacity: _titleOpacity,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Colors.white, AppColors.accentGradientEnd],
                          ).createShader(bounds),
                          child: Text(widget.model.title, ...),
                        ),
                      ),
                    ),
```

**`Expanded(flex: 11)` و `Expanded(flex: 9)`:**
الـ Column بتتقسم بنسبة 11:9 بين الـ illustration والـ text. يعني الـ illustration بتاخد 11/20 = 55% من الارتفاع، والـ text بتاخد 45%. ده بيضمن الـ illustration دايماً كبيرة وواضحة بغض النظر عن حجم الشاشة.

**`FadeTransition` + `SlideTransition` على نفس الـ title:**
اتنين معاً: الـ text بيظهر وبيتحرك من تحت لفوق في نفس الوقت. `_titleSlide` بيبدأ من `Offset(0, 0.28)` — ده 0.28 من ارتفاع الـ widget (مش pixels)، يعني 28% من ارتفاع الـ Text widget — وبيروح لـ `Offset.zero` (موضعه الطبيعي).

---

### `on_boarding_page_indicator.dart`

```dart
Widget build(BuildContext context) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(count, (i) {
      final isActive = i == current;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 3.5),
        width: isActive ? 22.0 : 7.0,   // ← الـ active dot أطول
        height: 7.0,
        decoration: BoxDecoration(
          borderRadius: AppRadius.xsmall,  // 4px
          gradient: isActive ? LinearGradient(colors: [accentLight, accent]) : null,
          color: isActive ? null : Colors.white.withValues(alpha: 0.22),
          boxShadow: isActive ? [BoxShadow(color: accent.withValues(alpha: 0.50), ...)] : null,
        ),
      );
    }),
  );
}
```

**`AnimatedContainer` — ليه هنا مش Tween animation؟**
`AnimatedContainer` بيعمل interpolation تلقائي لكل properties الـ `Container` لما بتتغير. لما `isActive` يتغير من `false` لـ true، الـ container بيعمل animation من `width: 7` لـ `width: 22` تلقائياً. ده أبسط من `AnimationController` مخصص لأن الـ state الـ indicator بسيطة.

**`LinearGradient` على الـ active dot:**
الـ active dot مش بس أطول — عنده gradient من `accentLight` لـ `accent`. الـ inactive dots بلون ثابت شبه شفاف. ده بيخلي الـ active dot يلفت النظر بدون ما يكون صاخب.

---

### `skip_button.dart`

```dart
Widget build(BuildContext context) {
  return AnimatedOpacity(
    duration: const Duration(milliseconds: 250),
    opacity: isLastPage ? 0.0 : 1.0,
    child: IgnorePointer(
      ignoring: isLastPage,
      child: GestureDetector(
        onTap: onSkip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: AppRadius.xxlarge,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Text(AppLocalizations.of(context).skip, ...),
        ),
      ),
    ),
  );
}
```

**`AnimatedOpacity` + `IgnorePointer` معاً:**
`AnimatedOpacity(opacity: 0.0)` بيخلي الـ button شفاف بس مش بيلغي الـ touch events. المستخدم ممكن يضغط على المكان اللي كان فيه الزر والـ `onTap` هيشتغل! `IgnorePointer(ignoring: true)` بيلغي كل الـ touch events على الـ widget — فبنستخدم الاتنين مع بعض: opacity للـ visual فading، و IgnorePointer للـ interaction blocking.

**ليه `AnimatedOpacity` مش نخفي الـ widget بـ `Visibility` أو `if (condition)`؟**
لو استخدمنا `if (!isLastPage) SkipButton()`:
- لما نوصل للـ last page، الـ button بيتشال من الـ widget tree فجأة.
- الـ Row بيتـ rebuild وتتغير أبعاده.
- الـ page indicator ممكن يتحرك.

بـ `AnimatedOpacity`، الـ button لسه موجود في الـ tree بس شفاف — المساحة محجوزة والـ row ما بيتغيرش أبعاده.

---

### `on_boarding_button.dart`

```dart
Widget build(BuildContext context) {
  return GestureDetector(
    onTap: onPressed,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isLastPage ? 220 : 200,
```

**ليه `AnimatedContainer` هنا؟**
لما الـ last page تظهر، الزر بيكبر من 200 لـ 220 pixels تدريجياً في 300ms. ده subtle animation بيلفت الانتباه لـ "Enter Platform" call to action.

**ليه `GestureDetector` مش `ElevatedButton` أو `TextButton`؟**
Flutter's built-in buttons عندها defaults كتير (splash effect، padding، shape) اللي لازم نـ override كلها عشان نوصل للديزاين اللي إحنا عايزينه. `GestureDetector` + `Container` بيديك complete control من غير ما تـ override حاجات.

لكن لاحظ: إحنا ساكتين على الـ `InkWell` splash effect. لو عايزين نضيفه، نغير `GestureDetector` بـ `InkWell` داخل `Material`.

---

### `on_boarding_illus_1.dart` — Custom Drawn Illustration

```dart
Widget build(BuildContext context) {
  return SizedBox(
    width: 260, height: 260,
    child: Stack(
      alignment: Alignment.center,
      children: [
        _glowRing(230, 0.04),  // outer ring - شبه شفاف
        _glowRing(178, 0.07),  // middle ring
        _glowRing(132, 0.12),  // inner ring - أوضح
        Transform.translate(offset: Offset(0, -90), child: _satellite(Icons.school_rounded)),
        Transform.translate(offset: Offset(90, 0), child: _satellite(Icons.chat_rounded)),
        Transform.translate(offset: Offset(0, 90), child: _satellite(Icons.menu_book_rounded)),
        Transform.translate(offset: Offset(-90, 0), child: _satellite(Icons.campaign_rounded)),
        // الـ center hub icon
        Container(width: 78, height: 78, ...),
      ],
    ),
  );
}

Widget _glowRing(double size, double alpha) {
  return Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [Color(0xff3D6FFF).withValues(alpha: alpha), Colors.transparent],
      ),
    ),
  );
}

Widget _satellite(IconData icon) {
  return Container(
    width: 44, height: 44,
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xff1A3A7A), Color(0xff0D1F40)]),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Color(0xff3D6FFF).withValues(alpha: 0.35)),
    ),
    child: Icon(icon, size: 22, color: Color(0xff7AAAFF)),
  );
}
```

**الفكرة:**
Hub في المنتصف (Hub icon) وحواليه 4 satellites على مسافة 90px في كل اتجاه (فوق، تحت، يمين، شمال) — كل satellite يمثل feature (school, chat, books, campaign). ده visual metaphor لـ "منصة مركزية تربط كل الوظائف".

**`Transform.translate` مش `Positioned`:**
`Stack` مع `Align` أو `Positioned` بيحتاج نحدد top/left بالـ pixels من الـ Stack boundary. `Transform.translate` بيحرك الـ widget من مكانه الطبيعي (المنتصف) بـ offset محدد. أسهل للفهم وما بيحتاجش حساب مواضع من حافة الـ Stack.

---

## 5. Feature 3 — Home

### بنية الـ Folders

```
lib/features/home/
└── presentation/
    └── view/
        ├── home_view.dart                    ← Screen wrapper بسيط
        └── widgets/
            ├── home_view_body.dart           ← الـ logic كله والـ role routing
            ├── pages.dart                    ← قائمة الـ tabs بالـ role
            ├── home_bottom_navigation_bar.dart ← شريط التنقل السفلي
            ├── home_nav_item.dart            ← Data class للـ tab item
            └── home_floating_action_button.dart ← زر "+New Post"
```

**لاحظ:** مفيش `data/` folder في home. الـ Home feature مش بتعمل API calls — دورها بس تعرض الـ screen المناسبة للـ role وتتنقل بين الـ tabs.

---

### `home_view.dart`

```dart
class HomeView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: HomeViewBody());
  }
}
```

**لماذا الـ `Scaffold` هنا وبعدين في `HomeViewBody` كمان؟**
الـ `HomeView` الـ Scaffold بتاعته بيعمل الـ base المطلوب من GoRouter (route target لازم يكون widget بـ Material context). الـ `HomeViewBody` بتعمل Scaffold تاني لأن كل path (admin vs non-admin) محتاج Scaffold بتكوين مختلف (واحدة بـ BNB وواحدة من غيرها). Flutter بيتعامل مع nested Scaffolds — الأبعد من الـ root هو اللي بيتحكم في الـ appearance (في الغالب).

**عملياً:** الـ Scaffold الخارجي (`HomeView`) بيوفر الـ Material context. الـ Scaffold الداخلي (`HomeViewBody`) هو اللي فيه الـ body وال BNB والـ FAB.

---

### `pages.dart`

```dart
List<Widget> buildPages(AppRole role) => [
  AnnounView(role: role.toAnnounRole),  // Tab 0
  const ChatView(),                      // Tab 1
  CourseView(role: role.toCourseRole),  // Tab 2
  const ProfileView(),                  // Tab 3
];
```

**ليه `buildPages` function مش constant List؟**
لأنها محتاجة `role` كـ parameter عشان تبني `AnnounView(role: ...)` و `CourseView(role: ...)` بالـ role الصح. لو كانت constant، كل المستخدمين هيشوفوا نفس الـ role.

**الترتيب: Announcements → Chat → Courses → Profile:**
ده مش عشوائي — الأهم أول. الـ announcements هي أكثر حاجة بيحتاج المستخدم يوصلها بسرعة. الـ Chat تاني لأن الناس كتير بتفتح التطبيق عشان تشوف رسايل. الـ Courses بعدين لأنها أقل urgency. الـ Profile في الآخر لأنه مش daily use.

**`role.toAnnounRole` — الـ adapter:**
```dart
AnnounRole get toAnnounRole => switch (this) {
  student => AnnounRole.student,
  doctor || ta => AnnounRole.doctor,
  admin => AnnounRole.admin,
};
```
الـ TA بيبقى `AnnounRole.doctor` — ليه؟ لأن في الـ announcements، الـ TA والـ Doctor عندهم نفس الـ permissions (يقدروا يعملوا posts). مش محتاجين نعمل حالة خاصة للـ TA في كل feature — بس بنعمل adapter مرة واحدة في `AppRole`.

---

### `home_view_body.dart`

```dart
class _HomeViewBodyState extends State<HomeViewBody> {
  int _currentIndex = 0;

  void _onTabTapped(int index) => setState(() => _currentIndex = index);
```

**`_currentIndex` كـ State في `HomeViewBody`:**
الـ tab index محتاج يكون في الـ parent عشان يتحكم في:
1. الـ `pages[_currentIndex]` — أي page تظهر
2. الـ `HomeBottomNavigationBar(currentIndex: ...)` — أي icon يكون active
3. الـ `showFab` — هل الـ FAB يظهر (بس على tab 0)

لو حطنا الـ index في الـ BNB نفسها، البـ pages ما كانتش هتعرف هي على أنهي tab.

```dart
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionCubit, SessionState>(
      listenWhen: (_, current) => current is SessionUnauthenticated,
      listener: (context, _) => context.go(AppRouter.kLoginView),
      builder: (context, sessionState) {
```

**`BlocConsumer` هنا — ليه مش `BlocBuilder`؟**
`BlocConsumer` = `BlocBuilder` + `BlocListener` معاً. إحنا محتاجين:
- **Listen:** لما `SessionUnauthenticated` يجي (token expired أو logout) → navigate لـ Login
- **Build:** نبني الـ UI بناءً على الـ role الحالية

لو استخدمنا `BlocBuilder` بس، كنا محتاجين navigation جوه الـ builder وده مش مسموح به (builders مش مفروض تعمل side effects). لو استخدمنا `BlocListener` بس، مش هيعمل rebuild للـ UI لما الـ role تتغير.

**`listenWhen: (_, current) => current is SessionUnauthenticated`:**
بيفلتر الـ listener — يشتغل بس لما الـ state تبقى `SessionUnauthenticated`. من غير الفلتر ده، الـ listener هيتشغل في كل state change (حتى لما SessionAuthenticated جاي) وهيحاول يـ navigate بدون سبب.

```dart
        final role = sessionState is SessionAuthenticated
            ? sessionState.role
            : AppRole.student;
```

**ليه `AppRole.student` كـ default؟**
لو الـ state مش `SessionAuthenticated` (يعني هي `SessionInitial` اللي بتظهر قبل ما `restoreFromStorage` يخلص)، بنحتاج role fallback. `student` هو الـ safest default — الـ permissions الأقل.

```dart
        // Admin path
        if (role.isAdmin) {
          return Scaffold(
            body: AnnounView(role: role.toAnnounRole),
            floatingActionButton: HomeFloatingActionButton(role: role.toAnnounRole),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          );
        }

        // Non-admin path
        final showFab = role.canPostAnnouncements && _currentIndex == 0;

        final pages = buildPages(role);
        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: HomeBottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
          ),
          floatingActionButton: showFab
              ? HomeFloatingActionButton(role: role.toAnnounRole)
              : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
```

**الـ Admin Path بدون BNB:**
الـ Admin بس عنده screen واحدة — الـ announcements feed. مش محتاج تنقل بين tabs. بديناه Scaffold نظيف بـ body و FAB فقط.

**`showFab = role.canPostAnnouncements && _currentIndex == 0`:**
شرطين معاً:
1. المستخدم يقدر يعمل posts (Doctor أو TA أو Admin) — Students مش بيشوفوا الـ FAB
2. هو على الـ Tab 0 (Announcements) — الـ FAB مش منطقي يظهر وهو على Chat أو Courses

**لما `showFab = false`، بنمرر `null` لـ `floatingActionButton`:**
لما الـ floatingActionButton = null، الـ Scaffold مش بيعرض FAB خالص. لو مررنا `Visibility(visible: false, child: FAB(...))` كان بيبقى موجود في الـ tree بس مخفي — waste في الـ memory والـ widget tree.

---

### `home_bottom_navigation_bar.dart`

```dart
class HomeBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  static const _primaryColor = Color(0xff003096);
  static const _inactiveColor = Color(0xffA0AABB);
```

**ليه `static const` لـ colors جوه الكلاس مش `AppColors`؟**
هنا ممكن نقول ده inconsistency صغيرة — كان المفروض يكون `AppColors.primary` و `AppColors.textHint`. لكن اتعمل كده عشان سرعة في الكتابة. تقنياً القيم دي نفسها.

```dart
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      HomeNavItem(icon: Icons.campaign_rounded, label: l10n.announcements),
      HomeNavItem(icon: Icons.chat_bubble_rounded, label: l10n.chat),
      HomeNavItem(icon: Icons.menu_book_rounded, label: l10n.courses),
      HomeNavItem(icon: Icons.person_rounded, label: l10n.profile),
    ];
```

**`HomeNavItem` data class:**
```dart
class HomeNavItem {
  final IconData icon;
  final String label;
  const HomeNavItem({required this.icon, required this.label});
}
```
بسيطة — بس بتجمع الـ icon والـ label في object واحد عشان نبني الـ list بشكل نضيف.

**ليه `l10n.announcements` مش string ثابتة؟**
عشان يتغير مع الـ language. لما المستخدم يغير اللغة لـ Arabic، "Announcements" بتبقى "الإعلانات" تلقائياً.

```dart
    return Container(
      decoration: BoxDecoration(
        color: context.colorSurface,
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
```

**`Color(0x14000000)` — إيه ده؟**
`0x14` بالـ hex = 20 بالـ decimal. الـ color format في Flutter hex هو `0xAARRGGBB`. يعني Alpha = 0x14 = 8% opacity على black. ده shadow خفيف جداً فوق الـ BNB (offset `(0, -4)` يعني الظل فوق).

**ليه shadow فوق مش تحت؟**
الـ BNB في أسفل الشاشة، والـ content فوقها. الـ shadow بيظهر على الـ content اللي فوق البار — ده بيدي إحساس إن البار "طافي" فوق الـ content قليلاً.

```dart
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
```

**`HitTestBehavior.opaque`:**
بيخلي كل الـ Expanded area قابلة للضغط حتى لو الـ content مش ملايانها. بدونه، الضغط بيشتغل بس لو المستخدم ضغط على الـ icon أو الـ text بالظبط مش في المساحة الفاضية حواليهم.

```dart
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: selected
                                ? _primaryColor.withValues(alpha: 0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            items[i].icon,
                            size: 22,
                            color: selected ? _primaryColor : _inactiveColor,
                          ),
                        ),
                        AppSpacing.h3,
                        Text(
                          items[i].label,
                          style: AppTextStyles.overline.copyWith(
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? _primaryColor : _inactiveColor,
                          ),
                        ),
```

**الـ "pill" highlight على الـ active icon:**
الـ `AnimatedContainer` بتاع الـ icon عنده background `_primaryColor.withValues(alpha: 0.1)` لما selected. ده بيعمل شكل "pill" أو "capsule" أزرق خفيف خلف الـ icon. بالـ `AnimatedContainer`، التغيير من شفاف لـ pill بيكون animated تلقائياً في 200ms.

**ليه مستخدمناش `BottomNavigationBar` الـ Flutter built-in؟**
الـ built-in BNB عندها تصميم محدود وصعب نضيف عليها الـ pill highlight. Custom implementation بتديك control كامل على الـ active/inactive states والـ animations.

---

### `home_floating_action_button.dart`

```dart
Widget build(BuildContext context) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: const LinearGradient(
        colors: [Color(0xff001E6B), Color(0xff003096)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.38), blurRadius: 16, offset: Offset(0, 6))],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(32),
        onTap: () => context.push(AppRouter.kAddAnnouncementView, extra: role),
```

**`Material` + `InkWell` جوه `Container` — ليه؟**
`Container` بنفسه مش بيدي الـ ripple effect لما المستخدم يضغط. `InkWell` بيدي الـ material ripple، لكن `InkWell` لازم يكون جوه `Material` عشان الـ ripple يظهر صح (الـ ripple بيرسم على الـ `Material` widget). لو حطينا `InkWell` مباشرة جوه `Container`، الـ ripple ممكن مش يظهر أو يكون فوق الـ Container's gradient.

البنية الصح: `Container` (بيعمل الشكل والـ gradient) → `Material(color: transparent)` → `InkWell` (بيعمل الـ ripple).

**`context.push` مش `context.go`:**
`push` بتضيف `AddAnnounView` فوق `HomeView` في الـ stack — المستخدم يقدر يرجع للـ Home بالـ back button. `go` كانت هتبدل الـ HomeView بالـ AddAnnounView وبعدين الـ back button ما يرجعوش للـ Home.

**`extra: role`:**
بنبعت الـ `AnnounRole` مع الـ navigation. في `AppRouter`:
```dart
builder: (context, state) {
  final extra = state.extra;
  if (extra is AddAnnounArgs) {
    return AddAnnounView(role: extra.role, announcementToEdit: extra.announcementToEdit);
  }
  return AddAnnounView(role: extra as AnnounRole);
},
```
الـ check ده عشان الـ edit case — لما بنعدل announcement موجود، بنبعت `AddAnnounArgs` (فيها الـ role + الـ announcement الموجود). لما بننشر جديد من الـ FAB، بنبعت الـ role مباشرة. الـ runtime check بيتعامل مع الحالتين.

---

## 6. الـ Flow الكامل من أول ما التطبيق بيفتح

```
main()
  ├── WidgetsFlutterBinding.ensureInitialized()    → "استنى قبل ما تبدأ"
  ├── Firebase.initializeApp()                      → Firebase جاهز
  ├── setupServiceLocator()                         → كل الـ singletons اتسجلوا في GetIt
  ├── SettingsCubit.loadSettings()                  → Theme + Language جاهزين
  └── runApp(AiEruTawasol)
        └── MultiBlocProvider
              ├── SessionCubit (متاح في كل التطبيق)
              ├── SettingsCubit (متاح في كل التطبيق)
              └── BlocBuilder<SettingsCubit>
                    └── MaterialApp.router(theme, locale, router: AppRouter.router)
                          └── route "/" → SplashView
                                └── Scaffold(backgroundColor: dark)
                                      └── SplashViewBody
                                            ├── initState()
                                            │     ├── _setupAnimations()  → 6 Tween animations
                                            │     ├── _controller.forward() → animation تبدأ
                                            │     └── _navigate()          → async, بتستنى 2600ms
                                            │
                                            ├── [1600ms animations تخلص]
                                            │
                                            └── [بعد 2600ms] _navigate() checks:
                                                  ├── hasToken + isLoggedIn?
                                                  │     └── SessionCubit.restoreFromStorage()
                                                  │           └── context.go("/homeView")
                                                  │                 └── HomeView
                                                  │                       └── HomeViewBody
                                                  │                             └── BlocConsumer<SessionCubit>
                                                  │                                   ├── isAdmin → AnnounView + FAB
                                                  │                                   └── else → BNB + pages
                                                  │
                                                  ├── hasToken + !isLoggedIn?
                                                  │     └── secure.clearAll() → stale token محفوظ
                                                  │           └── hasSeenOnboarding?
                                                  │                 ├── true → "/loginView"
                                                  │                 └── false → "/onBoardingView"
                                                  │
                                                  └── !hasToken?
                                                        └── hasSeenOnboarding?
                                                              ├── true → "/loginView"
                                                              └── false → "/onBoardingView"
                                                                    └── OnBoardingView
                                                                          └── OnBoardingViewBody
                                                                                ├── PageView (5 pages, NeverScrollable)
                                                                                ├── OnBoardingItem (per-page animations)
                                                                                └── [Last page: _goToLogin()]
                                                                                      ├── saveHasSeenOnboarding(true)
                                                                                      └── context.go("/loginView")
```

---

## ملخص القرارات المهمة

| القرار | البديل | لماذا اخترنا الحالي |
|--------|--------|---------------------|
| `SingleTickerProviderStateMixin` في Splash | `TickerProviderStateMixin` | بنستخدم controller واحد فقط |
| Controller واحد بـ Intervals | 6 AnimationControllers | أبسط، sync تلقائي، أقل memory |
| `FadeTransition` / `ScaleTransition` | `Opacity` / `Transform.scale` في `setState` | GPU compositor-based، أسرع وأكفأ |
| `Future.delayed` + `mounted` check | `Timer` | أبسط، والـ mounted guard يمنع الـ crash |
| `hasToken && isLoggedIn` (check مزدوج) | check token فقط | يمنع restore session بعد logout بدون Remember Me |
| `PageView` + `NeverScrollableScrollPhysics` | Swipe-enabled PageView | يحافظ على الـ per-page animations من الكسر |
| `ValueKey(i)` على `OnBoardingItem` | بدون key | يمنع State recycling المغلوطة بين الـ pages |
| `AnimatedOpacity` + `IgnorePointer` للـ SkipButton | `Visibility` أو `if` condition | يحافظ على layout stability ويمنع accidental clicks |
| `BlocConsumer` في `HomeViewBody` | `BlocBuilder` + `BlocListener` منفصلين | أنضف، يعمل الحاجتين في مكان واحد |
| Custom BNB مش Flutter built-in | `BottomNavigationBar` | Full control على الـ pill highlight والـ animations |
| `Material` + `InkWell` في FAB | `GestureDetector` | بيدي material ripple effect صح |
| `context.push` للـ AddAnnounView | `context.go` | يخلي المستخدم يقدر يرجع بالـ back button |

---

*الملف ده شرح كامل لـ Splash + Onboarding + Home.*
*الخطوة الجاية: Authentication Feature (Login → OTP → Reset Password → First Login).*
