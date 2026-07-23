# AI Connect — Technical Documentation

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [System Architecture](#2-system-architecture)
   - 2.1 [Clean Architecture](#21-clean-architecture)
   - 2.2 [Feature-First Folder Structure](#22-feature-first-folder-structure)
   - 2.3 [The core/ Layer](#23-the-core-layer)
   - 2.4 [State Management — Cubit Pattern](#24-state-management--cubit-pattern)
   - 2.5 [Dependency Injection — GetIt Service Locator](#25-dependency-injection--getit-service-locator)
   - 2.6 [Navigation — GoRouter](#26-navigation--gorouter)
   - 2.7 [Networking — DioClient + AuthInterceptor](#27-networking--dioclient--authinterceptor)
   - 2.8 [Real-Time Layer — WebSocket](#28-real-time-layer--websocket)
3. [User Roles & Permissions](#3-user-roles--permissions)
4. [App Flow & Navigation Map](#4-app-flow--navigation-map)
5. [Session & Authentication](#5-session--authentication)
6. [Feature Deep-Dives](#6-feature-deep-dives)
   - 6.1 [Splash](#61-splash-feature)
   - 6.2 [Onboarding](#62-onboarding-feature)
   - 6.3 [Authentication](#63-authentication-feature)
   - 6.4 [Home](#64-home-feature)
   - 6.5 [Announcements](#65-announcement-feature)
   - 6.6 [Course](#66-course-feature)
   - 6.7 [Chat](#67-chat-feature)
   - 6.8 [Quiz (AI-Powered)](#68-quiz-feature-ai-powered)
   - 6.9 [Profile](#69-profile-feature)
7. [Core Shared Components](#7-core-shared-components)
8. [Localization](#8-localization)
9. [Security Considerations](#9-security-considerations)
10. [Limitations & Known Constraints](#10-limitations--known-constraints)
11. [Future Improvements](#11-future-improvements)
12. [Testing Strategy](#12-testing-strategy)
13. [Package Dependency Rationale](#13-package-dependency-rationale)

---

## 1. Executive Summary

### What AI Connect Is

AI Connect (package name: `ai_eru_tawasol`) is a cross-platform mobile application built with Flutter for the **Egyptian Russian University (ERU)**. It is a unified academic communication and management platform that consolidates announcements, course content, real-time chat, AI-powered quiz generation, and user profile management into a single, role-aware application available on both Android and iOS.

### The Problem It Solves

Prior to AI Connect, the university community relied on a fragmented set of tools: email chains, physical notice boards, separate messaging applications, and manual document distribution. This caused:

- Students missing time-sensitive announcements from doctors or administration.
- No structured channel between students, teaching assistants, and professors.
- No in-app mechanism for doctors to distribute course materials or assignments.
- No automated quiz generation tool to assist self-study or assessment.

AI Connect addresses all of these gaps with a single authenticated application where every interaction is governed by the user's academic role.

### Target Users and Value Per Role

| Role | Value Delivered |
|------|----------------|
| **Student** | Receives announcements, accesses course materials and assignments, chats with peers and professors, generates AI quizzes from course files, manages profile and settings. |
| **Doctor (Professor)** | Posts announcements to targeted audiences, manages course content (files and assignments), communicates with students via chat, monitors sent announcements. |
| **Teaching Assistant (TA)** | Same creation permissions as a Doctor within their course scope — can post and manage announcements and chat. |
| **Admin** | Full-screen announcement feed with the ability to broadcast to the entire university or targeted segments (department, level, role, individual users). No course access. |

### High-Level Feature List

| Feature | Description |
|---------|-------------|
| **Splash** | Animated entry screen with staggered UI animations and session restoration logic. |
| **Onboarding** | Five-page illustrated walkthrough for first-time users with per-page animations. |
| **Authentication** | Login, forgot-password, OTP verification, password reset, and forced first-login password change. |
| **Home** | Role-aware shell: tab navigation for non-admin users; full-screen feed for admins. |
| **Announcements** | Paginated announcement feed with real-time WebSocket delivery, rich targeting, and attachment support. |
| **Courses** | Course listing and details with three content tabs (announcements, files, assignments), live updates. |
| **Chat** | Real-time private messaging with text, images, voice notes, and file attachments. |
| **Quiz (AI)** | Per-question AI quiz generation from course files powered by the backend's Gemini integration. |
| **Profile** | User info display, avatar upload, theme/language settings, change password, contact-us, and logout. |

### Why Flutter Was Chosen

Flutter was selected as the framework for the following reasons:

1. **Single codebase for Android and iOS** — ERU students use both platforms, so a single codebase reduces development and maintenance cost.
2. **Dart's strong typing** — aligned well with the Clean Architecture approach and the Cubit/BLoC pattern.
3. **Widget composition model** — enabled the fine-grained animation and UI decomposition seen in the splash and onboarding screens.
4. **Rich ecosystem** — packages like `flutter_bloc`, `go_router`, `dio`, `just_audio`, and `mobile_scanner` are Flutter-native and well-maintained.
5. **Performance** — Flutter's Skia/Impeller rendering engine delivers smooth 60 fps animations even on mid-range devices common among university students.

---

## 2. System Architecture

### 2.1 Clean Architecture

The application follows **Robert C. Martin's Clean Architecture** adapted for Flutter. The three layers and their responsibilities are:

```
┌────────────────────────────────────────────────────┐
│               Presentation Layer                   │
│  Cubits • BlocBuilder widgets • Pages • Widgets   │
│  Knows about: domain models, Cubit state           │
└──────────────────────┬─────────────────────────────┘
                       │ depends on ↓
┌──────────────────────▼─────────────────────────────┐
│           Repository Abstraction Layer              │
│  Abstract repo interfaces (e.g. AnnounRepo)        │
│  Concrete implementations (e.g. AnnounRepoImpl)    │
│  Knows about: datasources, domain models           │
└──────────────────────┬─────────────────────────────┘
                       │ depends on ↓
┌──────────────────────▼─────────────────────────────┐
│                  Data Layer                        │
│  Remote datasources (HTTP + WS)                    │
│  JSON models (fromJson / toJson)                   │
│  Services (SecureStorage, WebSocket, etc.)         │
└────────────────────────────────────────────────────┘
```

**Data Layer** owns all I/O: it makes HTTP calls via Dio, manages WebSocket connections, and reads/writes to secure storage. It exposes typed model classes and throws `NetworkException` on failure. It knows nothing about the Flutter widget tree.

**Repository Abstraction Layer** sits between data and presentation. Each feature defines an abstract repository interface (e.g., `AnnounRepo`, `ChatRepo`, `QuizRepo`) and a concrete implementation (e.g., `AnnounRepoImpl`). This inversion of control allows Cubits to depend on the interface, not the HTTP details, making unit testing straightforward with `mocktail` mocks.

**Presentation Layer** contains everything the user sees and interacts with: Cubits that emit state, `BlocBuilder` / `BlocConsumer` widgets that react to state, page widgets (views), and decomposed sub-widgets. Cubits call repositories; they never call datasources directly.

**Dependency Rule**: dependencies flow strictly downward — outer layers import inner layers, never the reverse. The presentation layer imports the repo interface; the data layer imports nothing from presentation.

**Why over MVC / MVVM / setState**: setState is appropriate for trivial local UI state (e.g., a toggle) but does not scale to a multi-feature app with network calls, role-based access, and real-time events. MVC conflates concerns in the controller. MVVM with `ChangeNotifier` works but lacks the explicit state machine that Cubit provides, making it harder to test all states in sequence.

### 2.2 Feature-First Folder Structure

Every feature is fully self-contained in its own folder under `lib/features/`. The folder structure inside each feature mirrors the three-layer model:

```
lib/features/<feature>/
├── data/
│   ├── models/          ← JSON models + enums
│   ├── datasources/     ← HTTP/WS calls (remote only; no local cache)
│   ├── repos/           ← abstract interface + concrete implementation
│   └── services/        ← feature-specific services (e.g. WS, audio)
└── presentation/
    ├── manager/         ← Cubits + States (one subfolder per Cubit)
    └── view/
        ├── <name>_view.dart   ← top-level screen widget
        └── widgets/           ← all sub-widgets for the screen
```

**Feature isolation principle**: a feature's presentation layer may import from `core/` freely, but it must never import from another feature's internal folders. Cross-feature communication happens exclusively through `core/` shared models, `core/session/`, or `core/events/`.

**Walk-through of each feature folder:**

| Feature | data/models | datasources | repos | services | Cubits |
|---------|-------------|-------------|-------|----------|--------|
| splash | — | — | — | — | — (uses SessionCubit from core) |
| onboarding | OnBoardingModel | — | — | — | — |
| authentication | AuthUserModel | AuthRemoteDatasource | AuthRepo / AuthRepoImpl | AuthFlowService | LoginCubit, ForgetPasswordCubit, OtpCubit, ResetPasswordCubit |
| home | — | — | — | — | (uses SessionCubit) |
| announcement | Announcement, AnnounAttachment, enums | AnnounRemoteDatasource, AssignmentRemoteDatasource | AnnounRepo, AssignmentRepo | AnnouncementWsService | AnnounCubit, AddAnnounCubit |
| course | Course, CourseContent, enums | CourseRemoteDatasource | CourseRepo | — | CoursesCubit, CourseDetailsCubit |
| chat | ChatMessage, ChatConversation, WsEvents | ChatRemoteDatasource | ChatRepo | ChatWebSocketService, VoiceRecorderService, AudioPlayerService | ChatListCubit, PrivateChatCubit |
| quiz | QuizSession, QuizQuestion, QuizOption, QuizAttempt | QuizRemoteDatasource | QuizRepo | — | QuizCubit |
| profile | ProfileUser, ProfileRole, ContactRequest, IssueType | ProfileRemoteDatasource | ProfileRepo | — | ProfileCubit, ChangePasswordCubit, ContactCubit |

**Why feature-first over layer-first**: in a layer-first structure (all models in one folder, all cubits in another), adding a new feature requires changes across six to eight folders simultaneously. With feature-first, every file that belongs to "announcements" lives in `features/announcement/`. A developer joining the project can understand and modify a single feature without touching unrelated code.

### 2.3 The core/ Layer

`core/` is the shared foundation. Features import from `core/`; `core/` imports from nothing in `features/`. Its sub-folders:

| Sub-folder | Purpose |
|-----------|---------|
| `design/` | Design tokens: `AppRadius` (BorderRadius constants), `AppSpacing` (SizedBox getters + double constants), `AppShadows` (BoxShadow presets). |
| `errors/` | `NetworkException` — the single exception type thrown by all datasources. Converts `DioException` into human-readable messages. |
| `events/` | `AnnouncementChangeNotifier` — a `ChangeNotifier` that broadcasts edit, delete, and mark-read events across the widget tree without requiring a shared `BlocProvider`. |
| `extensions/` | `context_ext.dart` — `BuildContext` extension that exposes `colorBackground`, `colorSurface`, `colorDivider`, etc. by reading the current `Theme`. |
| `localization/` | `AppLocalizations` + ARB files for English and Arabic. |
| `network/` | `DioClient` (configured Dio instance), `AuthInterceptor` (token injection + 401 handling), `ApiConstants` (all endpoint paths). |
| `services/` | `SecureStorageService` (JWT + user identity), `LocalStorageService` (SharedPreferences: rememberMe, onboarding flag, theme, locale), `ServiceLocator` (GetIt setup), `AuthFlowService` (post-login route decision). |
| `session/` | `SessionCubit` + `SessionState` + `AppRole` — the global identity source of truth. |
| `settings/` | `SettingsCubit` + `SettingsState` — persisted theme mode and locale. |
| `theme/` | `AppColors`, `AppTextStyles`, `AppTheme`. |
| `utils/` | `AppRouter` — all GoRouter routes. |
| `shared/` | Reusable across features: `ContentDisplayItem` model, `ContentDetailsView` screen, `AttachmentTile`, skeleton loaders, filter chips, badge widgets. |

The distinction between `core/shared/widgets/` and feature-specific widgets is clear: `core/shared/widgets/` contains components that multiple features use with different data (e.g., `AttachmentTile` is used by both chat and announcements). Feature-specific widgets live inside their feature folder and are never imported elsewhere.

### 2.4 State Management — Cubit Pattern

**Cubit vs full BLoC**: a `Cubit` is a simplified BLoC that emits states directly through method calls, without the Events layer. Full BLoC adds an events stream between the UI and the Cubit, which is valuable when the same event can be dispatched from many sources and needs a centralized handler. For this application, the Cubit pattern is sufficient — all state changes are initiated by a single widget or method call.

```dart
// Cubit: direct method call emits state
class LoginCubit extends Cubit<LoginState> {
  Future<void> login(String email, String password) async {
    emit(LoginLoading());
    try {
      final user = await _repo.login(email: email, password: password);
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }
}
```

**State lifecycle**: the Cubit emits a new immutable state object; any `BlocBuilder` or `BlocConsumer` in the widget tree that listens to that Cubit rebuilds with the new state. No `setState` calls are needed at the widget level for data-driven changes.

**Which BLoC widget to use and when:**

| Widget | When to use |
|--------|-------------|
| `BlocBuilder<C, S>` | Pure UI rebuild — when only the visual output changes in response to state. |
| `BlocListener<C, S>` | Side effects without rebuilding — navigation, showing snackbars, playing sounds. |
| `BlocConsumer<C, S>` | Both: rebuild AND side effect on the same state change (e.g., show a dialog while also changing the form). |
| `BlocProvider` | Provide a Cubit to the widget subtree. Disposes the Cubit when the subtree is removed. |
| `BlocProvider.value` | Provide an already-created Cubit (e.g., from GetIt) without disposing it on removal. |

**Cubit scope:** `SessionCubit` and `SettingsCubit` are provided at the `MaterialApp` root via `BlocProvider.value` so they are accessible everywhere. Screen-specific Cubits like `LoginCubit`, `AnnounCubit`, `PrivateChatCubit` are provided with `BlocProvider` at the screen level and are disposed when the screen is removed from the navigator stack.

### 2.5 Dependency Injection — GetIt Service Locator

GetIt is a service locator: a global registry that maps a type to a single instance. The application registers all singletons at startup in `setupServiceLocator()` before `runApp()`.

**Why a service locator over manual constructor injection:** with constructor injection, every widget and Cubit would need to receive all its dependencies via constructor parameters, threading them through several layers. At this scale, this creates deeply nested constructors. GetIt allows any code to call `getIt<SecureStorageService>()` and receive the pre-wired singleton immediately.

**Full startup sequence in `setupServiceLocator()`:**

```dart
// 1. Secure Storage (no deps)
getIt.registerSingleton<SecureStorageService>(storageService);

// 2. Network (depends on SecureStorageService for AuthInterceptor)
getIt.registerSingleton<DioClient>(dioClient);

// 3. Auth (depends on DioClient + SecureStorageService)
getIt.registerSingleton<AuthRemoteDatasource>(authDatasource);
getIt.registerSingleton<AuthRepo>(AuthRepoImpl(authDatasource));

// 4. Profile
getIt.registerSingleton<ProfileRemoteDatasource>(profileDatasource);
getIt.registerSingleton<ProfileRepo>(ProfileRepoImpl(profileDatasource));

// 5. Session (depends on SecureStorageService)
getIt.registerSingleton<SessionCubit>(SessionCubit(storageService));

// 6. Course
getIt.registerSingleton<CourseRepo>(CourseRepoImpl(courseDatasource));

// 7. Chat (3 services: WS + recorder + player)
getIt.registerSingleton<ChatRepo>(ChatRepoImpl(chatDatasource));
getIt.registerSingleton<ChatWebSocketService>(...);
getIt.registerSingleton<VoiceRecorderService>(...);
getIt.registerSingleton<AudioPlayerService>(...);

// 8. Events (no deps)
getIt.registerSingleton<AnnouncementChangeNotifier>(...);

// 9. Announcements + WS
getIt.registerSingleton<AnnounRepo>(AnnounRepoImpl(announDs));
getIt.registerSingleton<AnnouncementWsService>(...);

// 10. Assignments
getIt.registerSingleton<AssignmentRepo>(AssignmentRepoImpl(assignmentDs));

// 11. Quiz
getIt.registerSingleton<QuizRepo>(QuizRepoImpl(quizDs));

// 12. Settings (depends on LocalStorageService)
getIt.registerSingleton<SettingsCubit>(SettingsCubit(LocalStorageService()));
```

**Why all singletons:** every registered type is a service — a stateful object that must be shared across many callers. Creating a new `DioClient` per widget would mean multiple independent Dio instances, each with its own interceptors and connection pool. Singletons guarantee exactly one instance per type for the lifetime of the app.

**Access pattern:** Cubits or widgets call `getIt<T>()` to retrieve the singleton:

```dart
// In any Cubit or widget
final sessionCubit = getIt<SessionCubit>();
final wsService = getIt<ChatWebSocketService>();
```

### 2.6 Navigation — GoRouter

GoRouter implements declarative routing using a route tree. Unlike `Navigator.push`, routes are identified by URL-style paths. Navigation is performed with `context.go(path)` or `context.push(path)`.

**Route registry — all named paths and what they resolve to:**

| Constant | Path | Screen | Extras Type |
|----------|------|--------|-------------|
| `/` | `/` | `SplashView` | — |
| `kOnBoardingView` | `/onBoardingView` | `OnBoardingView` | — |
| `kLoginView` | `/loginView` | `LoginView` | — |
| `kForgetPasswordView` | `/forgetPasswordView` | `ForgetPasswordView` | — |
| `kOtpView` | `/otpView` | `OtpView` | `String` (email) |
| `kResetPasswordView` | `/resetPasswordView` | `ResetPasswordView` | `String` (resetToken) |
| `kHomeView` | `/homeView` | `HomeView` | — |
| `kProfileView` | `/profileView` | `ProfileView` | — |
| `kChangePasswordView` | `/changePasswordView` | `ChangePasswordView` | — |
| `kAddAnnouncementView` | `/addAnnouncementView` | `AddAnnounView` | `AnnounRole` or `AddAnnounArgs` |
| `kAnnouncementDetailsView` | `/announcementDetailsView` | `AnnounDetailsView` | `Announcement` |
| `kCourseDetailsView` | `/courseDetailsView` | `CourseDetailsView` | `CourseDetailsArgs` |
| `kContentDetailsView` | `/contentDetailsView` | `ContentDetailsView` | `ContentDisplayItem` |
| `kFirstLoginChangePasswordView` | `/firstLoginChangePasswordView` | `ChangePasswordView(mode: firstLogin)` | `int?` (userId) |
| `kQuizView` | `/quizView` | `QuizView` | `QuizArgs` |

**Typed extras**: GoRouter's `state.extra` field carries an `Object?`. The app casts it to the expected type at the route builder level. This avoids encoding complex objects as query parameters and preserves Dart's type safety:

```dart
GoRoute(
  path: kAnnouncementDetailsView,
  builder: (context, state) => AnnounDetailsView(
    announcement: state.extra as Announcement,
  ),
),
```

The `AddAnnounView` route handles both a legacy `AnnounRole` extra (direct role) and the newer `AddAnnounArgs` (role + optional announcement to edit) using a runtime type check.

**Declarative vs imperative**: `Navigator.push` is imperative — the calling code decides what the next screen is. GoRouter is declarative — the route definition determines what widget a path maps to. This makes deep linking and web URL support straightforward, and it allows the navigation tree to be inspected at a glance in `AppRouter`.

### 2.7 Networking — DioClient + AuthInterceptor

**DioClient configuration:**

```dart
_dio = Dio(
  BaseOptions(
    baseUrl: ApiConstants.baseUrl,       // http://10.0.2.2:8000
    connectTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
    validateStatus: (status) => status != null && status < 500,
  ),
);
_dio.interceptors.add(AuthInterceptor(storage));
```

`validateStatus: (s) => s < 500` is deliberate: Dio's default `validateStatus` throws a `DioException` for any non-2xx status. By treating all sub-500 responses as "valid" (non-throwing), the `AuthInterceptor` can intercept `401` responses through `onResponse` rather than `onError`. Without this, a 401 would bypass `onResponse` entirely and only appear in `onError`, where it would need a different handling path. The datasource's `_assertOk()` method then manually rejects any non-2xx status.

**AuthInterceptor — request injection:**

```dart
@override
Future<void> onRequest(RequestOptions options, ...) async {
  final publicPaths = {login, forgotPassword, verifyOtp, resetPassword};
  if (!publicPaths.contains(options.path)) {
    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
  }
  handler.next(options);
}
```

Public endpoints (login, forgot-password, OTP, reset-password) are explicitly excluded — they do not require a token, and adding one would cause the server to reject them.

**AuthInterceptor — 401 handling:**

```dart
@override
void onResponse(Response response, ...) {
  if (response.statusCode == 401) _handleExpiredSession();
  handler.next(response);
}

void _handleExpiredSession() {
  _storage.clearAll();                    // wipe JWT from SecureStorage
  LocalStorageService().clearIsLoggedIn(); // wipe session flag
  getIt<SessionCubit>().clear();          // emit SessionUnauthenticated
}
```

`SessionCubit.clear()` emits `SessionUnauthenticated`. `HomeViewBody` listens to this state via `BlocConsumer` and calls `context.go(AppRouter.kLoginView)`, completing the redirect loop without any additional navigation logic in the interceptor.

**NetworkException** is the single error type thrown by all datasources. It converts `DioException` into human-readable strings, including FastAPI's `{"detail": "..."}` field extraction for server-side validation messages.

**ApiConstants** organizes every endpoint as static constants and factory methods:

```dart
static String announcementById(int id) => '/announcements/$id';
static String wsChat(int userId) =>
    '${baseUrl.replaceFirst("http://", "ws://")}/chat/ws/$userId';
```

WebSocket URLs are derived by replacing the HTTP scheme, ensuring the base URL is the single source of truth for both REST and WS connections.

### 2.8 Real-Time Layer — WebSocket

The application maintains **two independent WebSocket connections** after login:

#### Chat WebSocket — `ChatWebSocketService`

- **URL**: `ws://10.0.2.2:8000/chat/ws/{userId}?token={jwt}`
- **Auth**: the JWT is passed as a query parameter at connection time (unlike the announcement WS, no initial auth frame is needed).
- **Incoming event types** (parsed by `_handleRawEvent`):

| Event type | Model | Description |
|------------|-------|-------------|
| `connected` | `WsConnectedEvent` | Initial confirmation, includes list of online user IDs. |
| `message` | `WsMessageReceivedEvent` | Incoming message from another user. |
| `sent` | `WsMessageSentEvent` | Echo confirmation of outgoing message with server-assigned ID. |
| `typing` | `WsTypingEvent` | Typing indicator from partner. |
| `seen` | `WsSeenEvent` | Partner has seen our messages. |
| `delivered` | `WsDeliveredEvent` | Message delivered to partner's socket. |
| `message_edited` | `WsMessageEditedEvent` | Partner edited a message. |
| `message_deleted` | `WsMessageDeletedEvent` | Partner deleted a message. |
| `error` | `WsErrorEvent` | Server-side error frame. |

- **Broadcast stream**: all parsed `WsEvent` objects are added to a `StreamController.broadcast()`. Both `ChatListCubit` and `PrivateChatCubit` subscribe to `events` and filter by partner ID — allowing one socket to serve multiple chat screens simultaneously.
- **Outgoing messages**: typed send methods (`sendText`, `sendVoice`, `sendFile`, `sendTyping`, `sendSeen`) encode to JSON and call `_socket!.add(jsonEncode(payload))`.
- **Reconnection**: `_handleDisconnect` nullifies the socket reference. `ensureConnected()` is called again when a new chat screen opens, transparently reconnecting if needed.

#### Announcement WebSocket — `AnnouncementWsService`

- **URL**: `ws://10.0.2.2:8000/announcements/ws/{userId}?token={jwt}`
- **Purpose**: the backend sends `{"type":"new_announcement","announcement_id":X}` whenever any announcement is created. The service extracts the ID with a lightweight regex and emits it to a broadcast `Stream<int>`.
- **Auto-reconnect**: uses a `Timer(Duration(seconds: 5))` to schedule a reconnection attempt after any disconnect or error.
- **Consumers**: `AnnounCubit` and `CourseDetailsBody` both listen to `newAnnouncements` and call `silentRefresh()` when a new ID arrives.

**Why WebSocket over polling or SSE:**
- **Polling** wastes bandwidth and introduces up to one poll-interval of latency. For chat, even 5-second polling is noticeable.
- **Server-Sent Events (SSE)** are unidirectional. Chat requires bidirectional communication (the client sends messages, typing indicators, and seen receipts over the same connection).
- **WebSocket** provides full-duplex, low-latency communication with persistent connection and broad platform support in Flutter via `dart:io`.

---

## 3. User Roles & Permissions

### AppRole Enum

```dart
enum AppRole {
  student,
  doctor,
  ta,
  admin;

  factory AppRole.fromTypeCode(String typeCode) {
    switch (typeCode.toUpperCase()) {
      case 'DR':  return AppRole.doctor;
      case 'TA':  return AppRole.ta;
      case 'ADM': return AppRole.admin;
      default:    return AppRole.student;  // "STU" and any unknown code
    }
  }
}
```

The backend sends a `type_code` field (`"STU"`, `"DR"`, `"TA"`, `"ADM"`) in the login response. `AppRole.fromTypeCode` maps this to the enum.

### Permission Matrix

| Permission | Student | Doctor | TA | Admin |
|-----------|---------|--------|-----|-------|
| View announcements | ✅ | ✅ | ✅ | ✅ |
| Post announcements | ❌ | ✅ | ✅ | ✅ |
| View courses | ✅ | ✅ | ✅ | ❌ |
| Bottom navigation bar | ✅ | ✅ | ✅ | ❌ |
| Admin full-screen feed | ❌ | ❌ | ❌ | ✅ |
| Take AI quiz | ✅ | ✅ | ✅ | ❌ |
| Send/receive chat | ✅ | ✅ | ✅ | ❌ |
| Change password | ✅ | ✅ | ✅ | ✅ |
| Access profile settings | ✅ | ✅ | ✅ | ✅ |

### Guard Methods

```dart
bool get canPostAnnouncements => this != student;
bool get isAdmin => this == admin;
bool get hasBottomNav => this != admin;
```

These are called at render time in `HomeViewBody`:

```dart
if (role.isAdmin) {
  return Scaffold(body: AnnounView(...), floatingActionButton: ...);
}
final showFab = role.canPostAnnouncements && _currentIndex == 0;
```

### Feature-Specific Role Adapters

`AppRole` maps to feature-specific role enums through adapter getters. These adapters exist because each feature defines its own role enum with feature-specific semantics — decoupling feature logic from the global role system:

```dart
// Announcement: TA follows the Doctor flow (can create and manage)
AnnounRole get toAnnounRole => switch (this) {
  student => AnnounRole.student,
  doctor || ta => AnnounRole.doctor,
  admin => AnnounRole.admin,
};

// Course: TA uses doctor's view (teacher perspective)
CourseRole get toCourseRole =>
    this == student ? CourseRole.student : CourseRole.doctor;

// Profile: full four-way mapping preserved
ProfileRole get toProfileRole => switch (this) {
  student => ProfileRole.student,
  doctor => ProfileRole.doctor,
  ta => ProfileRole.ta,
  admin => ProfileRole.admin,
};
```

This design means the announcement feature does not need to know what a TA is — it only knows Doctor-level access. If a new feature is added that treats TA differently, only that feature's adapter is changed.

---

## 4. App Flow & Navigation Map

### Cold-Start Decision Tree

```
App Launch
  │
  ▼
main() ─── Firebase.initializeApp()
       ─── setupServiceLocator()
       ─── SettingsCubit.loadSettings()  ← restores theme + locale before first frame
       ─── runApp(AiEruTawasol)
  │
  ▼
SplashView (path: "/")
  │
  ├─ [1600 ms animation plays]
  │
  ├─ [after 2600 ms delay]
  │     │
  │     ├─ hasToken && isLoggedIn ──► SessionCubit.restoreFromStorage()
  │     │                                    └─► context.go("/homeView")
  │     │
  │     ├─ hasToken && !isLoggedIn ──► secure.clearAll() (stale token)
  │     │                              └─► hasSeenOnboarding?
  │     │                                    ├─ YES → context.go("/loginView")
  │     │                                    └─ NO  → context.go("/onBoardingView")
  │     │
  │     └─ !hasToken ──────────────► hasSeenOnboarding?
  │                                    ├─ YES → context.go("/loginView")
  │                                    └─ NO  → context.go("/onBoardingView")
```

**Note on two separate checks (hasToken AND isLoggedIn):** a token can exist in `SecureStorageService` even when `isLoggedIn` is `false`. This happens when the user logged in without enabling "Remember Me" and the app was killed before the token expired. Checking only `hasToken` would restore a session the user explicitly ended. Checking both guarantees the user intentionally left themselves logged in.

### Post-Login Role Routing

```
LoginView ──► LoginCubit.login() success
                │
                ▼
           AuthFlowService.resolvePostLoginRoute(user)
                │
                ├─ user.isTemporaryPassword == true AND !alreadyChanged
                │       └─► context.go("/firstLoginChangePasswordView", extra: userId)
                │
                └─ otherwise
                        └─► context.go("/homeView")
                                │
                                ▼
                           HomeView
                                │
                                ├─ role.isAdmin
                                │       └─► Scaffold(body: AnnounView, FAB)
                                │
                                └─ !role.isAdmin
                                        └─► Scaffold + HomeBottomNavigationBar
                                                 ├─ Tab 0: AnnounView (+ FAB if canPost)
                                                 ├─ Tab 1: ChatView
                                                 ├─ Tab 2: CourseView
                                                 └─ Tab 3: ProfileView
```

**Note on tab ordering**: `buildPages(role)` returns `[AnnounView, ChatView, CourseView, ProfileView]`. The order is fixed regardless of role — the role only affects the FAB visibility and the internal behaviour of each tab.

---

## 5. Session & Authentication

### SessionCubit

`SessionCubit` is the global identity source of truth. It is registered as a singleton in GetIt and provided at the root `MaterialApp` level via `BlocProvider.value`, making it accessible to every widget in the tree.

```dart
sealed class SessionState {}
final class SessionInitial extends SessionState {}
final class SessionAuthenticated extends SessionState {
  final AppRole role;
  final int userId;
}
final class SessionUnauthenticated extends SessionState {}
```

Using Dart's `sealed` keyword ensures exhaustive pattern matching — the compiler enforces that every state subtype is handled.

**State transitions:**

```
SessionInitial
    │
    ├─ restoreFromStorage() ──► SessionAuthenticated(role, userId)
    │                        or SessionUnauthenticated
    │
    ├─ initFromAuth()       ──► SessionAuthenticated(role, userId)
    │
    └─ clear()              ──► SessionUnauthenticated
```

**`restoreFromStorage()`**: called by `SplashViewBody._navigate()` after verifying `hasToken && isLoggedIn`. Reads `typeCode` and `userId` from `SecureStorageService` and emits `SessionAuthenticated`. If either value is missing (corrupted storage), it emits `SessionUnauthenticated`.

**`initFromAuth()`**: called by `LoginCubit` immediately after a successful login response. Takes `typeCode` and `userId` from the `AuthUserModel` returned by the server.

**`clear()`**: called on logout (from `AuthRepo.logout()`), and also called by `AuthInterceptor._handleExpiredSession()` when a 401 is received. Both paths produce `SessionUnauthenticated`.

**Why at the MaterialApp level**: any screen — `HomeView`, `ProfileView`, `CourseDetailsView` — needs to know the current user's role without receiving it as a constructor parameter. Providing `SessionCubit` at root makes it available everywhere via `context.read<SessionCubit>()`.

**`HomeViewBody` auto-redirect**: `HomeViewBody` uses `BlocConsumer<SessionCubit, SessionState>`:

```dart
return BlocConsumer<SessionCubit, SessionState>(
  listenWhen: (_, current) => current is SessionUnauthenticated,
  listener: (context, _) => context.go(AppRouter.kLoginView),
  builder: (context, sessionState) { ... },
);
```

When the interceptor clears the session (401 response), `HomeViewBody` automatically navigates to the login screen without any explicit navigation code in the interceptor itself.

---

## 6. Feature Deep-Dives

### 6.1 Splash Feature

**Files:** `lib/features/splash/presentation/view/`

The splash screen plays a staggered animation sequence using a single `AnimationController` with a total duration of **1600 ms**, then waits an additional **1000 ms** (total 2600 ms from `initState`) before navigating.

**Animation timeline:**

| Animation | Start | End | Curve | Element |
|-----------|-------|-----|-------|---------|
| `_bgOpacity` | 0 ms | 560 ms | `easeOut` | Background gradient fade-in |
| `_logoScale` | 240 ms | 880 ms | `elasticOut` | Logo scale 0.6 → 1.0 (bounces in) |
| `_logoOpacity` | 240 ms | 720 ms | `easeOut` | Logo opacity 0 → 1 |
| `_nameSlide` | 640 ms | 1152 ms | `easeOutCubic` | App name slides up from offset (0, 0.4) |
| `_nameOpacity` | 640 ms | 1088 ms | `easeOut` | App name opacity 0 → 1 |
| `_loaderOpacity` | 1152 ms | 1600 ms | `easeOut` | Loading indicator fade-in |

All six animations share one `AnimationController` via `Interval` curves, avoiding multiple controllers and the synchronisation complexity they would introduce.

**Navigation logic** (`_navigate()`):

```dart
Future<void> _navigate() async {
  await Future.delayed(const Duration(milliseconds: 2600));
  if (!mounted) return;

  final hasSeenOnboarding = await local.getHasSeenOnboarding();
  final hasToken = await secure.hasToken();
  final isLoggedIn = await local.getIsLoggedIn();

  if (hasToken && isLoggedIn) {
    await getIt<SessionCubit>().restoreFromStorage();
    context.go(AppRouter.kHomeView);
  } else {
    if (hasToken) await secure.clearAll(); // clear stale token
    context.go(hasSeenOnboarding
        ? AppRouter.kLoginView
        : AppRouter.kOnBoardingView);
  }
}
```

The `mounted` guard after `Future.delayed` prevents calling `context.go` if the widget was disposed (e.g., hot restart during the delay).

### 6.2 Onboarding Feature

**Files:** `lib/features/onboarding/`

**Structure:** five pages defined in `OnBoardingData` as a list of `OnBoardingModel` (title, subtitle, illustration). Each page has its own entrance animations triggered when the `PageController` changes page.

**Per-page animations:** each page renders up to 8 animated elements (background circles, illustration, title, subtitle, decorative shapes) with staggered `Interval` curves on a per-page `AnimationController`. This gives the appearance of each page "assembling itself" as the user navigates to it.

**Navigation:** `PageController` uses `NeverScrollableScrollPhysics` — the user cannot swipe between pages. Navigation is driven exclusively by the "Next" button (or "Get Started" on the last page). This prevents accidental swipes from skipping animation sequences.

**Skip button:** appears on all pages except the last. Tapping it calls `context.go(AppRouter.kLoginView)` directly, bypassing all remaining pages.

**Completion persistence:**

```dart
await LocalStorageService().saveHasSeenOnboarding(true);
context.go(AppRouter.kLoginView);
```

Once saved, the splash screen will never route to `OnBoardingView` again on this device.

### 6.3 Authentication Feature

**Files:** `lib/features/authentication/`

#### Login Flow

```
LoginView
  └─ LoginForm (validates email format + password not empty)
        └─ LoginCubit.login(email, password)
              └─ AuthRepo.login()
                    └─ AuthRemoteDatasource.login()
                          └─ POST /auth/login { email, password }
                                │
                                ├─ 200 OK
                                │    ├─ Save access_token → SecureStorageService
                                │    ├─ Save userId + typeCode → SecureStorageService
                                │    ├─ Save isLoggedIn = true → LocalStorageService
                                │    ├─ SessionCubit.initFromAuth(typeCode, userId)
                                │    └─ AuthFlowService.resolvePostLoginRoute(user)
                                │         ├─ isTemporaryPassword → /firstLoginChangePasswordView
                                │         └─ normal → /homeView
                                │
                                └─ Error → LoginError(message) state
```

**Remember Me:** if the user checks "Remember Me", `LocalStorageService.saveRememberMe(true)` and `saveEmail(email)` are called. On next app open, the email field is pre-filled and `isLoggedIn` is set to `true` after login, enabling the splash bypass.

#### Forget Password → OTP → Reset Password

The password reset flow is a three-step sequential process, each step navigating to the next screen only on success:

**Step 1 — Forgot Password:**
```
ForgetPasswordView → POST /auth/forgot-password { email }
                   → On success: context.push(kOtpView, extra: email)
```

**Step 2 — OTP Verification:**
```
OtpView (receives email as extra)
  → User enters 6-digit OTP
  → POST /auth/verify-otp { email, otp }
  → Returns { reset_token: "..." }
  → On success: context.push(kResetPasswordView, extra: resetToken)
```

The OTP screen includes a resend countdown timer. After the timer expires, the user can request a new OTP which repeats Step 1's backend call.

**Step 3 — Reset Password:**
```
ResetPasswordView (receives resetToken as extra)
  → User enters new password + confirmation
  → POST /auth/reset-password { reset_token, new_password }
  → On success: shows ResetPasswordSuccessContent widget
               (no navigation — page replaces its body in place)
               → "Back to Login" button → context.go(kLoginView)
```

#### First-Login Forced Password Change

When the backend sets `current_password: true` in the login response (indicating a university-assigned temporary password), `AuthFlowService.resolvePostLoginRoute` navigates to `/firstLoginChangePasswordView`.

```dart
Future<String> resolvePostLoginRoute(AuthUserModel user) async {
  if (!user.isTemporaryPassword) return AppRouter.kHomeView;
  final alreadyChanged = await _storage.getPasswordChanged(user.userId);
  if (alreadyChanged) return AppRouter.kHomeView;
  return AppRouter.kFirstLoginChangePasswordView;
}
```

The local `alreadyChanged` flag (stored per-userId) ensures that if a user logs in on a second device after having changed their password, they are not forced through the change screen again. After successful password change, `AuthFlowService.markPasswordChanged(userId)` is called and the user is navigated to `HomeView`.

#### AuthInterceptor — Request and Response Flow

```
Every API request
  │
  ▼
AuthInterceptor.onRequest()
  ├─ path in publicPaths (login, forgot, otp, reset) → skip
  └─ other paths → read token → add "Authorization: Bearer <token>" header
  │
  ▼
Server responds
  │
  ├─ status < 500 → onResponse()
  │     ├─ 401 → _handleExpiredSession() → clear storage + clear session
  │     └─ other → pass through
  │
  └─ status >= 500 → onError()
        └─ 401 (edge case) → _handleExpiredSession()
```

### 6.4 Home Feature

**Files:** `lib/features/home/`

`HomeViewBody` is the central router after login. It listens to `SessionCubit` and renders one of two layouts:

**Admin layout:**
```dart
if (role.isAdmin) {
  return Scaffold(
    body: AnnounView(role: AnnounRole.admin),
    floatingActionButton: HomeFloatingActionButton(role: AnnounRole.admin),
  );
}
```
No bottom navigation bar. Admins see only the full-screen announcement feed with a FAB to create new announcements.

**Non-admin layout:**
```dart
return Scaffold(
  body: pages[_currentIndex],
  bottomNavigationBar: HomeBottomNavigationBar(
    currentIndex: _currentIndex,
    onTap: _onTabTapped,
  ),
  floatingActionButton: showFab ? HomeFloatingActionButton(...) : null,
);
```

Tab pages are defined by `buildPages(role)`:
```dart
List<Widget> buildPages(AppRole role) => [
  AnnounView(role: role.toAnnounRole),   // Tab 0
  const ChatView(),                       // Tab 1
  CourseView(role: role.toCourseRole),   // Tab 2
  const ProfileView(),                   // Tab 3
];
```

The FAB is only shown when `role.canPostAnnouncements` is true AND the current tab index is 0 (the announcements tab). Doctors and TAs can post; the button disappears when they navigate to Chat or Courses.

### 6.5 Announcement Feature

**Files:** `lib/features/announcement/`

#### Data Models

**`Announcement`** is the core domain model:

```dart
class Announcement {
  final String id;          // announcement_id from server
  final String title;
  final String body;        // content
  final String doctorName;  // author_name
  final String subjectName;
  final String subjectCode;
  final AnnouncementType type;      // normal | materialFile | assignment
  final AnnouncementTarget target;  // all | course | department | ...
  final AnnouncementPriority priority; // normal | important | urgent
  final DateTime createdAt;
  final bool isRead;
  final List<AnnounAttachment> attachments;
  final bool isFromAdmin;
  // Targeting fields:
  final String? targetCourseId;
  final String? targetDepartment;
  final int? targetYear;
  final int? targetStudentId;
  final List<int> targetUserIds;
  final String? targetRole;
  final DateTime? deadline;
  final int? assignmentId;
}
```

Computed getters (`doctorInitials`, `subjectInitials`, `timeAgo`, `formattedDate`, `formattedTime`) are defined on the model itself, keeping UI code simple.

#### AnnounCubit Architecture

**State hierarchy** (`announ_state.dart`):

```
AnnounState (abstract)
  ├─ AnnounInitial
  ├─ AnnounLoading
  ├─ AnnounLoaded(primary, secondary, activeTab, activeFilter, priorityFilter)
  └─ AnnounError(message)
```

`AnnounLoaded` carries two lists (`primary` and `secondary`) to support the Doctor/TA tab view (My Announcements vs. All Announcements). `activeTab`, `activeFilter`, and `priorityFilter` enable client-side filtering without additional API calls.

**Key methods:**

| Method | Description |
|--------|-------------|
| `loadForStudent()` | GET /announcements — all announcements for the student |
| `loadForDoctor()` | Parallel: GET /announcements/sent + GET /announcements |
| `loadForAdmin()` | GET /announcements/sent (admin's own sent announcements) |
| `silentRefresh(role)` | Re-fetches without emitting `AnnounLoading` — used by WS listener |
| `prependAnnouncement(ann)` | Inserts a new announcement at position 0 of the list |
| `localMarkRead(id)` | Optimistic local mark-read — avoids re-fetch |
| `localDelete(id)` | Optimistic local delete — avoids re-fetch |
| `replaceAnnouncement(updated)` | Replaces an announcement in-place after edit |

#### AddAnnounCubit — Multi-Step Form State

`AddAnnounCubit` manages the entire announcement creation/edit form state, which spans multiple UI sections rendered on a single scrollable screen:

1. **Type selection** (`AnnouncementType`: normal / materialFile / assignment)
2. **Priority selection** (`AnnouncementPriority`: normal / important / urgent)
3. **Audience targeting** — completely different UI for Admin vs. Doctor/TA:
   - **Admin**: `AdminUserTypeSelector` → choose from All / Department / Level / Role / Specific Users
   - **Doctor/TA**: `DrAudienceSelector` → choose Course or Specific Students within their course
4. **Attachment management**: add files from device (image, document) or add URLs as links
5. **Deadline picker**: shown only for assignment-type announcements
6. **Submit**: multipart `POST /announcements`

#### Audience Targeting System

```
Admin targeting (AdminUserType enum):
  all         → target_type: "all"
  department  → target_type: "department" + target_department
  level       → target_type: "level" + target_year (1-4)
  role        → target_type: "role" + target_role ("STU"|"DR"|"TA")
  users       → target_type: "users" + target_user_ids (list)

Doctor/TA targeting (DrAudienceType enum):
  course          → target_type: "course" + target_course_id
  specificStudents → target_type: "users" + target_user_ids
```

#### Real-Time Delivery Pipeline

```
AnnouncementWsService.newAnnouncements (Stream<int>)
  │
  ├─► AnnounCubit subscribes in AnnounViewBody.initState()
  │         └─► AnnounCubit.silentRefresh(role)
  │                   └─► Re-fetches from API, inserts new item at top
  │
  └─► CourseDetailsBody subscribes in initState()
            └─► CourseDetailsCubit.silentRefresh(role, course)
```

```
AnnouncementChangeNotifier (ChangeNotifier)
  │
  ├─ notifyDelete(id)    → AnnounCubit.localDelete(id)
  │                       + CourseDetailsCubit.removeContent(id)
  │
  ├─ notifyReplace(ann)  → AnnounCubit.replaceAnnouncement(ann)
  │                       + CourseDetailsCubit.updateAnnouncementContent(ann)
  │
  └─ notifyMarkRead(id)  → AnnounCubit.localMarkRead(id)
                          + CourseDetailsCubit.localMarkAnnouncementRead(id)
```

#### QR Scanner (Attendance)

`QrScannerView` uses `mobile_scanner`'s `MobileScanner` widget to render the camera feed. A custom `ScannerOverlay` widget draws a semi-transparent mask with a clear rectangular cutout. `CornerBorders` renders four `CustomPaint` widgets at the cutout corners using `CornerPainter` (a `CustomPainter` that draws the L-shaped corner markers). On successful decode, the callback receives the QR data for backend submission.

### 6.6 Course Feature

**Files:** `lib/features/course/`

#### Models

```dart
class Course {
  final String id;
  final String name;
  final String doctorName;
  final String department;
  final int level;        // 1-4
  final String typeCode;  // used to derive CourseRole
}

class CourseContent {
  final int id;
  final String title;
  final String body;
  final ContentType type;      // announcement | material | assignment
  final ContentFileType fileType; // pdf | image | doc | other
  final DateTime createdAt;
  final String authorName;
  final List<ContentAttachment> attachments;
  final bool isRead;
  final DateTime? deadline;
}
```

#### Course List — CoursesCubit

```
CoursesCubit.loadCourses(role, userId)
  ├─ role == student → GET /materials/student/{userId}
  └─ role == doctor  → GET /materials/teacher/{userId}

CoursesCubit emits:
  CoursesLoading → CoursesLoaded(courses) | CoursesError(message)
```

`CourseCard` uses a `GestureDetector` with a scale animation on press (`ScaleTransition` from 1.0 to 0.97) to give tactile feedback. Cards also have staggered entrance animations based on their list index, producing a cascade effect as the list loads.

#### Course Details — CourseDetailsCubit

```
CourseDetailsCubit.loadDetails(role, course)
  ├─ role == student → parallel fetch:
  │     GET /announcements (filtered by course)
  │     GET /files/{materialId}
  │     GET /assignments/{materialId}
  │
  └─ role == doctor → same endpoints with teacher permissions

CourseDetailsCubit emits:
  CourseDetailsLoading → CourseDetailsLoaded(announcements, files, assignments)
                       | CourseDetailsError(message)
```

`CourseDetailsBody` is a `StatefulWidget` that subscribes to both real-time channels in `initState()`:

```dart
void initState() {
  super.initState();
  _connectWs(); // subscribe to AnnouncementWsService.newAnnouncements
  getIt<AnnouncementChangeNotifier>().addListener(_onAnnouncementChanged);
}
```

This dual subscription covers two scenarios:
- **New announcement created**: WS delivers the ID → `silentRefresh` fetches the updated list.
- **Announcement edited/deleted/read**: `AnnouncementChangeNotifier` delivers the change → optimistic local update.

**Optimistic local updates** on `CourseDetailsCubit`:

```dart
void removeContent(String id)          // immediate local deletion
void updateAnnouncementContent(ann)    // immediate local replacement
void localMarkAnnouncementRead(String id) // immediate local mark-read
```

These avoid making the user wait for a network round-trip to see their own actions reflected.

#### Unified ContentDetailsView

All three content types (announcement, file, assignment) share a single details screen: `ContentDetailsView` (in `core/shared/views/`). Each type converts its own model to `ContentDisplayItem` via extension methods in `core/shared/extensions/announcement_display_ext.dart`.

```dart
ContentDisplayItem
  ├─ id, title, body, authorName, authorInitials
  ├─ typeLabel, typeColor, typeLightColor, typeIcon  ← type-specific styling
  ├─ formattedDate, formattedTime, timeAgo
  ├─ contextLabel, contextCode  ← course name and code
  ├─ priorityLabel, priorityColor
  ├─ attachments: List<ContentDisplayAttachment>
  ├─ isFromAdmin
  └─ deadline
```

This eliminates three separate detail screens for what is structurally identical data.

### 6.7 Chat Feature

**Files:** `lib/features/chat/`

#### Architecture Overview

```
ChatView (StatelessWidget)
  └─ BlocProvider<ChatListCubit>
       └─ ChatListBody
             └─ ConversationTile ──► PrivateChatView
                                          └─ BlocProvider<PrivateChatCubit>
                                               └─ PrivateChatBody
```

Both `ChatListCubit` and `PrivateChatCubit` share one `ChatWebSocketService` singleton from GetIt.

#### Message Types

| Content Type | Sending Mechanism | Upload Endpoint | Display Widget |
|-------------|-------------------|-----------------|----------------|
| text | WebSocket `sendText()` | — | `MessageTextContent` |
| image | Upload → WS `sendFile()` | POST `/chat/upload/file` | `MessageImageContent` |
| voice | Upload → WS `sendVoice()` | POST `/chat/upload/voice` | `MessageVoiceContent` (VoiceMessageWidget) |
| file | Upload → WS `sendFile()` | POST `/chat/upload/file` | `MessageFileContent` |

#### Voice Message System

**Recording flow:**

```dart
// VoiceRecorderService wraps the 'record' package
await _recorder.start(RecordConfig(encoder: AudioEncoder.aacLc), path: tempPath);
// Amplitude polled every 100ms (not via onAmplitudeChanged callback)
// Reason: onAmplitudeChanged is a single-subscription stream that cannot be
// re-listened after the first listen — a platform limitation.
Timer.periodic(Duration(milliseconds: 100), (_) async {
  final amp = await _recorder.getAmplitude();
  _amplitudeController.add(amp.current);
});
await _recorder.stop(); // returns the .m4a file path
```

**Upload flow:**

```dart
// PrivateChatCubit.sendVoice()
final fileUrl = await _repo.uploadVoice(filePath: path, duration: seconds);
_wsService.sendVoice(receiverId: ..., durationSeconds: seconds, fileUrl: fileUrl);
```

**Playback:** `AudioPlayerService` wraps `just_audio`'s `AudioPlayer` as a singleton. Only one audio message can play globally at a time — `stopIfPlaying()` is called before any new audio starts:

```dart
Future<void> playUrl(String url) async {
  await stopIfPlaying();
  await _player.setUrl(url);
  await _player.play();
}
```

#### Chat Features Detail

**Reply-to:**
```dart
// PrivateChatCubit state carries the replyingTo message
PrivateChatLoaded(messages: [...], replyingTo: ChatMessage?)
// UI shows a preview banner above the input bar
// On send: replyToId is included in the WS payload; state is cleared
```

**In-chat search:**
```dart
// PrivateChatCubit.searchMessages(query)
final results = await _repo.searchMessages(query: query, partnerId: id);
// Returns list of chat IDs matching the query
// UI highlights matched messages; up/down arrows scroll to next/prev match
// Uses ScrollController + GlobalKey to identify message positions
```

**Edit message:**
```dart
// EditMessageDialog (AlertDialog) — inline edit
await _repo.editMessage(chatId: id, newText: text); // PATCH /chat/message/{id}
// WS echoes back 'message_edited' event → PrivateChatCubit updates list locally
```

**Seen receipts:** `POST /chat/seen/{otherUserId}` is called when `PrivateChatView` opens (via `PrivateChatCubit.markSeen()`). The WS also allows real-time seen delivery via `sendSeen(senderId)`.

**Pin conversation:** `POST /chat/pin/{partnerId}` toggles the pinned state. Pinned conversations appear at the top of the conversation list.

#### File Attachment System

`PickedFile` is defined in `chat/data/models/picked_file.dart` (not reusing `image_picker`'s `PickedFile`). The import in files that use both is:

```dart
import 'package:image_picker/image_picker.dart' hide PickedFile;
```

This avoids the name collision while keeping both packages usable in the same file.

`AttachmentBottomSheet` presents four options: camera, gallery, document, and audio file. Each option calls the corresponding `AttachmentService` method, which returns a `PickedFile`.

### 6.8 Quiz Feature (AI-Powered)

**Files:** `lib/features/quiz/`

#### What It Does

The quiz feature allows students (and teachers) to generate multiple-choice quizzes from any course file. The backend uses the **Google Gemini** AI model to read the file content and generate structured questions. The frontend handles the complete question-by-question interaction and receives per-question feedback on submission.

#### Models

```dart
class QuizSession {
  final String sessionId;  // server-assigned session UUID
  final int fileId;
  final List<QuizQuestion> questions;
}

class QuizQuestion {
  final int id;
  final String question;
  final QuizOption options;  // A, B, C, D
}

class QuizOption {
  final String a, b, c, d;
  String operator [](String key) { ... }  // supports options['A'] access
}

class QuizAttempt {
  final QuizQuestion question;
  final String? selectedAnswer;  // null = not yet answered
  final QuizAnswerResult? result; // null until submitted
  bool get isAnswered => selectedAnswer != null;
}

class QuizAnswerResult {
  final bool correct;
  final String correctAnswer;
  final String explanation;
  final String selectedAnswer;
}
```

#### State Machine

```
QuizInitial
    │
    ▼ generateQuiz(fileId)
QuizGenerating
    │
    ├─ success ──► QuizReady(sessionId, attempts, currentIndex: 0)
    │                   │
    │                   ▼ submitAnswer(selected)
    │             QuizEvaluating(base: QuizReady)
    │                   │
    │                   ├─ success ──► QuizReady (with updated attempt, result)
    │                   │                   │
    │                   │                   ▼ nextQuestion()
    │                   │             ┌─ not last → QuizReady(currentIndex + 1)
    │                   │             └─ last     → QuizFinished(attempts)
    │                   │
    │                   └─ error ──► QuizError(message)
    │
    └─ error ──► QuizError(message)
```

The quiz is **per-question evaluation** — the user selects an answer, it is immediately evaluated against the backend (`POST /quiz/evaluate`), and the result (correct/incorrect + explanation + correct answer highlighted) is shown before moving to the next question. The user cannot change an answer once submitted.

**`QuizReady` is immutable and carries helpers:**

```dart
QuizReady withUpdatedAttempt(int index, QuizAttempt updated) { ... }
QuizReady withIndex(int index) { ... }
int get correctCount => attempts.where((a) => a.result?.correct == true).length;
double get scorePercent => correctCount / totalQuestions * 100;
```

**`QuizFinished`** holds the final list of attempts with all results, used by `QuizResultView` to display a score ring (`ScoreRing` widget using `CustomPainter`) and a per-question review list.

**Error handling** in `_friendlyError(e)`:

```dart
if (msg.contains('rate limit') || msg.contains('429'))
  return 'AI rate limit reached. Please wait a minute and try again.';
if (msg.contains('503') || msg.contains('timed out'))
  return 'AI service is unavailable. Please try again later.';
```

This maps backend AI errors (Gemini rate limits, model unavailability) to user-friendly messages.

#### Why Quiz States Stay Together

`quiz_state.dart` contains all state subclasses in one file. BLoC state hierarchies are kept together by design — each subclass is a member of the same sealed family, and splitting them into separate files adds import indirection without architectural benefit. A developer reading `quiz_cubit.dart` can see the `import 'quiz_state.dart'` and immediately know where all states live.

### 6.9 Profile Feature

**Files:** `lib/features/profile/`

#### Profile Load

```
ProfileCubit.loadProfile()
  └─ ProfileRepo.getProfile()
        └─ GET /users/me
              └─ Returns ProfileUser (id, uniCode, name, email, role, avatarUrl, department, level)

ProfileCubit emits:
  ProfileInitial → ProfileLoading → ProfileLoaded(user) | ProfileError(message)
```

`ProfileUser.role` is a `ProfileRole` enum (student, doctor, ta, admin) with UI extensions:

```dart
extension ProfileRoleExt on ProfileRole {
  String get label; // "Student" | "Doctor" | "Teaching Assistant" | "Admin"
  String get shortLabel; // "STU" | "DR" | "TA" | "ADM"
  Color get color;       // from AppColors role palette
  Color get lightColor;
  IconData get icon;
}
```

#### Avatar Upload

```dart
// ProfileCubit.updateAvatar()
final image = await ImagePicker().pickImage(source: ImageSource.gallery);
if (image == null) return;

final form = FormData.fromMap({
  'file': await MultipartFile.fromFile(image.path),
});
final newUrl = await _repo.updatePicture(formData: form); // POST /users/me/picture
emit(ProfileLoaded(state.user.copyWith(avatarUrl: newUrl))); // optimistic update
```

The state is updated optimistically — the UI shows the new avatar before the server confirms.

#### Settings

`SettingsCubit` is provided at the app root (not inside `ProfileView`), so theme and locale changes take effect application-wide immediately:

```dart
// User selects "Dark" in ProfileThemeOption
await getIt<SettingsCubit>().setThemeMode(ThemeMode.dark);
// → saves to SharedPreferences
// → emits SettingsState(themeMode: ThemeMode.dark)
// → BlocBuilder<SettingsCubit> at MaterialApp root rebuilds
// → MaterialApp.themeMode = ThemeMode.dark
// → entire app switches to dark theme in one frame
```

`ProfileThemeOption` (light, dark, system) and `ProfileLangOption` (english, arabic) are defined alongside `ProfilePickerSheet<T>` in `settings_picker_sheet.dart` (via barrel exports), ensuring that any file importing the sheet also gets the option enums.

#### Change Password

`ChangePasswordCubit` manages two modes:

```dart
enum ChangePasswordMode { profile, firstLogin }
```

In **profile mode**: after success → pop back to profile screen. In **firstLogin mode**: after success → `AuthFlowService.markPasswordChanged(userId)` → `context.go(kHomeView)`.

**Live password requirements panel (`PasswordRequirementsPanel`):**

```dart
// Five live validation rules checked on every keystroke
final checks = [
  PasswordRequirementItem(label: 'At least 8 characters', met: pw.length >= 8),
  PasswordRequirementItem(label: 'Uppercase letter',      met: pw.contains(RegExp(r'[A-Z]'))),
  PasswordRequirementItem(label: 'Lowercase letter',      met: pw.contains(RegExp(r'[a-z]'))),
  PasswordRequirementItem(label: 'Number',                met: pw.contains(RegExp(r'\d'))),
  PasswordRequirementItem(label: 'Special character',     met: pw.contains(RegExp(r'[!@#\$%^&*]'))),
];
```

Each `PasswordRequirementRow` shows an animated circle icon (check mark in `AppColors.success` when met, X in `AppColors.error` when not).

#### Contact Us

```
ContactUsSheet (modal bottom sheet)
  ├─ IssueTypeSelector (horizontal scrollable chip row)
  │     IssueType: technical | course | account | general
  ├─ Subject field (TextFormField)
  ├─ Message field (multiline TextFormField)
  └─ SendButton (BlocBuilder on ContactCubit — shows spinner during loading)

ContactCubit.submit(issueType, subject, message)
  └─ POST /contact/ { issue_type, subject, message }
        ├─ success → snackbar + Navigator.pop (closes sheet)
        └─ error   → error snackbar with server message
```

#### Logout

```dart
// ProfileCubit.logout() / AuthRepo.logout()
await _datasource.logout();        // POST /auth/logout (token blacklist)
await _storage.clearAll();         // SecureStorageService.clearAll()
await LocalStorageService().clearIsLoggedIn();
getIt<SessionCubit>().clear();     // emits SessionUnauthenticated
// HomeViewBody listener fires → context.go(kLoginView)
```

The `POST /auth/logout` call is wrapped in a try-catch with a `finally` that always calls `_storage.clearAll()`. Even if the server is unreachable, the local session is always cleared — the user is never stuck in a logged-in state without a valid token.

---

## 7. Core Shared Components

### 7.1 ContentDetailsView

Located at `lib/core/shared/views/content_details/content_details_view.dart`. Used by three separate entry points:
- `AnnounDetailsView` → converts `Announcement` → `ContentDisplayItem`
- Course file detail → converts `CourseContent` with type `material` → `ContentDisplayItem`
- Assignment detail → converts `CourseContent` with type `assignment` → `ContentDisplayItem`

The view uses a `CustomScrollView` with a `SliverAppBar` for a collapsing parallax header. On `initState`, it calls `AnnounRepo.markRead(id)` as fire-and-forget (no await, no error handling) — a best-effort side effect that does not block the UI.

Sub-widgets (all in `core/shared/views/content_details/widgets/`):

| Widget | Purpose |
|--------|---------|
| `ContentDetailsAppBar` | Collapsing SliverAppBar with type color background |
| `ContentDetailsHeaderCard` | Author initials circle, title, date, priority badge |
| `ContentDetailsAuthorAvatar` | Colored letter-initial circle |
| `ContentDetailsLetterBody` | Rich text body with `flutter_linkify` for clickable URLs |
| `ContentDetailsAttachmentsSection` | List of `AttachmentTile` for each attachment |

### 7.2 Skeleton Loading System

Located at `lib/core/shared/widgets/skeleton/`.

**`SkeletonCardWrapper`**: receives an `index` parameter and creates an `AnimationController` with a 1100 ms repeat duration. The animation start is delayed by `index * 120 ms` to produce a staggered wave effect across multiple cards:

```dart
_controller = AnimationController(vsync: this, duration: Duration(milliseconds: 1100));
Future.delayed(Duration(milliseconds: widget.index * 120), () {
  if (mounted) _controller.repeat(reverse: true);
});
```

**`SkeletonBone`**: a `Container` with a `LinearGradient` that cycles between two grey shades, driven by `SkeletonCardWrapper`'s animation.

Used in: `AnnounLoadingSkeletonCard` (announcement list loading), `CoursesLoadingSkeleton` (course list loading), `ProfileLoadingView`.

Custom implementation was chosen over the `shimmer` package for full control over timing, color palette, and the ability to match each skeleton's shape exactly to the real content card it replaces.

### 7.3 Design Tokens

**`AppColors`** (`lib/core/theme/app_colors.dart`):

All colors are compile-time constants. The file also re-exports `context_ext.dart`, so importing `app_colors.dart` automatically gives access to `context.colorBackground`, `context.colorSurface`, etc.

```dart
// Usage in widgets
Container(color: context.colorBackground) // reads Theme for dark/light

// Light/dark-aware via BuildContext extension:
extension AppColorsExt on BuildContext {
  Color get colorBackground => Theme.of(this).scaffoldBackgroundColor;
  Color get colorSurface => Theme.of(this).cardColor;
  Color get colorDivider => Theme.of(this).dividerColor;
  // ...
}
```

**`AppTextStyles`** (`lib/core/theme/app_text_styles.dart`):

All styles use **Plus Jakarta Sans** via `google_fonts`. The type scale:

| Token | Size | Weight | Use |
|-------|------|--------|-----|
| `display` | 36 | 700 | Hero headlines (splash, onboarding) |
| `heading1` | 28 | 700 | Screen titles |
| `heading2` | 24 | 700 | Section headers |
| `heading3` | 20 | 600 | Card titles |
| `heading4` | 18 | 600 | Subsection headers |
| `bodyLarge` | 16 | 400 | Primary body text |
| `bodyMedium` | 14 | 400 | Secondary body text |
| `bodySmall` | 13 | 400 | Captions, hints |
| `buttonLarge` | 15 | 700 | Primary CTAs |
| `badgeText` | 10.5 | 700 | Chips, badges |

**`AppRadius`** and **`AppSpacing`** provide named constant `BorderRadius` and `double`/`SizedBox` values respectively, ensuring consistent spacing and corner rounding across the entire UI.

### 7.4 AttachmentTile

Located at `lib/core/shared/widgets/attachments/attachment_tile.dart`.

Used by both `ContentDetailsAttachmentsSection` (for announcement/course attachments) and `ChatAttachmentTile` (for chat file messages).

**`AttachmentFileState` enum:**

```
idle → [user taps download]
  └─► downloading (shows LinearProgressIndicator with Dio progress)
        ├─► done (file saved; re-tap opens the file)
        └─► error (shows error icon, auto-resets to idle after 2s)
```

**Image type**: instead of downloading to disk, opens `ImageViewerPage` (full-screen `InteractiveViewer`) directly using the URL.

**Already-downloaded check**: in `initState`, checks if the file path exists on disk. If it does, the tile starts in `done` state rather than `idle`, preventing redundant re-downloads.

### 7.5 Filter System

Located at `lib/core/shared/widgets/filter/`.

```dart
class FilterItem<T> {
  final String label;
  final T value;
}
```

`FeatureFilterRow<T>` renders a `SingleChildScrollView` with horizontal `scrollDirection`, displaying one `FeatureFilterChip` per item. The selected chip applies the accent color; unselected chips are neutral. Used in `CourseDetailsLoadedScaffold` to switch between the three content tabs (Announcements / Files / Assignments).

### 7.6 AnnouncementChangeNotifier

Located at `lib/core/events/announcement_change_notifier.dart`.

```dart
class AnnouncementChangeNotifier extends ChangeNotifier {
  Announcement? _replaced;
  String? _deletedId;
  String? _markedReadId;
  Announcement? _added;

  void notifyReplace(Announcement ann) { _replaced = ann; ...; notifyListeners(); }
  void notifyDelete(String id)         { _deletedId = id; ...; notifyListeners(); }
  void notifyMarkRead(String id)       { _markedReadId = id; ...; notifyListeners(); }
  void notifyNew(Announcement ann)     { _added = ann; ...; notifyListeners(); }
}
```

**Why `ChangeNotifier` over Cubit or Stream:**
- A Cubit requires a `BlocProvider` somewhere in the ancestor tree. `AnnouncementChangeNotifier` needs to notify `CourseDetailsBody` and `AnnounCubit` simultaneously — they may be in completely separate subtrees.
- Streams would require each listener to manage its own `StreamSubscription` and `cancel()` in `dispose`.
- `ChangeNotifier.addListener` / `removeListener` maps perfectly to `initState` / `dispose` in `StatefulWidget`, and `GetIt` provides the singleton reference without any ancestor requirement.

Each `notify*` method clears all other fields before calling `notifyListeners()`, so listeners can check exactly one non-null field to determine what changed.

---

## 8. Localization

The application supports two locales: **English** (`en`) and **Arabic** (`ar`).

**Implementation:**

```
lib/core/localization/
├── app_localizations.dart       ← abstract base class with .delegate and .of(context)
├── app_localizations_en.dart    ← English string implementations
└── app_localizations_ar.dart    ← Arabic string implementations
```

All user-facing strings are accessed via `AppLocalizations.of(context)!.stringKey`. No string literals appear directly in widget builds.

**Runtime locale switching** (no app restart required):

```dart
// User selects "Arabic" in ProfileLangOption
await getIt<SettingsCubit>().setLocale(const Locale('ar'));
// → saves 'ar' to SharedPreferences
// → emits SettingsState(locale: Locale('ar'))
// → BlocBuilder<SettingsCubit> at MaterialApp root triggers rebuild
// → MaterialApp.locale = Locale('ar')
// → all text immediately renders in Arabic
```

**RTL support**: Flutter's `MaterialApp` automatically mirrors the layout direction when the active locale is Arabic (`TextDirection.rtl`). No manual RTL handling is needed in individual widgets.

**MaterialApp wiring:**

```dart
MaterialApp.router(
  locale: settings.locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales, // [Locale('en'), Locale('ar')]
)
```

---

## 9. Security Considerations

### Token Storage

JWT access tokens are stored in `FlutterSecureStorage` with Android-specific options:

```dart
const secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
);
```

On **Android**: `EncryptedSharedPreferences` with AES-256 encryption, backed by the Android Keystore system. The encryption key is hardware-backed on devices that support it.

On **iOS**: stored in the system **Keychain**, which is isolated per application and sandboxed by the OS.

Plain `SharedPreferences` (used for theme, locale, onboarding flags) stores **no sensitive data**. The `isLoggedIn` flag stored there is non-sensitive — it is purely a hint to the splash screen; the actual authentication gate is the JWT in SecureStorage.

### Token Injection

`AuthInterceptor` adds `Authorization: Bearer <token>` to every request that is not in the explicit public paths set (`{login, forgotPassword, verifyOtp, resetPassword}`). A missing or null token results in the header being omitted — the server will return 401, triggering the session clear flow.

### Session Expiry Handling

Any 401 response — whether from a network call or a WebSocket authentication failure — triggers `_handleExpiredSession()`:

1. `SecureStorageService.clearAll()` — removes JWT, userId, typeCode from encrypted storage.
2. `LocalStorageService().clearIsLoggedIn()` — removes the session persistence flag.
3. `SessionCubit.clear()` — emits `SessionUnauthenticated`, which `HomeViewBody` uses to navigate to the login screen.

This guarantees that a user with an expired or revoked token is never left in an inconsistent state.

### First-Login Password Enforcement

`AuthFlowService` checks `AuthUserModel.isTemporaryPassword` (mapped from the backend's `current_password` field). If `true` and the user has not yet changed their password on this device, navigation is forced to `ChangePasswordView` with `ChangePasswordMode.firstLogin`. The user cannot reach `HomeView` until the password is changed and `AuthFlowService.markPasswordChanged(userId)` is called.

### No Hardcoded Secrets

No API keys, JWT secrets, or credentials appear in the source code. The `firebase_options.dart` file contains only Firebase project identifiers (not secrets), which is the standard Firebase approach for client-side configuration.

---

## 10. Limitations & Known Constraints

| Limitation | Impact | Notes |
|-----------|--------|-------|
| `baseUrl` hardcoded to `http://10.0.2.2:8000` | App only works on Android emulator pointing to local dev server | Must be changed to the production server URL before any deployment |
| No push notifications (FCM) | Users receive no alerts when the app is in the background | Firebase is initialized but FCM is not wired up |
| No offline mode | App is unusable without an active internet connection | No local database or cache layer |
| Quiz depends on backend AI (Gemini) | If the AI model is rate-limited or unavailable, quiz generation fails | `_friendlyError()` maps 429 and 503 to user-readable messages |
| Firebase partially integrated | `firebase_core` and `firebase_auth` are initialized, but Firebase Auth is not used for sign-in | Firebase Auth is present for future FCM token registration |
| No in-app assignment submission | Students cannot upload assignment files through the app | Assignment details are shown, but submission happens externally |
| WebSocket reconnect (Chat) | `ChatWebSocketService` does not implement exponential backoff | It reconnects lazily when `ensureConnected()` is called on the next open |
| WebSocket reconnect (Announcements) | `AnnouncementWsService` reconnects after a fixed 5-second delay | No exponential backoff |
| HTTP scheme detection | WS URL derived by `replaceFirst('http://', 'ws://')` | Must support both `http` and `https` for production (already handles both via the replace logic) |

---

## 11. Future Improvements

### Push Notifications (Firebase Cloud Messaging)

`firebase_core` and `firebase_auth` are already initialized. Implementing FCM requires:
1. Add `firebase_messaging` package.
2. Request notification permissions in `main()`.
3. Register the FCM token with the backend on login.
4. Handle `FirebaseMessaging.onMessage` (foreground) and `onBackgroundMessage` (background).
5. Show local notifications via `flutter_local_notifications`.

### Offline Caching

Add `hive` or `isar` as a local database layer. Cache:
- Last 50 announcements per role.
- Course list for the authenticated user.
- Last 100 messages per chat conversation.

Implement a cache-first strategy: show cached data immediately, then update from the network in the background.

### Video Calls

Integrate `flutter_webrtc` for real-time video calling between students and doctors. This would require signaling support on the backend (WebSocket-based offer/answer/ICE exchange).

### In-App Assignment Submission

Add a file upload flow to the assignment detail screen. The backend already has file upload endpoints (`/files`); the frontend just needs a picker and multipart upload.

### Admin Analytics Dashboard

A dedicated admin screen showing:
- Total active users by role.
- Announcement reach (total recipients per announcement).
- Unread rate (how many announcements are opened).
- Course activity metrics.

### Biometric Login

Integrate `local_auth` to offer Face ID / Fingerprint authentication. The flow: user authenticates biometrically → app reads JWT from `SecureStorageService` → skips email/password entry. Requires the user to have previously logged in with credentials and opted into biometric login.

### Image-Based Quiz Questions

Extend `QuizQuestion` to include an optional `imageUrl` field. The quiz UI renders the image above the question text. The backend Gemini prompt would need to support multimodal (image + text) question generation.

### Per-Message Read Receipts

Current seen status is per-conversation. Add per-message receipts: each message gets a `seenBy: List<int>` field. The WS `seen` event would carry the message ID rather than just the sender ID.

---

## 12. Testing Strategy

### Test Location

```
test/
├── features/
│   ├── authentication/
│   │   ├── models/         ← AuthUserModel fromJson/toJson tests
│   │   └── cubit/          ← LoginCubit state transition tests
│   ├── announcement/
│   │   └── models/         ← Announcement fromJson/toJson tests
│   ├── chat/
│   │   ├── models/         ← ChatMessage fromJson tests
│   │   └── utils/          ← chat_time_formatter tests
│   ├── course/
│   │   └── models/         ← Course, CourseContent fromJson tests
│   ├── quiz/
│   │   └── models/         ← QuizSession, QuizQuestion fromJson tests
│   └── profile/
│       └── models/         ← ProfileUser fromJson tests
├── core/
│   ├── session/
│   │   ├── app_role_test.dart     ← AppRole.fromTypeCode + permission guards
│   │   └── session_cubit_test.dart
│   ├── settings/
│   │   └── settings_cubit_test.dart
│   ├── errors/
│   │   └── network_exception_test.dart
│   └── utils/
│       ├── auth_validators_test.dart
│       └── link_utils_test.dart
```

### What Is Currently Tested

**Model serialization (fromJson / toJson):**
- `AuthUserModel.fromJson`: verifies all fields including `isTemporaryPassword` from `current_password`.
- `Announcement.fromJson`: verifies all targeting fields, attachment parsing, enum deserialization.
- `ChatMessage.fromJson`: verifies content types, timestamps, reply nesting.
- `Course.fromJson`, `CourseContent.fromJson`, `QuizSession.fromJson`, `ProfileUser.fromJson`.

**Cubit state transitions:**

```dart
// Example: LoginCubit
blocTest<LoginCubit, LoginState>(
  'emits [LoginLoading, LoginSuccess] on successful login',
  build: () {
    when(() => mockRepo.login(email: any(), password: any()))
        .thenAnswer((_) async => fakeUser);
    return LoginCubit(mockRepo);
  },
  act: (cubit) => cubit.login('test@eru.edu.eg', 'Pass123!'),
  expect: () => [LoginLoading(), LoginSuccess(fakeUser)],
);
```

**Utility functions:**
- `auth_validators.dart`: valid email, invalid email, empty password, short password.
- `chat_time_formatter.dart`: today, yesterday, date more than 7 days ago.
- `link_utils.dart`: detects URLs, returns null for plain text.

**Core logic:**
- `AppRole.fromTypeCode`: each type code + unknown codes → `AppRole.student`.
- `AppRole` permission guards: `canPostAnnouncements`, `isAdmin`, `hasBottomNav` for all four roles.
- `NetworkException.fromDioError`: timeout, connection error, 400, 401, 404, 422, 429, 500.
- `SessionCubit`: `restoreFromStorage` with and without stored credentials, `initFromAuth`, `clear`.
- `SettingsCubit`: `setThemeMode`, `setLocale`, `loadSettings`.

### Testing Tools

| Tool | Role |
|------|------|
| `flutter_test` | Test runner, `expect`, `setUp` |
| `bloc_test` | `blocTest` function for Cubit assertion with `act`/`expect`/`emitsInOrder` |
| `mocktail` | `Mock` base class + `when().thenAnswer()` + `verify()` for repo interfaces |

### Coverage Gaps — Recommended to Add

| Priority | What to Add |
|----------|------------|
| High | `AnnounCubit`: test `loadForStudent`, `loadForDoctor`, `silentRefresh`, `localMarkRead`, `localDelete`, `prependAnnouncement`. |
| High | `PrivateChatCubit`: test message sending, WS event handling (receive, edit, delete, typing, seen). |
| High | `QuizCubit`: test `generateQuiz` success/error, `submitAnswer` correct/incorrect, `nextQuestion`, `QuizFinished` transition. |
| High | `CourseDetailsCubit`: test `loadDetails`, `silentRefresh`, `removeContent`, `updateAnnouncementContent`. |
| Medium | `AnnounRepoImpl`, `ChatRepoImpl`, `CourseRepoImpl`, `QuizRepoImpl`: test with mocked Dio. |
| Medium | `ProfileCubit`: test `loadProfile`, `updateAvatar`, `logout`. |
| Medium | `AuthFlowService.resolvePostLoginRoute`: test isTemporaryPassword true/false + alreadyChanged combinations. |
| Low | Widget tests for `LoginForm` (validation, submit button enable/disable). |
| Low | Integration test: full auth flow from login to HomeView. |

---

## 13. Package Dependency Rationale

| Package | Version | Purpose | Why This / Not Alternative |
|---------|---------|---------|---------------------------|
| `flutter_bloc` | ^9.1.1 | State management | Industry standard, testable with `bloc_test`, scales from simple Cubits to full BLoC without refactor |
| `get_it` | ^9.2.1 | Dependency injection | Zero Flutter coupling (pure Dart), O(1) lookup, no code generation required |
| `go_router` | ^17.2.0 | Navigation | Declarative, deep-link ready, type-safe extras, official Flutter team recommendation |
| `dio` | ^5.8.0 | HTTP client | Interceptor pipeline, multipart support, cancel tokens, `validateStatus` customization |
| `flutter_secure_storage` | ^9.2.4 | JWT persistence | OS-level encryption (Keychain on iOS, EncryptedSharedPreferences on Android) |
| `shared_preferences` | ^2.5.5 | Non-sensitive preferences | Simple K/V, sufficient for theme/locale/onboarding flags |
| `record` | ^5.0.0 | Audio recording | Cross-platform (.m4a output), amplitude stream, simple start/stop API |
| `just_audio` | ^0.9.39 | Audio playback | Robust, background audio support, URL streaming, seekable |
| `audio_session` | ^0.1.25 | Audio focus | Required to properly interrupt other apps' audio and handle interruptions |
| `mobile_scanner` | ^6.0.10 | QR code scanning | Fast decode, no Play Services dependency, works offline |
| `image_picker` | latest | Camera / gallery | Official Flutter team package, simplest API |
| `file_picker` | latest | Document picker | Supports all file types, returns file paths + metadata cross-platform |
| `open_filex` | latest | Open downloaded files | Opens PDFs, docs, images in the OS-default app without launching a browser |
| `gal` | latest | Save images to gallery | Handles Android 10+ scoped storage correctly; `image_gallery_saver` does not |
| `path_provider` | latest | Temp/documents directory | Required for audio recording output path and file download destination |
| `flutter_linkify` | latest | Clickable links in text | Lightweight, integrates with TextSpan, no browser dependency |
| `any_link_preview` | latest | Link preview cards | Auto-fetches Open Graph metadata, caches results |
| `url_launcher` | latest | Open URLs externally | Official Flutter team package |
| `dartz` | ^0.10.1 | Either type / FP utilities | Clean `Either<Failure, T>` error handling at repo boundaries without throwing |
| `equatable` | ^2.0.8 | Value equality for states | Required by `bloc_test` assertions; prevents false "not equal" in state comparison |
| `emoji_picker_flutter` | latest | Emoji picker in chat | Full Unicode emoji support, searchable, skin tone variants |
| `smooth_page_indicator` | latest | Onboarding page dots | Animated dot transitions, highly customizable shape and color |
| `google_fonts` | ^8.0.2 | Typography | 1000+ fonts with automatic caching and fallback to bundled fonts |
| `firebase_core` | ^4.7.0 | Firebase initialization | Required foundation for any Firebase service |
| `firebase_auth` | ^6.4.0 | Firebase Auth | Present for future FCM token registration; not used for sign-in |
| `flutter_localizations` | SDK | Localization delegates | Official Flutter package for Material/Cupertino locale support |
| `intl` | ^0.20.2 | Date/number formatting | Required by `flutter_localizations` for ARB file processing |

---

*AI Connect — Technical Documentation*
*Package: ai_eru_tawasol | Flutter 3.x | Egyptian Russian University*
*Generated: 2026-06-16*
