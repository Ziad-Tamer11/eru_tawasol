# شرح تفصيلي — Authentication · Announcement · Profile
### AI Connect — ERU Tawasol

> **الهدف:** شرح سطر سطر لكل ملف في الـ 3 features دول — ليه اتعمل كده، إيه البديل، وإيه الفرق.

---

## فهرس المحتوى

1. [Feature 1 — Authentication (Login → OTP → Reset → First Login)](#1-feature-1--authentication)
2. [Feature 2 — Announcement](#2-feature-2--announcement)
3. [Feature 3 — Profile](#3-feature-3--profile)
4. [الـ Flow الكامل بين الـ 3 Features](#4-الـ-flow-الكامل-بين-الـ-3-features)

---

## 1. Feature 1 — Authentication

### بنية الـ Folders

```
lib/features/authentication/
├── data/
│   ├── datasources/
│   │   └── auth_remote_datasource.dart   ← كل HTTP calls
│   ├── models/
│   │   └── auth_user_model.dart          ← الـ data class اللي الـ API بيرجعها
│   └── repos/
│       ├── auth_repo.dart                ← abstract interface
│       └── auth_repo_impl.dart           ← implementation
└── presentation/
    ├── helpers/
    │   ├── auth_validators.dart          ← validation logic
    │   └── auth_snackbar.dart            ← error display helper
    ├── manager/
    │   ├── login_cubit/                  ← Login state management
    │   ├── otp_cubit/                    ← OTP state management
    │   ├── forget_password_cubit/        ← Forgot Password state management
    │   └── reset_password_cubit/         ← Reset Password state management
    └── view/
        ├── login_view.dart
        ├── otp_view.dart
        ├── forget_password_view.dart
        ├── reset_password_view.dart
        └── widgets/
            ├── shared/                   ← مشتركة بين كل شاشات الـ auth
            ├── login/
            ├── otp/
            ├── forget_password/
            └── reset_password/
```

**ليه كل شاشة auth عندها Cubit منفصل؟**
كل شاشة عندها lifecycle مختلف وحالات مختلفة. لو عملنا Cubit واحد لكل الـ auth، كانت ستضخم جداً وهيكون صعب تتبع الـ states. كمان كل view بيعمل `BlocProvider` لـ Cubit بتاعته ويـ dispose منه لما يتشال من الـ tree — ده بيمنع state يفضل في الـ memory بعد ما الـ screen تتغير.

---

### الـ Shared Widgets في Auth

#### `auth_scaffold.dart`

```dart
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.body,
    this.showBackButton = true,
  });

  final Widget body;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.surfaceDarkCard,
      appBar: showBackButton
          ? AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: AuthBackButton())
          : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthBackground(),
          SafeArea(child: body),
        ],
      ),
    );
  }
}
```

**ليه `extendBodyBehindAppBar: true`؟**
بيخلي الـ body تبدأ من أعلى الشاشة (تحت الـ status bar) مش من أسفل الـ AppBar. ده يعني الـ `AuthBackground` (الخلفية) بتملأ الشاشة بالكامل حتى لو في AppBar. من غيره كانت في مسافة بيضاء تحت الـ status bar بلون الـ Scaffold الافتراضي.

**ليه `AuthBackground` جوه Stack مش كـ `backgroundColor`؟**
الـ `AuthBackground` هي gradient معقد + radial glow circles زي ما شرحنا في Splash. الـ `backgroundColor` بيقبل `Color` واحد بس مش widget. فـ Stack بيخليها تملأ الشاشة كاملة تحت كل حاجة.

**`showBackButton = true` default:**
اللوجين مش محتاج back button — المستخدم جاي من الـ Splash ومفيش حاجة يرجعلها. باقي الشاشات (OTP، Forget Password، Reset Password) محتاجة back button عشان المستخدم يرجع للخطوة اللي قبلها.

---

#### `auth_text_field.dart`

```dart
class _AuthTextFieldState extends State<AuthTextField> {
  bool _isFocused = false;
  bool _obscure = true;
```

**`_isFocused` — ليه state منفصلة لحالة الـ focus؟**
عشان نعمل تأثير بصري مخصص لما الـ field تتفوكس (border يتغير + glow). بدل ما نستخدم `FocusedBorder` في الـ InputDecoration (بس بيغير الـ border) بنستخدم `AuthFieldFocusContainer` اللي بيغير الـ border + بيضيف box shadow. الـ `Focus` widget بيبعت الـ callback لما الـ focus يتغير.

```dart
      child: Focus(
        onFocusChange: (v) => setState(() => _isFocused = v),
        child: TextFormField(
          controller: widget.controller,
          obscureText: widget.obscurable && _obscure,
```

**`widget.obscurable && _obscure`:**
`obscurable` بتقول "هل الـ field ده ممكن يتحول لـ password field؟". `_obscure` بتقول "هل الـ text مخفي دلوقتي؟". الاتنين معاً: لو `obscurable = false` (email field)، كل ما `_obscure` كانت true الـ text بيفضل ظاهر لأن `false && true = false`. لو `obscurable = true` (password field) والمستخدم ضغط show، `_obscure = false` فـ `true && false = false` — الـ text يظهر.

```dart
          suffixIcon: widget.obscurable
              ? IconButton(
                  icon: Icon(_obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : null,
          border: InputBorder.none,
```

**`border: InputBorder.none` في TextFormField:**
الـ border الأصلية للـ TextFormField اتشالت. مش محتاجينها لأن `AuthFieldFocusContainer` بيعمل الـ border وـ glow بنفسه على مستوى الـ container اللي بيلف الـ field كلها. لو فضلنا border الـ TextFormField ده كانت هتبان جوف الـ container وتبان weird.

---

#### `auth_field_focus_container.dart`

```dart
class AuthFieldFocusContainer extends StatelessWidget {
  final bool isFocused;
  final Widget child;

  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: AppRadius.medium,
        color: AppColors.fieldDark,
        border: Border.all(
          color: isFocused
              ? AppColors.accent.withValues(alpha: 0.65)
              : AppColors.accentSoft.withValues(alpha: 0.2),
          width: 1.0,
        ),
        boxShadow: isFocused
            ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.4), blurRadius: 12, spreadRadius: 1)]
            : [],
      ),
      child: child,
    );
  }
}
```

**ليه `AnimatedContainer` مش `AnimatedDecoration`؟**
`AnimatedDecoration` مش موجود في Flutter. `AnimatedContainer` بيعمل interpolation لكل properties الـ Container بما فيها الـ `decoration`. لما `isFocused` يتغير من `false` لـ `true`، الـ border color والـ box shadow بيتغيروا animated في 200ms.

**ليه 200ms؟**
سريع بما يكفي إنك تحس بالـ response، بطيء بما يكفي إنك تشوف الـ animation. الـ visual feedback للـ focus المفروض يكون snappy.

**الـ glow على `boxShadow` مش `border`:**
الـ border بيأثر على الـ layout (لو زاد width)، لكن `boxShadow` بيتمدد للخارج من غير ما يأثر على الـ layout. `spreadRadius: 1` بيخلي الـ shadow يتمدد شوية للخارج — ده بيعمل تأثير "الـ field بتتوهج".

---

### Login Flow

#### `login_view.dart`

```dart
class LoginView extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(getIt<AuthRepo>()),
      child: const AuthScaffold(
        showBackButton: false,
        body: LoginListener(),
      ),
    );
  }
}
```

**ليه الـ `BlocProvider` في الـ View مش في الـ Router؟**
`BlocProvider` في الـ View بيعني إن الـ `LoginCubit` بيتعمل لما `LoginView` تيجي في الـ widget tree وبيتـ dispose لما تتشال. لو حطيناه في الـ Router أو في `main.dart`، الـ Cubit هيفضل موجود طول عمر التطبيق وده waste للـ memory.

**ليه `LoginListener` مش `LoginViewBody` مباشرة؟**
فصلنا الـ "استماع للـ state وعمل navigation" عن الـ "عرض الـ UI". `LoginListener` مسؤولة عن الـ side effects (navigate، show error). `LoginViewBody` مسؤولة عن الـ UI فقط. ده الـ Separation of Concerns Pattern.

---

#### `login_view_body.dart`

```dart
class LoginViewBody extends StatelessWidget {
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        children: [
          LoginHeader(),
          LoginForm(),
          AppSpacing.h32,
        ],
      ),
    );
  }
}
```

**ليه `SingleChildScrollView`؟**
لما الـ keyboard يظهر على موبايل صغير (6 inch screen أو أقل)، الـ content ممكن يكون أكبر من المساحة المتاحة. `SingleChildScrollView` بيسمح للمستخدم يـ scroll فوق بدل ما الـ fields تتقص. البديل كان `Column` عادية لكن محتاجين الـ `Scaffold(resizeToAvoidBottomInset: true)` وحتى مع ده ممكن يحصل overflow.

---

#### `login_form.dart`

```dart
class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _storage = LocalStorageService();
  bool _rememberMe = false;
```

**`GlobalKey<FormState>` — ليه؟**
بيديك access للـ `FormState` من أي مكان في الـ code عن طريق `_formKey.currentState`. ده بيسمح إنك تستدعي `validate()` عشان تتحقق من كل الـ validators جوه الـ `Form` مع ضغطة زرار واحدة.

**`TextEditingController` — ليه اتنين منفصلين؟**
كل controller بيتحكم في text field واحد. من غيرهم مش هتقدر تقرأ الـ text برمجياً. كمان لازم تـ dispose منهم في `dispose()` عشان منعمل memory leak.

```dart
  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final remembered = await _storage.getRememberMe();
    if (!remembered) return;
    final email = await _storage.getSavedEmail();
    if (!mounted) return;
    setState(() {
      _rememberMe = true;
      _emailCtrl.text = email;
    });
  }
```

**ليه `_loadSaved()` في `initState` مش في `build`؟**
بناء الـ state في `initState` بيحصل مرة واحدة لما الـ widget يتعمل. لو حطيناها في `build`، هتتنفذ في كل إعادة بناء للـ widget. ده بيعمل loop: `setState` → `build` → `_loadSaved` → `setState` → ...

**`if (!mounted) return;` بعد الـ `await`:**
الـ `_loadSaved` بتعمل async work. لو المستخدم انتقل بسرعة من الـ login screen قبل ما الـ future تخلص، الـ widget اتـ dispose. `mounted` بيتحقق إن الـ State لسه في الـ widget tree. بدونه هيحصل `setState called after dispose` exception.

```dart
  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_rememberMe) {
      await _storage.saveRememberMe(true);
      await _storage.saveEmail(_emailCtrl.text.trim());
    } else {
      await _storage.saveRememberMe(false);
      await _storage.clearSavedEmail();
    }
    if (!mounted) return;
    context.read<LoginCubit>().login(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
  }
```

**الترتيب مهم هنا:**
1. `validate()` أول: لو الـ validation فشلت، نوقف ونعرض الـ errors. مش بنحفظ أي حاجة.
2. نحفظ الـ Remember Me preference.
3. نبعت الـ login request للـ Cubit.

**ليه بنحفظ الـ Remember Me قبل الـ login مش بعده؟**
لو حفظناه بعد الـ login، في حالة الـ login نجح وحصل error قبل الـ save (نادر جداً)، الـ email مش هيتذكر في المرة الجاية. بحفظنا قبل، ضمنا الـ preference متحفظة.

**`.trim()` على الـ email:**
المستخدم ممكن يعمل copy-paste من email client وتيجي معها مسافة في البداية أو النهاية. `trim()` بتشيل المسافات دي.

**ليه مش بنعمل `.trim()` على الـ password؟**
الـ password ممكن تكون فعلاً فيها مسافات في الأول أو الآخر — ده اختيار المستخدم. لو `trim` الـ password، ممكن يتنفي الـ login بسبب باسورد صح.

---

#### `login_cubit.dart` و `login_state.dart`

```dart
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repo) : super(LoginInitial());
  final AuthRepo _repo;

  Future<void> login({required String email, required String password}) async {
    emit(LoginLoading());
    try {
      final user = await _repo.login(email: email, password: password);
      if (isClosed) return;
      emit(_resolveState(user));
    } catch (e) {
      if (isClosed) return;
      emit(LoginFailure(e.toString()));
    }
  }

  LoginState _resolveState(AuthUserModel user) {
    if (user.isTemporaryPassword) return LoginPasswordChangeRequired(user);
    return LoginSuccess(user);
  }
}
```

**`if (isClosed) return;` — ليه هنا مش `mounted`؟**
`mounted` للـ widgets. `isClosed` للـ Cubits/Blocs. لو الـ `LoginView` اتشالت من الـ tree قبل ما الـ API call تخلص، الـ `LoginCubit` هيتـ close. لو حاولنا `emit()` بعد الـ close هيحصل exception: `"Cannot emit after close"`.

**الـ `_resolveState` method — ليه private method مش جوه الـ try/catch؟**
سهولة الـ testing. لو عملنا unit test، نقدر نستدعي `_resolveState(fakeUser)` مباشرة ونتأكد إنه بيرجع الـ state الصح من غير ما نحتاج نعمل mock للـ API.

**`LoginPasswordChangeRequired` state:**
ده الـ case الخاص بالمستخدم الجديد. الـ backend بيبعت `is_first_login: true` (mapped لـ `isTemporaryPassword` في الـ model). في الحالة دي، المستخدم اتـ authenticate بنجاح لكن لازم يغير الـ باسورد المؤقت قبل ما يكمل.

---

#### `login_listener.dart`

```dart
class LoginListener extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listener: _onStateChange,
      child: const LoginViewBody(),
    );
  }

  Future<void> _onStateChange(BuildContext context, LoginState state) async {
    if (state is LoginSuccess) {
      getIt<SessionCubit>().initFromAuth(
        typeCode: state.user.typeCode,
        userId: state.user.userId,
      );
      await _persistSession();
      if (!context.mounted) return;
      context.go(AppRouter.kHomeView);
    } else if (state is LoginPasswordChangeRequired) {
      getIt<SessionCubit>().initFromAuth(
        typeCode: state.user.typeCode,
        userId: state.user.userId,
      );
      await _persistSession();
      if (!context.mounted) return;
      context.go(AppRouter.kFirstLoginChangePasswordView, extra: state.user.userId);
    } else if (state is LoginFailure) {
      AuthSnackbar.showError(context, state.errMessage);
    }
  }

  Future<void> _persistSession() async {
    final storage = LocalStorageService();
    final rememberMe = await storage.getRememberMe();
    if (rememberMe) {
      await storage.saveIsLoggedIn(true);
    } else {
      await storage.clearIsLoggedIn();
    }
  }
}
```

**ليه نستدعي `SessionCubit.initFromAuth` هنا مش جوه `LoginCubit`؟**
`LoginCubit` معاه `AuthRepo` بس — مش المفروض يعرف عن `SessionCubit` (dependency من الـ core). ده الـ Dependency Inversion — الـ Cubit بيعمل حاجة تخصه (authenticate) وبيرجع النتيجة، والـ Listener هو اللي بيقرر ماذا يعمل بالنتيجة دي.

**`_persistSession()` — الـ logic:**
- لو `rememberMe = true`: بيحفظ `isLoggedIn = true` → في المرة الجاية التطبيق بيفتح، الـ SplashView هيعمل restore للـ session.
- لو `rememberMe = false`: بيشيل الـ flag (أو يتركها `null`) → في المرة الجاية، الـ Splash هيبعته للـ Login.

**`if (!context.mounted) return;` بعد `await _persistSession()`:**
نفس المنطق اللي شرحناه — الـ context ممكن يبقى stale بعد الـ async operation.

---

#### `login_submit_button.dart`

```dart
class LoginSubmitButton extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final isLoading = state is LoginLoading;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: isLoading
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                : Text(AppLocalizations.of(context).signIn),
          ),
        );
      },
    );
  }
}
```

**ليه الزر widget منفصل عن الـ Form؟**
عشان `BlocBuilder` يـ rebuild بس الـ button مش الـ form كلها. لو حطينا `BlocBuilder` على مستوى الـ form، كل مرة الـ state تتغير (حتى لو loading فقط) هيعيد بناء الـ email field والـ password field وكل حاجة — ده overhead غير ضروري.

**`onPressed: isLoading ? null : onPressed`:**
لما `onPressed = null` للـ ElevatedButton، Flutter تلقائياً بيجعل الزر "disabled" — بيغير لونه للـ disabled style ومش بيستجيب للـ taps. ده أبسط من إننا نعمل `IgnorePointer` أو نـ check في الـ callback.

---

#### `login_remember_me_row.dart`

```dart
Widget build(BuildContext context) {
  return Row(
    children: [
      SizedBox(
        width: 24, height: 24,
        child: Checkbox(
          value: rememberMe,
          onChanged: (v) => onChanged(v ?? false),
          activeColor: AppColors.accent,
          side: const BorderSide(color: Colors.white38, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xsmall),
        ),
      ),
      AppSpacing.w8,
      Text(AppLocalizations.of(context).rememberMe, ...),
      const Spacer(),
      TextButton(
        onPressed: () => context.push(AppRouter.kForgetPasswordView),
        child: Text(AppLocalizations.of(context).forgotPassword, ...),
      ),
    ],
  );
}
```

**`SizedBox(width: 24, height: 24)` على الـ Checkbox — ليه؟**
الـ `Checkbox` في Flutter افتراضياً بياخد مساحة أكبر من حجمه الفعلي (الـ touch target). بتحديد `SizedBox(24×24)` بنتحكم في الـ visual size من غير ما نحتاج نـ override الـ touch target.

**`onChanged: (v) => onChanged(v ?? false)` — ليه `?? false`؟**
`Checkbox.onChanged` بيبعت `bool?` مش `bool`. ممكن يكون `null` في بعض الـ platform implementations (tristate checkboxes). إحنا مش بنستخدم tristate فـ `null` معناها "مش تغيرت" وبنعاملها كـ `false`.

**`context.push(kForgetPasswordView)` مش `context.go`:**
بنريد المستخدم يقدر يرجع للـ Login من Forgot Password بالـ back button. `push` بيضيف للـ stack، `go` بيبدل الـ route.

---

### `auth_user_model.dart`

```dart
class AuthUserModel {
  final int userId;
  final String uniCode;       // "225040" - الكود الجامعي
  final String name;
  final String email;
  final String typeCode;      // "STU" | "DR" | "TA" | "ADM"
  final int level;            // 1-4 للطلبة، 100 للأدمن
  final String? department;
  final String? profilePicture;
  final bool isTemporaryPassword;  // ← أهم field

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      userId: json['user_id'] as int,
      typeCode: json['type_code'] as String,
      level: json['level'] as int? ?? 0,
      isTemporaryPassword: json['current_password'] as bool? ?? false,
      // ...
    );
  }
```

**ليه `isTemporaryPassword` اسمه `current_password` في الـ JSON؟**
الـ backend سمى الـ field ده `current_password` في الـ schema. إحنا على الـ frontend بنعمل semantic mapping — اسمه في الـ JSON مهم للـ parsing، لكن في الـ Dart code بنسميه بالاسم اللي يوضح معناه: `isTemporaryPassword`.

**`level: json['level'] as int? ?? 0`:**
`as int?` بيقول "ممكن الـ value تكون int أو null". `?? 0` يعني لو `null` نستخدم 0 كـ default. ده defensive coding — لو الـ backend ما بعتش الـ level لأي سبب، مش هيحصل crash.

**`copyWith` method:**
```dart
AuthUserModel copyWith({String? name, String? profilePicture, bool? isTemporaryPassword}) {
  return AuthUserModel(
    userId: userId,  // ثابت
    name: name ?? this.name,
    // ...
  );
}
```
بتسمح بنشئ instance جديدة بتغيير بعض الـ fields. مثلاً لو المستخدم غير اسمه:
```dart
final updated = currentUser.copyWith(name: 'New Name');
```
بدل ما تعمل instance جديدة وتحتاج تعرف كل الـ fields.

---

### `auth_remote_datasource.dart`

#### `login()` method

```dart
Future<AuthUserModel> login({required String email, required String password}) async {
  try {
    final response = await _dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    _assertOk(response);

    final data = response.data as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final userJson = data['user'] as Map<String, dynamic>;
    final user = AuthUserModel.fromJson(userJson);

    await Future.wait([
      _storage.saveAccessToken(token),
      _storage.saveUserId(user.userId),
      _storage.saveUserType(user.typeCode),
    ]);

    return user;
  } on DioException catch (e) {
    throw NetworkException.fromDioError(e);
  }
}
```

**`Future.wait([...])`:**
بينفذ الـ 3 saves بشكل parallel. لو عملناهم sequential (`await` كل واحدة)، هياخدوا وقت أطول. الـ 3 operations مش مترتبة على بعض — ممكن تحصل في نفس الوقت.

**ليه بنحفظ الـ `userId` و `typeCode` في SecureStorage؟**
الـ `SessionCubit.restoreFromStorage()` بيحتاجهم لما التطبيق يبدأ من جديد بدون login. مش مفيد إننا نحتفظ بالـ session لو مش عندنا معلومات عن المستخدم.

**`NetworkException.fromDioError(e)`:**
بيحول `DioException` الـ low-level لـ domain exception. ليه ده؟ عشان الـ layers الأعلى (Repository، Cubit) ما يعرفوش عن Dio. لو قررنا نغير HTTP client من Dio لـ http.dart، بنغير بس الـ datasource — الـ Cubit مش هيتأثر.

#### `logout()` method

```dart
Future<void> logout() async {
  try {
    await _dio.post(ApiConstants.logout);
  } on DioException catch (_) {
    // Intentionally swallowed – local session must always be cleared.
  } finally {
    await _storage.clearAll();
  }
}
```

**`finally` block:**
`_storage.clearAll()` بيحصل سواء نجح الـ server call أو فشل. ده مهم جداً — لو الـ server call فشلت (مثلاً مفيش internet)، المستخدم لازم يتـ logout محلياً. "Best-effort logout" على الـ server، guaranteed logout محلياً.

**ليه بـ blacklist الـ JWT على الـ server؟**
JWT بطبيعته صالح لحد ما يـ expire. لو المستخدم عمل logout، الـ token اللي عنده لسه صالح تقنياً. الـ blacklisting بيقول للـ server "الـ token ده إلغ صلاحيته حتى لو مش expired بعد". ده حماية في حالة الـ token اتسرق من جهاز المستخدم.

#### `verifyOtp()` method

```dart
Future<String> verifyOtp({required String email, required String otp}) async {
  final response = await _dio.post(ApiConstants.verifyOtp, data: {'email': email, 'otp': otp});
  _assertOk(response);
  final data = response.data as Map<String, dynamic>;
  return data['reset_token'] as String;
}
```

**الـ `reset_token` — ليه بيرجعه الـ OTP step؟**
ده short-lived token (عمره دقايق) بيثبت إن المستخدم ده verify الـ OTP بنجاح. بنبعته مع الـ Reset Password request عشان الـ server يتأكد إن مش حد تاني بيحاول يعمل reset من غير ما يعمل OTP. ده أكثر أماناً من إنك تبعت الـ email تاني مع الـ reset request.

---

### OTP Flow

#### `otp_view.dart`

```dart
class OtpView extends StatelessWidget {
  const OtpView({required this.email});
  final String email;

  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OtpCubit(getIt<AuthRepo>()),
      child: AuthScaffold(
        body: OtpListener(email: email),
      ),
    );
  }
}
```

**ليه `email` parameter في الـ OtpView؟**
`OtpView` تحتاج تعرف الـ email عشان:
1. تعرضه للمستخدم (`OtpEmailLabel`) — عشان يتأكد إن الـ OTP بالبريد الصح
2. تبعته مع الـ verify OTP request

الـ email بيجي من `ForgetPasswordView` عن طريق `context.push(kOtpView, extra: email)` والـ router بيستخرجه من `state.extra as String`.

---

#### `otp_input_row.dart`

```dart
class OtpInputRowState extends State<OtpInputRow> {
  late List<TextEditingController> _controllers;  // 6 controllers
  late List<FocusNode> _focusNodes;               // 6 focus nodes

  void clear() {
    for (final c in _controllers) { c.clear(); }
    _focusNodes.first.requestFocus();
  }

  String get _value => _controllers.map((c) => c.text).join();
```

**ليه State public (`OtpInputRowState`) مش private (`_OtpInputRowState`)؟**
الـ `OtpViewBody` بيستخدم `GlobalKey<OtpInputRowState>`:
```dart
final _otpRowKey = GlobalKey<OtpInputRowState>();
// ...
OtpInputRow(key: _otpRowKey)
// ...
_otpRowKey.currentState?.clear(); // لما الـ OTP غلط، نمسح وبدأ من جديد
```
لو كانت private (`_OtpInputRowState`)، الـ key ما كانتش تقدر تستخدمها من برا الملف.

**الـ auto-focus logic:**

```dart
onChanged: (v) {
  if (v.isNotEmpty && i < widget.length - 1) {
    _focusNodes[i + 1].requestFocus();  // روح للـ box الجاي
  }
  if (_value.length == widget.length) {
    widget.onCompleted(_value);  // الـ 6 boxes فيها كلها → submit
  }
},
```

**`_focusNodes[i + 1].requestFocus()`:**
لما المستخدم يكتب رقم في box رقم 0، الـ focus بيروح لـ box رقم 1 تلقائياً. ده بيعمل تجربة مستخدم سلسة — المستخدم بيكتب الـ 6 أرقام بدون ما يحتاج يضغط على كل box يدوياً.

**`maxLength: 1` + `LengthLimitingTextInputFormatter(1)`:**
اتنين عشان نأمن إن الـ field مش هتاخد أكتر من حرف واحد. `maxLength` بيحدد الـ UI limit، `LengthLimitingTextInputFormatter` بيحدد الـ input limit على مستوى الـ text processing. المزيد من الـ safety.

**`FilteringTextInputFormatter.digitsOnly`:**
بيمنع أي input غير رقمي. لو المستخدم كتب حرف أو علامة، الـ formatter بيتجاهلها.

**`AspectRatio(aspectRatio: 0.85)`:**
كل box عرضه = عرض المساحة المتاحة (الـ Expanded) وارتفاعه = عرضه × 0.85. يعني لو عرض كل box 50px، ارتفاعه 42.5px — قريب من المربع. ده بيعمل OTP boxes اللي شكلها مستطيل قصير وده الـ design المعتاد.

---

#### `otp_resend_section.dart`

```dart
class _OtpResendSectionState extends State<OtpResendSection> {
  int _seconds = 60;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds <= 0) { _timer?.cancel(); return; }
      if (mounted) setState(() => _seconds--);
    });
  }

  Widget build(BuildContext context) {
    return BlocListener<OtpCubit, OtpState>(
      listenWhen: (_, state) => state is OtpInitial,
      listener: (_, __) => _startTimer(),
      child: _seconds > 0
          ? Text('Resend code in ${_seconds}s', ...)
          : TextButton(onPressed: () => context.read<OtpCubit>().resendOtp(email: widget.email), ...),
    );
  }
}
```

**`Timer.periodic` — ليه مش `Future.delayed` في loop؟**
`Timer.periodic` بيشغل callback كل second بشكل منتظم. `Future.delayed` في loop ممكن يتأخر لو الـ app كان busy. كمان `Timer.periodic` بيرجع `Timer` object تقدر تـ cancel منه في `dispose()` — لازم تعمل cancel عشان تمنع memory leak.

**`_timer?.cancel()` في بداية `_startTimer`:**
لو المستخدم طلب Resend وهو لسه في الـ countdown، بنإلغي الـ timer القديم وبنبدأ واحد جديد من 60. `?.` (null-safe call) عشان لو الـ timer مش موجود (null) مش هيحصل NullPointerException.

**`listenWhen: (_, state) => state is OtpInitial`:**
`OtpCubit.resendOtp()` بيعمل:
1. `emit(OtpResending())`
2. API call
3. `emit(OtpInitial())` — سواء نجح أو فشل

إحنا بنستمع لـ `OtpInitial` عشان نعيد تشغيل الـ timer بعد الـ resend (سواء نجح أو فشل).

---

### Forgot Password → Reset Password Flow

#### `forget_password_cubit.dart`

```dart
Future<void> forgetPassword({required String email}) async {
  emit(ForgetPasswordLoading());
  try {
    await _repo.forgetPassword(email: email);
    emit(ForgetPasswordSuccess(email));  // بنبعت الـ email مع الـ success
  } catch (e) {
    emit(ForgetPasswordFailure(e.toString()));
  }
}
```

**ليه `ForgetPasswordSuccess` بيحمل الـ email؟**
الـ listener اللي بيستمع لـ `ForgetPasswordSuccess` محتاج يبعت المستخدم لـ `OtpView` ومحتاج الـ email عشان يبعته مع الـ navigation:
```dart
context.push(AppRouter.kOtpView, extra: state.email);
```

---

#### `reset_password_view.dart`

```dart
class ResetPasswordView extends StatelessWidget {
  final String resetToken;  // ← جاي من OtpView

  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResetPasswordCubit(getIt<AuthRepo>()),
      child: AuthScaffold(
        body: ResetPasswordListener(resetToken: resetToken),
      ),
    );
  }
}
```

**الـ `resetToken` بيمشي في الـ navigation stack:**
```
ForgetPasswordView → (email) → OtpView → (resetToken) → ResetPasswordView
```
كل شاشة بتاخد الـ output من اللي قبلها وبتبعته للتالية. ده chain of custody — المستخدم لازم يمشي الـ 3 خطوات بالترتيب.

**`PopScope(canPop: mode == ChangePasswordMode.profile)` في `ChangePasswordView`:**
```dart
child: PopScope(
  canPop: mode == ChangePasswordMode.profile,  // منع الرجوع في first-login mode
```
في الـ first-login mode، المستخدم لازم يغير الـ باسورد قبل ما يكمل. `canPop: false` بيمنع الـ back button والـ swipe-back gesture. في الـ profile mode (لما يغير باسورده اختيارياً)، يقدر يرجع عادي.

---

## 2. Feature 2 — Announcement

### بنية الـ Folders

```
lib/features/announcement/
├── data/
│   ├── datasources/
│   │   ├── announ_remote_datasource.dart      ← كل HTTP calls
│   │   └── assignment_remote_datasource.dart  ← Assignment-specific API calls
│   ├── models/
│   │   ├── announcement.dart                  ← الـ model الرئيسي
│   │   ├── announ_enums.dart                  ← Type, Target, Priority enums
│   │   ├── announ_attachment.dart             ← attachment model
│   │   ├── course_option.dart                 ← للـ course selector
│   │   ├── recipient_user.dart                ← للـ audience search
│   │   ├── add_announ_args.dart               ← navigation args للـ edit mode
│   │   └── announ_models.dart                 ← barrel export
│   ├── repos/
│   │   ├── announ_repo.dart                   ← abstract interface
│   │   └── announ_repo_impl.dart              ← implementation
│   └── services/
│       └── announcement_ws_service.dart       ← WebSocket للـ real-time
└── presentation/
    ├── extensions/
    │   ├── announcement_type_ui_ext.dart      ← UI helpers للـ enum (icon, color, label)
    │   ├── announcement_priority_ui_ext.dart  ← UI helpers للـ priority
    │   └── attachment_file_type_ui_ext.dart   ← UI helpers للـ file type
    ├── manager/
    │   ├── announ_cubit/                      ← عرض الـ announcements
    │   └── add_announ_cubit/                  ← إنشاء / تعديل announcement
    └── view/
        ├── announ_view.dart                   ← screen الـ feed
        ├── add_announ_view.dart               ← screen الإضافة
        ├── announ_details_view.dart           ← screen التفاصيل
        └── widgets/
            ├── cards/                         ← card components
            ├── home/                          ← feed components (app bar, list, tabs, filter)
            ├── details/                       ← details view components
            ├── add/                           ← add/edit form components
            └── states/                        ← loading, error, empty states
```

---

### `announcement.dart` — الـ Model الرئيسي

```dart
class Announcement {
  final String id;
  final String title;
  final String body;
  final String doctorName;
  final String subjectName;
  final String subjectCode;
  final AnnouncementType type;
  final AnnouncementTarget target;
  final AnnouncementPriority priority;
  final DateTime createdAt;
  final bool isRead;
  final List<AnnounAttachment> attachments;
  final bool isFromAdmin;
  // ... targeting fields
  final DateTime? deadline;      // للـ assignments
  final int? assignmentId;       // ربط بالـ Assignment entity
```

**ليه `id` هو `String` مش `int`؟**
الـ backend بيبعت الـ id كـ integer. لكن في الكود بنتعامل معاه كـ String عشان:
1. بعض الـ operations بتحتاج `id.toString()` للـ comparison مع data من APIs تانية
2. ممكن في المستقبل يتغير لـ UUID (String). بـ String من الأول مش محتاجين نغير الكود.

**`doctorInitials` computed property:**
```dart
String get doctorInitials {
  final parts = doctorName.trim().split(' ');
  if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  return doctorName.isNotEmpty ? doctorName[0].toUpperCase() : '?';
}
```
بتاخد أول حرف من الاسم الأول وأول حرف من الاسم التاني. "Mohamed Ali" → "MA". لو اسم واحد بس → أول حرف. لو فاضي → "?". بنستخدم ده في الـ `AnnounSubjectAvatar` اللي بيعرض الـ circle بالـ initials.

**`timeAgo` computed property:**
```dart
String get timeAgo {
  final diff = DateTime.now().difference(createdAt);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formattedDate;
}
```
بتحسب الوقت النسبي من وقت النشر. ليه هنا في الـ model مش في widget مستقل؟ عشان هي "presentation logic" بتتعلق ببيانات الـ model مباشرة. ممكن تتستخدم من أماكن مختلفة (card، details، notification) من غير ما تكرر الـ logic.

**`toJson()` للـ patch/update:**
```dart
Map<String, dynamic> toJson() => {
  'title': title,
  'content': body,
  'announcement_type': type.toApiString,
  // ...
  if (targetCourseId != null) 'target_course_id': targetCourseId,
};
```
الـ `if (field != null)` بتضمن إننا مش بنبعت fields فاضية للـ API. بعض الـ APIs بتعتبر `null` في الـ JSON كـ "امسح القيمة دي" — مش عايزين ده.

---

### `announ_cubit.dart` — مركز منطق الـ Feed

#### الـ 4 Load Methods

```dart
Future<void> loadForStudent() async {
  emit(AnnounLoading());
  final all = await _repo.getAllAnnouncements();
  emit(AnnounLoaded(primary: all));
}

Future<void> loadForDoctor() async {
  emit(AnnounLoading());
  final results = await Future.wait([
    _repo.getMyAnnouncements(),      // اللي أنا بعتها
    _repo.getAllAnnouncements(),      // كل الـ announcements (من Admin)
  ]);
  final adminOnly = results[1].where((a) => a.authorId != _doctorUserId).toList();
  emit(AnnounLoaded(
    primary: results[0],    // My Posts tab
    secondary: adminOnly,   // Admin tab
    activeTab: AnnounTab.mine,
  ));
}

Future<void> loadForAdmin() async {
  emit(AnnounLoading());
  final sent = await _repo.getAdminAnnouncements();
  emit(AnnounLoaded(primary: sent));
}
```

**`Future.wait` في `loadForDoctor`:**
الـ doctor محتاج اتنين API calls: posts بتاعته + كل الـ announcements من admin. لو عملناهم sequential، هياخدوا وقت ضعف. `Future.wait` بيشغلهم في نفس الوقت.

**`adminOnly = results[1].where((a) => a.authorId != _doctorUserId)`:**
الـ doctor في الـ "Admin Tab" محتاج يشوف announcements من الـ Admin فقط — مش posts هو عملها. `getAllAnnouncements()` بيجيب كل الـ announcements، فبنفلتر اللي authorId بتاعها مش هو.

**`_doctorUserId`:**
بيتحدد من `loadForRole(role, userId: userId)`. في `AnnounView`:
```dart
final userId = session is SessionAuthenticated ? session.userId : 0;
AnnounCubit(getIt<AnnounRepo>())..loadForRole(role, userId: userId)
```
بنجيبه من `SessionCubit` اللي معاه الـ session data.

---

#### `silentRefresh` — الـ WebSocket Update

```dart
Future<void> silentRefresh(AnnounRole role) async {
  final current = state;
  if (current is! AnnounLoaded) return;  // مش هنعمل refresh لو مش في loaded state
  try {
    // نفس الـ logic بدون emit(AnnounLoading())
    final all = await _repo.getAllAnnouncements();
    if (isClosed) return;
    emit((state as AnnounLoaded? ?? current).copyWith(primary: all));
  } catch (_) {
    // silently ignore — المستخدم لسه يشوف الـ data القديمة
  }
}
```

**ليه `silentRefresh` مش بيعمل `emit(AnnounLoading())`؟**
الـ `AnnounLoading` بتعمل loading skeleton على الشاشة — بيشيل كل الـ announcements ويعرض skeleton. لو جاء announcement جديد عبر WebSocket، مش عايزين نبعبص الـ user experience ونعرض skeleton. بدل كده، بنجيب الـ data الجديدة في الـ background وبنعمل update للـ list.

**`(state as AnnounLoaded? ?? current)`:**
ممكن الـ state اتغيرت أثناء الـ async operation. بنحاول نستخدم الـ current state لو لسه `AnnounLoaded`، لو لأ بنستخدم الـ `current` اللي حفظناه قبل الـ await.

---

#### Operations على الـ Local State (من غير API calls)

```dart
void localDelete(String id) {
  final current = state;
  if (current is! AnnounLoaded) return;
  emit(current.copyWith(
    primary: current.primary.where((a) => a.id != id).toList(),
    secondary: current.secondary.where((a) => a.id != id).toList(),
  ));
}

void localMarkRead(String id) {
  final current = state;
  if (current is! AnnounLoaded) return;
  emit(current.copyWith(
    primary: current.primary.map((a) => a.id == id ? a.copyWith(isRead: true) : a).toList(),
    secondary: current.secondary.map((a) => a.id == id ? a.copyWith(isRead: true) : a).toList(),
  ));
}

void prependAnnouncement(Announcement ann) {
  final current = state;
  if (current is! AnnounLoaded) return;
  emit(current.copyWith(primary: [ann, ...current.primary]));
}
```

**ليه عندنا `localDelete` بجانب `deleteAnnouncement`؟**

| الـ method | متى بتستخدم؟ |
|-----------|-------------|
| `deleteAnnouncement(id)` | بتعمل API call + local update (من details view) |
| `localDelete(id)` | بتعمل local update بس (من `AnnouncementChangeNotifier`) |

الـ `AnnouncementChangeNotifier` هو "event bus" بين الـ screens. لما حد يعمل delete من الـ details view، بيـ notify الـ feed screen إنه يعمل `localDelete` من غير API call تاني.

---

#### `announ_state.dart` — الـ `AnnounLoaded` State

```dart
final class AnnounLoaded extends AnnounState {
  final List<Announcement> primary;      // My Posts (للـ doctor) أو All Posts (للـ student)
  final List<Announcement> secondary;   // Admin Posts (للـ doctor فقط)
  final AnnounTab activeTab;            // mine | admin
  final AnnouncementType? activeFilter; // filter بالـ type
  final AnnouncementPriority? priorityFilter;

  List<Announcement> get current {
    List<Announcement> list = activeTab == AnnounTab.admin ? secondary : primary;
    if (activeFilter != null) {
      list = list.where((a) => a.type == activeFilter).toList();
    }
    if (priorityFilter != null) {
      list = list.where((a) => a.priority == priorityFilter).toList();
    }
    return list;
  }
```

**`get current` — الـ computed filtered list:**
بدل ما نعمل `emit` state جديدة كل ما حد يفلتر، بنحفظ الـ filter في الـ state ونحسب الـ filtered list تلقائياً في الـ getter. الـ `AnnounList` بتستخدم `state.current` وبتاخد الـ filtered results دايماً.

**`copyWith` مع `clearFilter` و `clearPriorityFilter`:**
```dart
AnnounLoaded copyWith({
  AnnouncementType? activeFilter,
  bool clearFilter = false,
  // ...
}) {
  return AnnounLoaded(
    activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
  );
}
```
المشكلة في Dart: `copyWith` ما تقدرش تفرق بين `copyWith(activeFilter: null)` (مش عايز تغيير) و`copyWith(activeFilter: null)` (عايز تمسح الـ filter). الـ trick هو إضافة flag `clearFilter: true` لما عايز تمسح. ده pattern معتاد في Flutter.

---

### `announcement_ws_service.dart` — Real-time Updates

```dart
class AnnouncementWsService {
  final StreamController<int> _controller = StreamController<int>.broadcast();
  Stream<int> get newAnnouncements => _controller.stream;

  Future<void> ensureConnected() async {
    final userId = await _storage.getUserId();
    final token = await _storage.getAccessToken();
    if (userId == null || token == null) return;
    if (isConnected && _connectedUserId == userId) return;  // مش هنتوصل مرتين
    if (isConnected) disconnect();
    await _connect(userId, token);
  }

  Future<void> _connect(int userId, String token) async {
    final url = '${ApiConstants.wsAnnouncements(userId)}?token=$token';
    _socket = await WebSocket.connect(url);
    _connectedUserId = userId;

    _sub = _socket!.listen(
      _onData,
      onDone: () => _scheduleReconnect(userId, token),
      onError: (_) => _scheduleReconnect(userId, token),
    );
  }

  void _onData(dynamic raw) {
    final text = raw as String;
    if (!text.contains('new_announcement')) return;
    final idMatch = RegExp(r'"announcement_id"\s*:\s*(\d+)').firstMatch(text);
    if (idMatch != null) {
      _controller.add(int.parse(idMatch.group(1)!));
    }
  }

  void _scheduleReconnect(int userId, String token) {
    _socket = null;
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_controller.isClosed) _connect(userId, token);
    });
  }
}
```

**`StreamController.broadcast()`:**
بيسمح لأكتر من subscriber يستمع لنفس الـ stream. بدون `broadcast()` الـ stream يكون single-subscriber فقط — لو حاول تاني يستمع هيحصل error.

**ليه بنعمل RegEx parse بدل `jsonDecode`؟**
الـ comment في الكود بيقول "Lightweight parse — we only need announcement_id". الـ JSON الكامل ممكن يكون كبير، لكن كل اللي محتاجينه هو الـ id. الـ RegEx أسرع من parse الـ JSON كاملاً وبعدين نجيب field واحد.

**`_scheduleReconnect` — الـ auto-reconnect:**
لو الـ connection اتكسر (internet انقطع أو الـ server restart)، بننتظر 5 ثواني وبنحاول نتوصل من جديد. ده بيعمل persistent connection — المستخدم دايماً هياخد الـ real-time updates حتى لو الـ connection اتكسر مؤقتاً.

---

### `announ_view_body.dart` — الـ Feed Screen

```dart
class _AnnounViewBodyState extends State<AnnounViewBody> {
  StreamSubscription<int>? _wsSub;

  void initState() {
    getIt<AnnouncementChangeNotifier>().addListener(_onAnnouncementChanged);
    _connectWs();
  }

  void _connectWs() {
    final wsService = getIt<AnnouncementWsService>();
    wsService.ensureConnected();
    _wsSub = wsService.newAnnouncements.listen((_) {
      if (mounted) context.read<AnnounCubit>().silentRefresh(widget.role);
    });
  }

  void dispose() {
    _wsSub?.cancel();
    getIt<AnnouncementChangeNotifier>().removeListener(_onAnnouncementChanged);
    super.dispose();
  }
```

**ليه `_wsSub?.cancel()` في `dispose`؟**
لو المستخدم روح لـ tab تاني (Chat مثلاً)، الـ `AnnounViewBody` بتتشال من الشجرة ويتعمل لها `dispose`. لو منعملش `cancel` للـ subscription، الـ stream listener هيفضل شغال في الـ background حتى لو الـ view مش موجودة — ده memory leak وممكن يسبب errors لو حاول يـ update state لـ widget مش موجودة.

**`AnnouncementChangeNotifier`:**
ده `ChangeNotifier` (مش Cubit) يشتغل كـ event bus. لما حد يعمل edit/delete/add من أي screen، بيـ notify الـ `AnnounViewBody` اللي بتـ update الـ list locally:

```dart
void _onAnnouncementChanged() {
  final notifier = getIt<AnnouncementChangeNotifier>();
  final cubit = context.read<AnnounCubit>();
  if (notifier.replaced != null) {
    cubit.replaceAnnouncement(notifier.replaced!);
  } else if (notifier.deletedId != null) {
    cubit.localDelete(notifier.deletedId!);
  } else if (notifier.markedReadId != null) {
    cubit.localMarkRead(notifier.markedReadId!);
  } else if (notifier.added != null) {
    cubit.prependAnnouncement(notifier.added!);
  }
}
```

**ليه مش بنعمل `silentRefresh` بدل الـ local operations؟**
لأن `silentRefresh` بيعمل API call. الـ local operations (replaceAnnouncement، localDelete) بيعملوا update في الـ memory فوراً من غير network call — الـ UX بيكون instant. الـ data كانت جاية من الـ screen التانية (details view) فهي already accurate.

---

#### `_buildLoaded` — بناء الـ Feed بحسب الـ Role

```dart
Widget _buildLoaded(BuildContext context, AnnounLoaded state) {
  final isDoctor = widget.role == AnnounRole.doctor;
  final isAdmin = widget.role == AnnounRole.admin;

  return RefreshIndicator(
    onRefresh: () => cubit.refresh(widget.role),
    child: CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        if (isDoctor)
          SliverToBoxAdapter(child: AnnounTabBar(...)),    // My Posts | Admin tab
        if (!isAdmin && !(isDoctor && state.activeTab == AnnounTab.admin))
          SliverToBoxAdapter(child: AnnounFilterRow(...)), // filter chips
        SliverToBoxAdapter(child: AnnounList(announcements: state.current)),
      ],
    ),
  );
}
```

**`CustomScrollView` + `SliverToBoxAdapter`:**
الـ `RefreshIndicator` بيحتاج scrollable widget جوه. `CustomScrollView` بيدي flexibility إننا نضيف slivers بشرط مختلفة. الـ `SliverToBoxAdapter` بيحول أي widget عادي لـ sliver.

**ليه مش بنستخدم `ListView`؟**
`ListView` بيحتاج column of items وكلهم في axis واحد. إحنا عايزين نضيف headers وtabs وfilters فوق الـ list — ده بيحتاج `CustomScrollView`.

**`AlwaysScrollableScrollPhysics`:**
بيخلي `RefreshIndicator` يشتغل حتى لو الـ list فارغة أو قصيرة من غير ما تحتاج scroll. من غيره، لو الـ list كانت قصيرة، المستخدم مش يقدر يعمل pull-to-refresh.

---

### `announ_card.dart` — Staggered Animation

```dart
class AnnounCard extends StatelessWidget {
  final int index;

  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 60),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        ),
      ),
      child: AnnounCardContent(announcement: announcement),
    );
  }
}
```

**`TweenAnimationBuilder` — إيه ده؟**
بيعمل animation **مرة واحدة** لما الـ widget يظهر (مش بيكرر). البداية `begin: 0`، النهاية `end: 1`. مش محتاج `AnimationController` أو `StatefulWidget` — هو بيتحكم في نفسه.

**`Duration(milliseconds: 350 + index * 60)`:**
الـ card الأولى بتظهر في 350ms. الثانية في 410ms. الثالثة في 470ms. ده بيعمل staggered effect — الـ cards بتظهر واحدة ورا التانية مش كلها مع بعض.

**`Transform.translate(offset: Offset(0, 20 * (1 - value)))`:**
في بداية الـ animation، `value = 0` فالـ offset = `(0, 20)` يعني الـ card تحت موضعها بـ 20px. لما `value` بتوصل `1`، الـ offset = `(0, 0)` يعني الـ card في موضعها الطبيعي. ده بيعمل "slide up while fading in" effect.

**ليه `child` parameter في `TweenAnimationBuilder`؟**
الـ `child` parameter بيتبنى مرة واحدة بس — مش في كل frame. الـ `AnnounCardContent` هو الجزء الثابت اللي مش بيتغير مع الـ animation. لو حطيناه مباشرة في الـ builder، كان هيتبنى من جديد في كل frame (عشرات المرات في الثانية).

---

### `add_announ_cubit.dart` — الأكثر تعقيداً

#### `_buildInitial` — Edit Mode

```dart
static AddAnnounState _buildInitial(AnnounRole role, Announcement? toEdit) {
  if (toEdit == null) return AddAnnounState.initial(role);

  // لو في edit mode، بنحدد الـ initial state من الـ announcement الموجود
  final preSelectedOptions = toEdit.targetCourseId != null
      ? {toEdit.targetCourseId!}
      : const <String>{};

  // Restore admin audience
  AdminUserType? adminUserType;
  if (role == AnnounRole.admin) {
    switch (toEdit.target) {
      case AnnouncementTarget.all:
        adminUserType = AdminUserType.all;
      case AnnouncementTarget.users:
        adminUserType = AdminUserType.specificUsers;
        selectedRecipientIds = toEdit.targetUserIds.toSet();
      // ...
    }
  }
```

**ليه `_buildInitial` هي `static` method؟**
الـ `super(initialState)` في الـ constructor بيحتاج يتحدد قبل ما أي شيء تاني يحصل في الـ constructor. `static` methods تقدر تتاخد كـ expressions في الـ `super()` call — الـ instance methods مش تقدر.

**الـ Edit Mode Logic:**
لما المستخدم يفتح announcement بيعدله، الـ Form لازم تبدأ بالقيم الحالية. `_buildInitial` بتقرأ الـ `Announcement` الموجود وبتعمل منه `AddAnnounState` مكون فيها كل الـ fields اللي اتختاروا قبل كده. ده بيسمح للمستخدم يشوف ما اختاره قبل كده ويعدل عليه.

#### `post()` method — الأعقد في الـ Codebase

الـ `post()` method بتتعامل مع 4 cases مختلفة:

**Case 1: Admin + Multiple Levels:**
```dart
if (state.role == AnnounRole.admin &&
    state.adminUserType == AdminUserType.students &&
    state.selectedLevels.length > 1) {
  // إبعت announcement منفصل لكل level
  final years = state.selectedLevels.map((l) => int.parse(l.replaceAll('Level ', ''))).toList();
  await Future.wait(years.map((y) => _postAnnouncement(overrideYear: y)));
}
```

**ليه announcement منفصل لكل level؟**
الـ API بيقبل `target_year` واحد بس في كل announcement. لو عايزين نبعت لـ Level 2 وـ Level 3 في نفس الوقت، لازم نعمل announcement لكل level. `Future.wait` بيعملهم في نفس الوقت.

**Case 2: Doctor + Multiple Courses:**
```dart
final courseIds = state.selectedOptions.toList();
final results = await Future.wait(
  courseIds.map((id) => _postAnnouncement(courseId: id)),
);
```
الـ Doctor ممكن يختار أكتر من course. بنعمل announcement منفصل لكل course.

**Case 3: Assignment:**
```dart
if (state.postType == AnnouncementType.assignment) {
  await Future.wait(courseIds.map((id) => _createAssignment(courseId: id ?? '')));
}
```
الـ assignment بيتعمل بطريقة مختلفة — بيتعمل `Assignment` entity أول، والـ backend بيعمل `Announcement` linked إليه تلقائياً.

**`_toBackendFileType` — file type detection:**
```dart
static String _toBackendFileType(AddAnnounAttachmentItem item) {
  if (item.isLink) return 'link';
  final n = item.name.toLowerCase();
  if (n.endsWith('.pdf')) return 'pdf';
  if (n.endsWith('.jpg') || n.endsWith('.jpeg') || ...) return 'image';
  if (n.endsWith('.doc') || n.endsWith('.docx')) return 'word';
  // ...
  return 'file';
}
```

**ليه بنكتشف الـ type من الـ extension مش من الـ MIME type؟**
لأن المستخدم ممكن يختار file من الـ gallery أو من الـ files app. في Android وـ iOS، الـ MIME type مش دايماً متاح أو دقيق. الـ extension أكثر موثوقية في معظم الحالات.

---

## 3. Feature 3 — Profile

### بنية الـ Folders

```
lib/features/profile/
├── data/
│   ├── datasources/
│   │   └── profile_remote_datasource.dart  ← HTTP calls
│   ├── models/
│   │   ├── profile_user.dart               ← المستخدم
│   │   ├── profile_role.dart               ← student/doctor/ta/admin enum
│   │   ├── contact_request.dart            ← "Contact Us" request model
│   │   ├── contact_model.dart              ← server response
│   │   ├── issue_type.dart                 ← نوع المشكلة (bug, feature, etc)
│   │   └── profile_models.dart             ← barrel export
│   └── repos/
│       ├── profile_repo.dart
│       └── profile_repo_impl.dart
└── presentation/
    ├── manager/
    │   ├── profile_cubit/                  ← تحميل وتعديل بيانات المستخدم
    │   ├── change_password_cubit/          ← تغيير الباسورد
    │   └── contact_cubit/                  ← إرسال رسالة "Contact Us"
    └── view/
        ├── profile_view.dart               ← creates ProfileCubit
        ├── change_password_view.dart       ← creates ChangePasswordCubit
        └── widgets/
            ├── header/                     ← avatar, initials, role badge, level chip
            ├── sections/                   ← info, settings, help, about, logout
            ├── common/                     ← shared tiles, cards, section headers
            ├── change_password/            ← form, requirements panel
            └── profile_view_body.dart      ← routes between loading/error/loaded
```

---

### `profile_view.dart`

```dart
class ProfileView extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(getIt<ProfileRepo>())..load(),
      child: const ProfileViewBody(),
    );
  }
}
```

**`..load()` — Cascade بعد الـ constructor:**
`..` هو cascade operator. `ProfileCubit(repo)..load()` يعني:
1. اعمل `ProfileCubit(repo)`
2. على نفس الـ object، استدعي `load()`
3. الـ expression كله بيرجع `ProfileCubit` object (مش نتيجة `load()`)

ده equivalent لـ:
```dart
final cubit = ProfileCubit(getIt<ProfileRepo>());
cubit.load();
return BlocProvider(create: (_) => cubit, ...)
```
لكن أقصر وأنظف.

---

### `profile_view_body.dart`

```dart
Widget build(BuildContext context) {
  return BlocBuilder<ProfileCubit, ProfileState>(
    builder: (context, state) {
      if (state is ProfileLoading || state is ProfileInitial) return ProfileLoadingView();
      if (state is ProfileError) return ProfileErrorView(message: state.message, ...);

      final user = switch (state) {
        ProfileLoaded s => s.user,
        ProfileUpdating s => s.user,
        ProfileUpdateSuccess s => s.user,
        _ => null,
      };

      if (user == null) return ProfileLoadingView();
      return ProfileLoadedView(user: user);
    },
  );
}
```

**`switch` expression بدل `if-else if` chain:**
Dart 3 عنده switch expressions:
```dart
final user = switch (state) {
  ProfileLoaded s => s.user,
  ProfileUpdating s => s.user,
  ProfileUpdateSuccess s => s.user,
  _ => null,
};
```
أوضح وأنظف من:
```dart
String? user;
if (state is ProfileLoaded) user = state.user;
else if (state is ProfileUpdating) user = state.user;
// ...
```

**ليه `ProfileUpdating` بيحمل `user`؟**
لما المستخدم يعدل اسمه، إحنا عايزين نعرض الـ profile page بالـ user data القديمة أثناء الـ API call. بدون ما نخبي الـ UI ونعرض loading. `ProfileUpdating` بيحتوي على الـ user data الحالية عشان الـ `ProfileLoadedView` لسه يعرضها.

---

### `profile_cubit.dart`

```dart
Future<void> updateName(String name) async {
  final current = state;
  if (current is! ProfileLoaded) return;
  emit(ProfileUpdating(current.user));  // عرض الـ UI بدون تغيير
  try {
    await _repo.updateName(name);
    final updated = current.user.copyWith(name: name);
    emit(ProfileUpdateSuccess(updated));
    emit(ProfileLoaded(updated));       // رجع للـ loaded state بالاسم الجديد
  } catch (e) {
    emit(ProfileError(e.toString()));
    emit(ProfileLoaded(current.user));  // رجع للـ loaded state بالاسم القديم
  }
}
```

**Double emit بعد النجاح: `ProfileUpdateSuccess` ثم `ProfileLoaded`:**
1. `ProfileUpdateSuccess` بتعمل visual feedback (ممكن تعرض snackbar "Name updated!")
2. فوراً بعدها `ProfileLoaded` عشان الـ UI يفضل في الحالة العادية

لو عملنا emit لـ `ProfileLoaded` بس من غير `ProfileUpdateSuccess`، مش هيكون في فرصة نعرض الـ success feedback.

**Double emit في حالة الـ error: `ProfileError` ثم `ProfileLoaded(current.user)`:**
نعرض الـ error (ممكن error screen أو snackbar) ثم نرجع للـ loaded state بالبيانات القديمة. المستخدم مش المفروض يشوف error screen ويفضل فيها — إحنا بس عايزين نعلمه بالـ error وبعدين يرجع يكمل استخدام الـ profile.

---

### `profile_loaded_view.dart`

```dart
Widget build(BuildContext context) {
  return Scaffold(
    body: Column(
      children: [
        const ProfileAppBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ProfileCubit>().load(),
            child: CustomScrollView(
              physics: AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(children: [
                    ProfileHeader(user: user),
                    AppSpacing.h8,
                    ProfileInfoSection(user: user),
                    AppSpacing.h4,
                    const ProfileSettingsSection(),
                    AppSpacing.h4,
                    const ProfileHelpSection(),
                    AppSpacing.h4,
                    const ProfileAboutSection(),
                    AppSpacing.h16,
                    const ProfileLogoutSection(),
                    AppSpacing.h32,
                  ]),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
```

**ليه `CustomScrollView` + `SliverToBoxAdapter(Column(...))`؟**
`RefreshIndicator` بيحتاج scrollable child. بعدين كل الـ content في column واحدة. بدل `ListView` (اللي بيحتاج items موحدة) بنستخدم `CustomScrollView` + `SliverToBoxAdapter` واللي جوه Column عادية. ده أبسط من إننا نحول كل section لـ sliver.

**`AlwaysScrollableScrollPhysics`:**
نفس السبب في الـ Announcements — عشان `RefreshIndicator` يشتغل حتى لو الـ content مش كبير بما يكفي للـ scroll.

---

### `profile_settings_section.dart` — Theme & Language

```dart
static ProfileThemeOption _modeToOption(ThemeMode mode) => switch (mode) {
  ThemeMode.dark   => ProfileThemeOption.dark,
  ThemeMode.system => ProfileThemeOption.system,
  _                => ProfileThemeOption.light,
};

static ThemeMode _optionToMode(ProfileThemeOption option) => switch (option) {
  ProfileThemeOption.dark   => ThemeMode.dark,
  ProfileThemeOption.system => ThemeMode.system,
  _                         => ThemeMode.light,
};
```

**Bidirectional converters — ليه؟**
`SettingsCubit` بيستخدم `ThemeMode` (Flutter enum). `ProfileSettingsSection` بيعمل UI بـ `ProfileThemeOption` (custom enum بيحمل icon وlabel). المحولين بيترجموا بينهم:
- `_modeToOption`: ThemeMode → ProfileThemeOption (لعرض الـ UI)
- `_optionToMode`: ProfileThemeOption → ThemeMode (لما المستخدم يختار)

**`BlocBuilder<SettingsCubit, SettingsState>`:**
الـ Settings section بيحتاج يعمل rebuild لما الـ theme أو الـ language بيتغير — عشان يعمل update للـ subtitle (من "Dark Mode" لـ "Light Mode" مثلاً). الـ `SettingsCubit` موجود في الـ root (من `main.dart`) فيقدر يوصله أي widget في أي مكان بـ `context.read<SettingsCubit>()`.

```dart
void _showThemePicker(BuildContext context, SettingsCubit cubit, ProfileThemeOption current) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => ProfilePickerSheet<ProfileThemeOption>(
      title: l10n.appearance,
      options: ProfileThemeOption.values,
      selected: current,
      labelOf: (o) => _themeLabel(l10n, o),
      iconOf: (o) => o.icon,
      onSelected: (v) {
        cubit.setThemeMode(_optionToMode(v));
        Navigator.of(context).pop();
      },
    ),
  );
}
```

**`ProfilePickerSheet<T>` — Generic Widget:**
الـ sheet ده بيقبل `T` أي type. بنستخدمه لـ theme options وبنستخدمه تاني لـ language options — نفس الـ widget، نفس الـ design، data مختلفة. `labelOf` و `iconOf` هم functions بتحول الـ option لـ text وـ icon، وده بيخلي الـ widget generic فعلاً.

**`backgroundColor: Colors.transparent` على `showModalBottomSheet`:**
عشان الـ sheet widget نفسه (جواه) بيعمل الـ background بشكل مخصص مع الـ rounded corners. لو تركنا الـ default background، هيظهر background أبيض وراء الـ rounded sheet وده بيشوه الـ design.

---

### `profile_logout_section.dart` — الـ Logout Flow

```dart
Future<void> _confirm(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const ProfileLogoutDialog(),
  );
  if (confirmed != true || !context.mounted) return;

  await getIt<AuthRepo>().logout();        // 1. Blacklist JWT on server
  await LocalStorageService().clearIsLoggedIn();  // 2. Clear session flag
  getIt<SessionCubit>().clear();           // 3. Clear in-memory session
  if (context.mounted) context.go(AppRouter.kLoginView);  // 4. Navigate
}
```

**الـ 4 خطوات بالترتيب:**

1. `AuthRepo.logout()` → بيبعت request للـ server يعمل blacklist للـ JWT + بيمسح الـ SecureStorage (token, userId, userType)
2. `LocalStorageService().clearIsLoggedIn()` → بيمسح `isLoggedIn` flag من SharedPreferences
3. `SessionCubit.clear()` → بيعمل emit `SessionUnauthenticated` في الـ in-memory state
4. `context.go(kLoginView)` → بيروح للـ login

**ليه 3 و4 بالترتيب ده؟**
`SessionCubit.clear()` بيعمل emit `SessionUnauthenticated`. الـ `HomeViewBody` بيستمع لده ويعمل navigate للـ login. لو `context.go` جاء قبل، ممكن يحصل double navigation. بتقديم `SessionCubit.clear()` والـ `HomeViewBody` listener بيعمل navigation نفسه، أو بعمل `context.go` بعده كضمان إضافي.

**`showDialog<bool>`:**
الـ dialog بيرجع `true` لو المستخدم ضغط "Logout" و`false` لو ضغط "Cancel" و`null` لو دوس برا الـ dialog أو الـ back button. بنتحقق من `confirmed != true` عشان نتجاهل الـ `null` وـ `false`.

---

### `change_password_view.dart` — Mode System

```dart
class ChangePasswordView extends StatelessWidget {
  final ChangePasswordMode mode;  // profile | firstLogin
  final int? userId;              // بس في firstLogin mode

  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChangePasswordCubit(getIt<ProfileRepo>()),
      child: PopScope(
        canPop: mode == ChangePasswordMode.profile,
        child: Scaffold(
          appBar: ChangePasswordAppBar(mode: mode),
          body: ChangePasswordBody(mode: mode, userId: userId),
        ),
      ),
    );
  }
}
```

**`ChangePasswordMode` enum:**
```dart
enum ChangePasswordMode { profile, firstLogin }
```

نفس الـ screen بتستخدم في حالتين:
1. **`profile`**: المستخدم بيختار يغير باسورده من الـ profile. يقدر يرجع (back button متاح).
2. **`firstLogin`**: المستخدم الجديد بيجبر يغير الـ باسورد المؤقت. مش يقدر يرجع (`canPop: false`).

**`PopScope(canPop: mode == ChangePasswordMode.profile)`:**
`PopScope` هو replacement لـ `WillPopScope` في Flutter 3.12+. `canPop: false` بيمنع كل أنواع الـ back navigation (hardware back button، swipe gesture، system back).

**ليه `userId` بس في `firstLogin` mode؟**
في الـ `firstLogin` mode، بعد ما المستخدم يغير الـ باسورد، بنحتاج نحفظ flag `password_changed_$userId = true` في SharedPreferences (عشان الـ Splash في المرة الجاية ما يبعتوش لـ change password تاني). الـ `userId` ضروري عشان نعمل key مرتبط بالمستخدم (مش flag عام).

في الـ `profile` mode مش محتاجين ده لأن الـ first login check مش بيحصل.

---

### `profile_remote_datasource.dart`

```dart
ProfileUser _parseUser(Map<String, dynamic> json) {
  return ProfileUser(
    id: json['user_id'].toString(),
    uniCode: json['uni_code'] as String? ?? json['user_id'].toString(),
    role: _roleFromTypeCode(json['type_code'] as String),
    level: json['level'] as int?,
  );
}

ProfileRole _roleFromTypeCode(String typeCode) {
  switch (typeCode.toUpperCase()) {
    case 'DR': return ProfileRole.doctor;
    case 'TA': return ProfileRole.ta;
    case 'ADM': return ProfileRole.admin;
    default: return ProfileRole.student;
  }
}
```

**`.toUpperCase()` على `typeCode`:**
دفاعياً ضد حالة الـ backend بيبعت lowercase أو mixed case. لو الـ backend بعت `"stu"` بدل `"STU"`، بدون `.toUpperCase()` كانت هترجع `ProfileRole.student` من الـ `default` case وده coincidence. باستخدام `.toUpperCase()`، بنضمن consistency.

**`uniCode: json['uni_code'] as String? ?? json['user_id'].toString()`:**
لو الـ `uni_code` مش موجود في الـ response، بنستخدم `user_id` كـ fallback. الـ `uniCode` بيعرضه في الـ profile كـ "Student ID" — أفضل نعرض شيء بدل ما نعرض فراغ.

---

## 4. الـ Flow الكامل بين الـ 3 Features

```
                    ┌─────────────────────────────────────────────────┐
                    │              Authentication Flow                  │
                    └─────────────────────────────────────────────────┘

SplashView ─────────────────────────────────────────────────────────────────────►
(hasToken && !isLoggedIn → ClearToken → LoginView)
(hasSeenOnboarding && !hasToken → LoginView)

LoginView (LoginCubit)
  ├── User enters email + password
  ├── _submit() → validate() → LoginCubit.login()
  │     ├── AuthRemoteDatasource.login()
  │     │     ├── POST /auth/login
  │     │     └── saves token + userId + typeCode → SecureStorage
  │     └── emit state
  │
  ├── [LoginSuccess]
  │     ├── SessionCubit.initFromAuth() → emit SessionAuthenticated
  │     ├── saveIsLoggedIn(true) if rememberMe
  │     └── context.go(HomeView) ──────────────────────────────────────────────────►
  │                                                                    HomeView
  │                                                                    (Role-based)
  ├── [LoginPasswordChangeRequired]
  │     ├── SessionCubit.initFromAuth()
  │     ├── saveIsLoggedIn(true)
  │     └── context.go(ChangePasswordView, extra: userId)
  │           ├── ChangePasswordCubit.changePassword()
  │           ├── [Success] savePasswordChanged(userId) → context.go(HomeView)
  │           └── [PopScope canPop: false] ← cannot go back
  │
  └── [LoginFailure]
        └── AuthSnackbar.showError()

Forgot Password sub-flow:
LoginView ──push──► ForgetPasswordView ──push──► OtpView ──push──► ResetPasswordView
                    (email) ──────────────────────► (email) ─────────► (resetToken)
                    ForgetPasswordCubit            OtpCubit            ResetPasswordCubit
                    .forgetPassword()              .verifyOtp()        .resetPassword()
                    POST /auth/forgot               POST /verify-otp   POST /reset-password
                    → emit(success(email))          → reset_token      → emit(success)
                    → context.push(OtpView)         → context.push     → context.go(Login)

                    ┌─────────────────────────────────────────────────┐
                    │               Announcement Flow                   │
                    └─────────────────────────────────────────────────┘

HomeView (role-aware)
  ├── [Admin] → AnnounView(role: admin) + FAB
  └── [Doctor/Student] → BottomNav[AnnounView(role), ChatView, CourseView, ProfileView]

AnnounView
  ├── BlocProvider(AnnounCubit..loadForRole(role, userId))
  └── AnnounViewBody
        ├── initState():
        │     ├── AnnouncementChangeNotifier.addListener(_onAnnouncementChanged)
        │     └── AnnouncementWsService.ensureConnected()
        │           └── WebSocket → _controller.add(announcementId) on new post
        │                 └── silentRefresh() ← background update
        │
        ├── BlocBuilder<AnnounCubit>
        │     ├── AnnounLoading → Skeleton
        │     ├── AnnounError → ErrorState with retry
        │     └── AnnounLoaded
        │           ├── [Doctor] AnnounTabBar (Mine | Admin)
        │           ├── AnnounFilterRow (Normal | Assignment | Admin)
        │           └── AnnounList
        │                 └── AnnounCard × N (staggered animation)
        │                       └── [tap] → AnnounDetailsView
        │                             ├── AnnouncementChangeNotifier.notifyDeleted(id)
        │                             └── AnnouncementChangeNotifier.notifyReplaced(updated)
        │
        └── FAB (Doctor/Admin) ──push──► AddAnnounView
              ├── AddAnnounCubit.loadDoctorCourses()
              ├── Form: title, body, priority, type, audience, attachments, deadline
              └── [post()] → API → AnnouncementChangeNotifier.notifyAdded(ann)
                                        └── AnnounViewBody._onAnnouncementChanged()
                                              └── cubit.prependAnnouncement(ann)

                    ┌─────────────────────────────────────────────────┐
                    │                  Profile Flow                     │
                    └─────────────────────────────────────────────────┘

ProfileView
  ├── BlocProvider(ProfileCubit..load())
  │     └── GET /users/me → ProfileUser
  │
  └── ProfileViewBody (BlocBuilder)
        ├── ProfileLoading → ProfileLoadingView (shimmer)
        ├── ProfileError → ProfileErrorView (retry button)
        └── ProfileLoaded/Updating/UpdateSuccess
              └── ProfileLoadedView
                    ├── ProfileHeader (avatar, name, role badge, level chip)
                    ├── ProfileInfoSection
                    │     ├── university code (readonly)
                    │     ├── email (readonly)
                    │     ├── department (readonly)
                    │     └── name (editable) → info_edit_name_dialog
                    │                             └── ProfileCubit.updateName()
                    ├── ProfileSettingsSection
                    │     ├── Theme picker ──► SettingsCubit.setThemeMode()
                    │     ├── Notifications toggle (local only)
                    │     └── Language picker ──► SettingsCubit.setLocale()
                    ├── ProfileHelpSection
                    │     ├── FAQ tiles
                    │     └── Contact Us ──► ContactUsSheet ──► ContactCubit.send()
                    ├── ProfileAboutSection (app info, team, mission)
                    └── ProfileLogoutSection
                          └── [tap] → LogoutDialog
                                └── [confirmed]
                                      ├── AuthRepo.logout() ← server blacklist + clear SecureStorage
                                      ├── LocalStorageService.clearIsLoggedIn()
                                      ├── SessionCubit.clear() → SessionUnauthenticated
                                      └── context.go(LoginView)

Change Password:
ProfileInfoSection ──push──► ChangePasswordView (mode: profile)
                                ChangePasswordCubit.changePassword()
                                PUT /users/change-password
                                [Success] → pop back to Profile

FirstLogin:
LoginListener (LoginPasswordChangeRequired) ──go──► ChangePasswordView (mode: firstLogin)
                                                      ├── PopScope(canPop: false)
                                                      └── [Success]
                                                            ├── savePasswordChanged(userId)
                                                            └── context.go(HomeView)
```

---

## ملخص القرارات المهمة

| القرار | البديل | لماذا اخترنا الحالي |
|--------|--------|---------------------|
| Cubit منفصل لكل auth screen | Cubit واحد للـ auth كله | كل screen عندها lifecycle وstates مختلفة |
| `BlocListener` منفصل عن الـ View body | Navigation جوه الـ builder | separation of concerns — builder للـ UI، listener للـ side effects |
| `Future.wait` في login datasource | sequential awaits | parallel saves أسرع |
| `_isClosed` check في كل cubit | بدون check | يمنع "emit after close" crash |
| `GlobalKey<OtpInputRowState>` (public State) | callback لمسح الـ OTP | نحتاج نستدعي `clear()` من برا الـ widget |
| `Timer.periodic` للـ OTP countdown | `Future.delayed` في loop | أكثر دقة وقابل للـ cancel |
| `silentRefresh` بدون `AnnounLoading` | refresh عادية | نحافظ على الـ UX من غير skeleton عند كل WebSocket event |
| `localDelete/localMarkRead/prependAnnouncement` | `silentRefresh` لكل تغيير | instant feedback بدون API calls |
| `AnnouncementChangeNotifier` كـ event bus | Cubit مشترك بين الـ screens | يتجنب الـ tight coupling بين screens |
| `TweenAnimationBuilder` في AnnounCard | `AnimationController` + `StatefulWidget` | أبسط لـ one-shot animations |
| `ChangePasswordMode` enum | شاشتين منفصلتين | نفس الـ UI بـ logic مختلف قليلاً |
| `PopScope(canPop: false)` في firstLogin | intercepting back في AppRouter | أبسط وأكثر وضوحاً |
| `AuthFieldFocusContainer` منفصل | `FocusedBorder` على الـ TextFormField | بيدي control على border + glow كاملاً |
| `ProfileUpdating` state بيحمل الـ user | `ProfileLoading` أثناء update | المستخدم يفضل يشوف الـ profile أثناء التعديل |
| `_buildInitial` static في `AddAnnounCubit` | instance method | الـ super() constructor يحتاج static expression |

---

*الملف ده شرح كامل لـ Authentication + Announcement + Profile.*
*الخطوة الجاية: Chat + Course features.*
