# AI Connect — Documentation Generation Prompt

> Copy everything inside the code block below and paste it into a new Claude conversation.
> Claude will produce the full project documentation as a Markdown document.

---

```
You are a senior technical writer and software architect tasked with producing
a complete, professional, and publication-ready documentation book for a
Flutter graduation project called "AI Connect" (package name: ai_eru_tawasol).

You have full access to the entire codebase. Your documentation must be written
in formal technical English, structured as a comprehensive reference document
suitable for a university graduation committee, future developers, and end users.
Do NOT summarize — be exhaustive, precise, and thorough on every section.

════════════════════════════════════════════════════════════
 PROJECT CONTEXT
════════════════════════════════════════════════════════════

AI Connect is a cross-platform mobile application (Android & iOS) built with
Flutter for the Egyptian Russian University (ERU). It serves as a unified
communication and academic management platform connecting four user roles:
Students, Doctors (Professors), Teaching Assistants (TAs), and Admins.

The app integrates real-time messaging, AI-powered quiz generation, course
material distribution, announcement broadcasting, and user profile management
into a single cohesive product.

The backend is a REST API + WebSocket server. The frontend (this codebase)
communicates with it exclusively via Dio (HTTP) and native Dart WebSockets.
Base URL is currently configured for Android emulator localhost (10.0.2.2:8000)
and must be changed before production deployment.

────────────────────────────────────────────────────────────
 TECH STACK
────────────────────────────────────────────────────────────
- Framework        : Flutter 3.x  (Dart SDK ≥ 3.0)
- State Management : flutter_bloc ^9.1.1 / Cubit pattern
- Navigation       : go_router ^17.2.0 (declarative, type-safe)
- DI / IoC         : get_it ^9.2.1 (service locator, singletons)
- HTTP Client      : dio ^5.8.0
- Real-time        : Native Dart WebSocket (dart:io)
- Secure Storage   : flutter_secure_storage ^9.2.4 (AES encrypted)
- Local Prefs      : shared_preferences ^2.5.5
- Audio Recording  : record ^5.0.0
- Audio Playback   : just_audio ^0.9.39 + audio_session ^0.1.25
- File Handling    : image_picker, file_picker, open_filex,
                     gal, path_provider
- QR / Barcode     : mobile_scanner ^6.0.10
- Localization     : flutter_localizations + intl ^0.20.2
                     (ARB files — Arabic + English)
- Fonts            : google_fonts ^8.0.2
- Links            : flutter_linkify, any_link_preview, url_launcher
- Functional       : dartz ^0.10.1, equatable ^2.0.8
- Firebase         : firebase_core ^4.7.0, firebase_auth ^6.4.0
- Testing          : flutter_test, bloc_test ^10.0.0, mocktail ^1.0.4
- Architecture     : Clean Architecture — feature-first folder structure
                     (Data → Repository abstraction → Presentation)

────────────────────────────────────────────────────────────
 FOLDER STRUCTURE OVERVIEW
────────────────────────────────────────────────────────────

lib/
├── main.dart
├── core/
│   ├── design/          (app_radius, app_spacing, app_shadows)
│   ├── errors/          (NetworkException)
│   ├── events/          (AnnouncementChangeNotifier)
│   ├── extensions/      (context_ext — colorX theme extensions)
│   ├── localization/    (AppLocalizations, ARB files)
│   ├── network/         (DioClient, ApiConstants, AuthInterceptor)
│   ├── services/        (SecureStorageService, LocalStorageService,
│   │                     ServiceLocator, AuthFlowService)
│   ├── session/         (SessionCubit, SessionState, AppRole)
│   ├── settings/        (SettingsCubit, SettingsState)
│   ├── theme/           (AppColors, AppTextStyles, AppTheme)
│   ├── utils/           (AppRouter)
│   └── shared/
│       ├── models/      (ContentDisplayItem, ContentDisplayAttachment)
│       ├── views/       (ContentDetailsView + widgets)
│       └── widgets/     (skeleton, filter, badges, letter,
│                         attachments, meta, states)
└── features/
    ├── splash/
    ├── onboarding/
    ├── authentication/
    ├── home/
    ├── announcement/
    ├── course/
    ├── chat/
    ├── quiz/
    └── profile/

════════════════════════════════════════════════════════════
 DOCUMENTATION STRUCTURE — produce ALL sections in full
════════════════════════════════════════════════════════════

## 1. Executive Summary
   - What AI Connect is and why it was built
   - The problem it solves in a university context
   - Target users and the value each role receives
   - High-level feature list with one-line description per feature
   - Why Flutter was chosen as the framework

## 2. System Architecture

   ### 2.1 Clean Architecture
   - Explain the three-layer model: Data, Repository abstraction,
     Presentation — and what responsibility each layer owns
   - Why this was chosen over MVC / MVVM / simple setState
   - How the layers are enforced through folder structure
   - Dependency rule: outer layers import inner, never the reverse

   ### 2.2 Feature-First Folder Structure
   - Explain the feature isolation principle
   - Walk through every feature folder and its internal structure:
     data/ (models, datasources, repos, services)
     presentation/ (manager/cubits, view/pages, view/widgets)
   - Why this scales better than layer-first organization

   ### 2.3 The core/ Layer
   - Explain every sub-folder and its purpose
   - Why core/ is a shared foundation that features import FROM
     but never the reverse
   - The role of shared/widgets vs feature-specific widgets

   ### 2.4 State Management — Cubit Pattern
   - What a Cubit is vs a full BLoC — why Cubit was chosen
     (less boilerplate, sufficient for this scale)
   - State lifecycle: Cubit emits state → BlocBuilder rebuilds UI
   - How BlocProvider, BlocBuilder, BlocListener, BlocConsumer
     are each used and when to choose which
   - How Cubits are provided: some at root (SessionCubit,
     SettingsCubit), some scoped to a screen (LoginCubit, etc.)

   ### 2.5 Dependency Injection — GetIt Service Locator
   - What GetIt does and why a service locator beats manual
     constructor injection at this scale
   - The full startup sequence in setupServiceLocator():
     SecureStorage → DioClient → Auth → Profile → Session →
     Course → Chat → Events → Announcements → Assignments →
     Quiz → Settings
   - Why all registrations are singletons
   - How features access services via getIt<T>()

   ### 2.6 Navigation — GoRouter
   - Declarative routing vs imperative Navigator.push
   - AppRouter: all named route constants and their screen mappings
   - How typed extras pass complex objects between screens
     (Announcement, CourseDetailsArgs, QuizArgs, etc.)
   - Role-based navigation decisions (admin vs student flow)
   - Redirect guards and the splash decision tree

   ### 2.7 Networking — DioClient + AuthInterceptor
   - DioClient configuration: baseUrl, timeouts, headers,
     validateStatus (why status < 500 is allowed)
   - AuthInterceptor: how every request gets the Bearer token
     injected from SecureStorageService
   - 401 handling: token expiry → clear session → redirect login
   - ApiConstants: every endpoint organized by domain

   ### 2.8 Real-Time Layer — WebSocket
   - Two WebSocket channels: chat (wsChat) and announcements
     (wsAnnouncements)
   - ChatWebSocketService: connect, authenticate via first frame
     (JSON token message), heartbeat ping every 30 s,
     auto-reconnect on disconnect, message routing to stream
   - AnnouncementWsService: similar lifecycle, pushes new
     announcement IDs to a broadcast stream
   - Why WebSocket was chosen over polling or SSE

## 3. User Roles & Permissions

   - AppRole enum: student / doctor / ta / admin
   - Full permission matrix table:
     | Permission              | Student | Doctor | TA  | Admin |
     |-------------------------|---------|--------|-----|-------|
     | View announcements      | ✅      | ✅     | ✅  | ✅    |
     | Post announcements      | ❌      | ✅     | ✅  | ✅    |
     | View courses            | ✅      | ✅     | ✅  | ❌    |
     | Bottom navigation bar   | ✅      | ✅     | ✅  | ❌    |
     | Admin full-screen feed  | ❌      | ❌     | ❌  | ✅    |
     | Take AI quiz            | ✅      | ✅     | ✅  | ❌    |
     | Change password         | ✅      | ✅     | ✅  | ✅    |
   - How AppRole maps to feature-specific roles:
     toAnnounRole, toCourseRole, toProfileRole — and why
     these adapters exist instead of using AppRole everywhere
   - Guard methods: canPostAnnouncements, isAdmin, hasBottomNav

## 4. App Flow & Navigation Map

   - Full cold-start decision tree (ASCII/Mermaid diagram):
     App Launch
       └─ SplashView (1.6 s animation + 2.6 s delay)
            ├─ hasToken && isLoggedIn → restoreSession → HomeView
            ├─ hasSeenOnboarding (no token) → LoginView
            └─ first install → OnBoardingView → LoginView

   - Post-login role routing:
     └─ HomeView
          ├─ Admin → full-screen AnnounView + FAB
          └─ Student/Doctor/TA → BottomNav (tabs vary by role)
                ├─ Tab 0: Announcements (+ FAB if doctor/TA)
                ├─ Tab 1: Courses
                ├─ Tab 2: Chat
                └─ Tab 3: Profile

   - Full route registry table with extras type for each route

## 5. Session & Authentication

   - SessionCubit as global identity single source of truth
   - SessionState: Initial → Authenticated(role, userId)
                             or Unauthenticated
   - Why SessionCubit is provided at the MaterialApp level
   - restoreFromStorage(): how splash hydrates the session
   - initFromAuth(): called immediately after successful login
   - clear(): called on logout
   - How HomeViewBody listens to SessionUnauthenticated and
     redirects to Login automatically

## 6. Feature Deep-Dives

   ### 6.1 Splash Feature
   - File: features/splash/presentation/view/widgets/
             splash_view_body.dart
   - Six staggered animations on a single AnimationController
     (1600 ms): background fade → logo scale+fade → name
     slide+fade → loader fade
   - Navigation logic after 2600 ms delay:
     SecureStorage token check + LocalStorage isLoggedIn flag
   - Why two separate checks (token + isLoggedIn): token may
     exist from a previous session where Remember Me was off

   ### 6.2 Onboarding Feature
   - Five pages with per-page entrance animations (8 animations
     per page using Interval curves)
   - PageController with NeverScrollableScrollPhysics (manual
     navigation only via button)
   - Skip button dismisses entire flow
   - Completion saved via LocalStorageService.saveHasSeenOnboarding
   - Localized titles and subtitles per page

   ### 6.3 Authentication Feature

   #### Login Flow
   - LoginForm validates email + password locally first
   - LoginCubit.login() → AuthRepo.login() →
     AuthRemoteDatasource (POST /auth/login)
   - On success: token + userType saved to SecureStorageService,
     isLoggedIn flag saved to LocalStorageService,
     SessionCubit.initFromAuth() called,
     navigate to HomeView (or FirstLoginChangePassword if needed)
   - On failure: LoginError state with message shown in UI

   #### Forget Password → OTP → Reset Password
   - Step 1: POST /auth/forgot-password (email)
   - Step 2: POST /auth/verify-otp (email + otp) → resetToken
   - Step 3: POST /auth/reset-password (resetToken + newPassword)
   - OTP resend with countdown timer
   - ResetPasswordSuccessContent shown after successful reset

   #### First-Login Forced Password Change
   - ChangePasswordMode enum: profile vs firstLogin
   - In firstLogin mode: after change → AuthFlowService marks
     passwordChanged in LocalStorage → navigate to Home
   - Why this exists: backend sets is_first_login flag for new
     university accounts

   #### AuthInterceptor Detail
   - onRequest: reads token from SecureStorage, adds
     Authorization: Bearer <token> header
   - onError: intercepts 401 → clears storage → emits
     SessionUnauthenticated → GoRouter redirects to Login

   ### 6.4 Home Feature
   - HomeViewBody uses BlocConsumer on SessionCubit
   - Admin path: raw Scaffold with AnnounView + FAB, no bottom nav
   - Non-admin path: Scaffold with HomeBottomNavigationBar
   - buildPages(role) returns the tab list based on role
   - FAB visibility: only if canPostAnnouncements AND on tab 0

   ### 6.5 Announcement Feature

   #### Data Models
   - Announcement: id, title, body, type, priority, target,
     attachments, senderName, createdAt, isRead, course info
   - AnnouncementType: normal / materialFile / assignment
   - AnnouncementPriority: normal / important / urgent
   - AnnouncementTarget: all / course / courseDepartment /
     department / level / student / users / role

   #### Cubit Architecture
   - AnnounCubit: loads paginated feed, handles WS new-message
     events, markRead, delete
   - AddAnnounCubit: manages the multi-step create/edit form
     including audience selection, file attachments, recipient search

   #### Audience Targeting System
   - Admin sees: All / Department / Level / Role /
     Specific Students targeting options
   - Doctor/TA sees: Course / Specific Students within their
     course only
   - DrAudienceType vs admin filter: two completely separate
     selector widgets because the permission scope differs

   #### Add Announcement Flow
   Step 1: AnnounTypeSelector → pick Normal / File / Assignment
   Step 2: AudienceSelector → pick target (role-specific UI)
   Step 3: AttachmentPickerSheet → pick files from device
   Step 4: RecipientSearch → search users by name/code
   Step 5: Submit → multipart POST /announcements

   #### Real-Time Delivery
   - AnnouncementWsService streams new announcement IDs
   - AnnounCubit listens → fetches new item → inserts at top
   - AnnouncementChangeNotifier (ChangeNotifier pattern) propagates
     edit/delete/markRead events to all listening widgets without
     direct coupling

   #### QR Scanner (Attendance)
   - mobile_scanner renders camera feed
   - ScannerOverlay draws the cutout with CornerBorders
   - CornerPainter (CustomPainter) draws the four corner L-shapes
   - On successful QR decode → action TBD by backend

   ### 6.6 Course Feature

   #### Models
   - Course: id, name, doctorName, department, level, typeCode
   - CourseRole: student / doctor (TA uses doctor role)
   - ContentType: announcement / material / assignment
   - ContentFileType: pdf / image / doc / other

   #### Course List
   - CoursesCubit fetches student or teacher materials depending
     on role (studentMaterials(userId) vs teacherMaterials(userId))
   - CourseCard has press-scale animation + staggered entrance
     animation based on index

   #### Course Details
   - Three tabs: Announcements / Files / Assignments
   - CourseDetailsBody subscribes to AnnouncementWsService AND
     AnnouncementChangeNotifier for live updates
   - silentRefresh(): reload without full loading state
   - removeContent / updateAnnouncementContent / localMarkRead:
     optimistic local updates before next sync

   #### Unified Content Detail View
   - ContentDetailsView (in core/shared) handles display for
     announcements, files, and assignments identically
   - ContentDisplayItem is the shared model all three map to
   - This avoids three separate detail screens for essentially
     the same layout

   ### 6.7 Chat Feature

   #### Architecture Overview
   - ChatRepo (abstract) ← ChatRepoImpl ← ChatRemoteDatasource
   - ChatWebSocketService: singleton, handles all real-time events
   - Three services registered in GetIt:
     ChatWebSocketService, VoiceRecorderService, AudioPlayerService

   #### WebSocket Message Protocol
   - On connect: send {"token": "<jwt>"} for auth
   - Incoming message types: message, typing, seen, online_status,
     message_deleted, message_edited, reaction
   - Heartbeat: ping every 30 s to keep connection alive
   - Reconnect: automatic with exponential backoff logic

   #### Message Types & Handling
   | Type    | Upload endpoint          | Display widget         |
   |---------|--------------------------|------------------------|
   | text    | none (WS send)           | text bubble            |
   | image   | POST /chat/upload/file   | image thumbnail        |
   | voice   | POST /chat/upload/voice  | VoiceMessageWidget     |
   | file    | POST /chat/upload/file   | MessageFileContent     |

   #### Voice Message System
   - Recording: VoiceRecorderService wraps record package
     → .m4a file in temp directory
   - Amplitude stream: polled every 100 ms (not onAmplitudeChanged
     — avoids single-subscription platform bug)
   - Upload: multipart POST /chat/upload/voice
   - Playback: AudioPlayerService (just_audio singleton)
     → only one message plays at a time globally
     → stopIfPlaying() called when another message starts

   #### File Attachment System
   - AttachmentService: camera / gallery / document / audio picker
   - PickedFile: path + name + type — extracted to own file to
     avoid name conflict with image_picker's PickedFile
     (hidden with: import 'package:image_picker/...' hide PickedFile)

   #### Chat Features Detail
   - Reply-to: replyingTo message stored in PrivateChatCubit state,
     shown as banner above input bar, cleared on send/cancel
   - Edit message: inline edit dialog (EditMessageDialog),
     PATCH /chat/message/<id>
   - Delete message: DELETE /chat/message/<id>
   - Seen receipts: POST /chat/seen/<otherUserId> on view
   - In-chat search: query → GET /chat/search → result IDs list
     → navigate up/down with scroll-to + highlight animation
   - Pin conversation: POST /chat/pin/<partnerId>

   #### New Chat Sheet
   - Bottom sheet with user search
   - Debounced search input → GET /chat/conversations with filter
   - Tapping a user navigates to PrivateChatView

   ### 6.8 Quiz Feature (AI-Powered)

   #### What It Does
   - Student selects a course → app sends course context to backend
   - Backend AI generates N multiple-choice questions
   - Student answers → submits → receives score + per-question
     feedback with correct answer highlighted

   #### Flow
   QuizView → QuizCubit.generate(courseId, questionCount)
     → QuizRepo → QuizRemoteDatasource
     → POST /quiz/generate { course_id, count }
     → QuizState.loaded (list of QuizQuestion)
   User answers all questions
     → QuizCubit.submit()
     → POST /quiz/evaluate { questions + selected answers }
     → QuizState.result (score, feedback per question)

   #### State Hierarchy (all in quiz_state.dart — kept together)
   QuizInitial → QuizLoading → QuizLoaded(questions, answers)
   → QuizSubmitting → QuizResult(score, feedback) / QuizError

   #### Why States Stay Together
   BLoC state hierarchies are kept in a single file by design.
   Splitting each state into its own file creates unnecessary
   indirection for what is logically one sealed class family.

   ### 6.9 Profile Feature

   #### Profile Load
   - ProfileCubit.loadProfile() → GET /users/me
   - ProfileState: Initial → Loading → Loaded(ProfileUser) → Error
   - ProfileUser: id, uniCode, name, email, role, avatarUrl,
     department, level

   #### Avatar Upload
   - ImagePicker → pick from gallery
   - Multipart POST /users/me/picture
   - ProfileCubit updates local state optimistically

   #### Settings
   - SettingsCubit (provided at app root via GetIt):
     setThemeMode() → SharedPreferences → MaterialApp rebuilds
     setLocale() → SharedPreferences → MaterialApp rebuilds
   - ProfileThemeOption: light / dark / system
   - ProfileLangOption: english / arabic

   #### Change Password
   - ChangePasswordMode: profile (changes and stays) vs
     firstLogin (changes then navigates to Home)
   - Password requirements panel: live validation of 5 rules
     (min 8 chars, uppercase, lowercase, digit, special char)

   #### Contact Us
   - IssueType: technical / course / account / general
   - ContactCubit → POST /contact/ with ContactRequest
   - Success: snackbar + sheet closes
   - Failure: error snackbar with message from backend

   #### Logout
   - AuthRepo.logout() → POST /auth/logout (token invalidation)
   - SecureStorageService.clearAll() (removes token)
   - LocalStorageService clears isLoggedIn
   - SessionCubit.clear() → emits SessionUnauthenticated
   - HomeViewBody listener triggers navigation to LoginView

## 7. Core Shared Components

   ### 7.1 ContentDetailsView
   - Shared screen in core/shared/views/content_details/
   - Used by: announcement details, course file details,
     assignment details
   - Accepts ContentDisplayItem (title, body, sender, date,
     attachments, priority, type badge)
   - Calls AnnounRepo.markRead() on initState (fire-and-forget)
   - Uses CustomScrollView with SliverAppBar for parallax header

   ### 7.2 Skeleton Loading System
   - SkeletonCardWrapper: AnimationController 1100 ms repeat,
     staggered by index * 120 ms → wave effect
   - SkeletonBone: simple grey rectangle with border-radius
   - Used in: AnnounLoadingSkeletonCard, course loading, profile
   - Why not shimmer package: custom implementation gives full
     control over animation timing and color

   ### 7.3 Design Tokens
   - AppColors: all color constants + BuildContext extension
     (context.colorBackground, context.colorSurface, etc.)
     that reads from Theme for dark/light mode support
   - AppTextStyles: heading1–4, titleSmall, bodyLarge/Medium/Small,
     labelMedium/Small, caption, buttonLarge/Medium
   - AppRadius: small/medium/large/xlarge/xxlarge/circular/
     bottomSheet/infinite — BorderRadius constants
   - AppSpacing: xxs/xs/sm/md/lg/xl/xxl/xxxl constants (double)
     + h4/h6/h8.../w8/w10... SizedBox getters

   ### 7.4 AttachmentTile
   - Shared download widget for both chat attachments and
     announcement attachments
   - AttachmentFileState: idle → downloading (with progress)
     → done → error (with 2 s reset)
   - Image type: opens ImageViewerPage full-screen
   - File type: Dio download to temp dir → OpenFilex.open()
   - Already-downloaded check on initState to skip re-download

   ### 7.5 Filter System
   - FilterItem<T>: label + value generic wrapper
   - FeatureFilterChip: single chip with selected/unselected style
   - FeatureFilterRow<T>: horizontal scrollable row of chips
   - Used in: course details tab switching

   ### 7.6 AnnouncementChangeNotifier
   - ChangeNotifier (not Cubit) — chosen because it needs to
     notify widgets across the tree without BlocProvider scope
   - Fields: deletedId, replaced (updated announcement),
     markedReadId
   - Listeners: CourseDetailsBody, AnnounCubit
   - Why not streams: ChangeNotifier integrates with addListener/
     removeListener lifecycle which maps naturally to
     initState/dispose in StatefulWidgets

## 8. Localization

   - Two supported locales: en (English), ar (Arabic)
   - ARB files: app_en.arb, app_ar.arb → auto-generated
     AppLocalizations class via flutter gen-l10n
   - All user-facing strings go through AppLocalizations.of(context)
   - SettingsCubit.setLocale() changes locale at runtime without
     app restart
   - MaterialApp.locale and supportedLocales wired to SettingsState
   - RTL layout: Flutter handles automatically when locale is Arabic

## 9. Security Considerations

   - JWT tokens stored in flutter_secure_storage (Android:
     EncryptedSharedPreferences with AES-256; iOS: Keychain)
   - AuthInterceptor ensures no request ever goes out without
     a valid token (except login/forgot-password endpoints)
   - 401 handling clears all stored credentials immediately
   - AuthFlowService enforces first-login password change —
     user cannot access the app until password is changed
   - No secrets, API keys, or credentials hardcoded in source

## 10. Limitations & Known Constraints

   | Limitation                          | Impact                        |
   |-------------------------------------|-------------------------------|
   | baseUrl hardcoded to 10.0.2.2:8000  | Must change for production    |
   | No push notifications               | No background alerts          |
   | No offline mode                     | App unusable without internet |
   | Quiz depends on backend AI model    | If model is down, quiz fails  |
   | Firebase partially wired (core only)| FCM not functional yet        |
   | No assignment submission in-app     | Students submit externally    |
   | WebSocket reconnect is basic        | No exponential backoff yet    |

## 11. Future Improvements

   - **Push Notifications**: Firebase Cloud Messaging (FCM) —
     firebase_core and firebase_auth already present, just needs
     FCM token registration and notification handler
   - **Offline Caching**: Hive or Isar for local DB — cache
     announcements, course lists, and recent chat messages
   - **Video Calls**: WebRTC integration for doctor office hours
   - **In-App Assignment Submission**: file upload directly to
     assignment endpoint
   - **Admin Analytics Dashboard**: usage stats, active users,
     announcement reach metrics
   - **Biometric Login**: use local_auth with stored credentials
   - **Image-Based Quiz Questions**: extend quiz model to support
     image attachments in questions
   - **Read Receipts Per-User**: current seen is per-conversation,
     not per-message per-recipient

## 12. Testing Strategy

   ### What Is Tested
   - **Model serialization**: fromJson / toJson for all major
     models (AuthUser, Announcement, ChatMessage, Course, Quiz,
     ProfileUser)
   - **Cubit state transitions**: LoginCubit, SessionCubit,
     SettingsCubit — using bloc_test's emits() matcher
   - **Utility functions**: form validators (auth_validators),
     time formatter (chat_time_formatter), link utils (link_utils)
   - **Core logic**: AppRole permission guards, NetworkException
     parsing

   ### Tools
   - bloc_test: whenListen + emitsInOrder for cubit sequences
   - mocktail: mock AuthRepo, ChatRepo etc. without real network
   - flutter_test: unit and widget test runner

   ### Coverage Gaps (Recommended to Add)
   - All repository implementations (AnnounRepoImpl, ChatRepoImpl…)
   - All remote datasources (with mocked Dio)
   - AnnounCubit, ChatListCubit, PrivateChatCubit, ProfileCubit,
     QuizCubit, CoursesCubit, CourseDetailsCubit
   - Widget tests for critical UI flows (login form, QR scanner)
   - Integration test for the full auth flow

## 13. Package Dependency Rationale

   | Package                  | Purpose                        | Why This / Not Alternative          |
   |--------------------------|--------------------------------|--------------------------------------|
   | flutter_bloc             | State management               | Industry standard, testable, scales  |
   | get_it                   | Dependency injection           | Zero Flutter coupling, fast lookup   |
   | go_router                | Navigation                     | Declarative, deep-link ready         |
   | dio                      | HTTP client                    | Interceptors, multipart, cancel token|
   | flutter_secure_storage   | Token persistence              | OS-level encryption (Keychain/AES)   |
   | shared_preferences       | Non-sensitive prefs            | Simple K/V, sufficient for settings  |
   | record                   | Audio recording                | Cross-platform, .m4a output          |
   | just_audio               | Audio playback                 | Robust, background audio support     |
   | audio_session            | Audio focus management         | Required for proper iOS/Android focus|
   | mobile_scanner           | QR code scanning               | Fast, modern, no Play Services needed|
   | image_picker             | Camera / gallery               | Official Flutter team package        |
   | file_picker              | Document picker                | Supports all file types, cross-plat  |
   | open_filex               | Open downloaded files          | Works on all platforms, no browser   |
   | gal                      | Save images to gallery         | Handles Android 10+ scoped storage   |
   | flutter_linkify          | Clickable links in text        | Simple, integrates with TextSpan     |
   | any_link_preview         | Link preview cards             | Auto-fetches OG metadata             |
   | dartz                    | Either type / FP utilities     | Clean error handling without throws  |
   | equatable                | Value equality for states      | Required by bloc_test assertions     |
   | emoji_picker_flutter     | Emoji picker in chat           | Full Unicode support, customizable   |
   | smooth_page_indicator    | Onboarding dots                | Animated, highly customizable        |
   | google_fonts             | Typography                     | 1000+ fonts, cached automatically    |
   | firebase_core/auth       | Firebase foundation            | Required for future FCM integration  |

════════════════════════════════════════════════════════════
 OUTPUT REQUIREMENTS
════════════════════════════════════════════════════════════

- Format        : GitHub-Flavored Markdown (.md)
- Length        : No artificial limit — cover everything fully
- Code blocks   : Include real Dart code snippets to illustrate
                  every architectural point
- Diagrams      : Use Mermaid or ASCII for flow diagrams and
                  dependency graphs
- Tables        : Use markdown tables for permissions, routes,
                  packages, limitations
- Tone          : Formal, precise, third-person technical English
- Headings      : Strict ## / ### / #### hierarchy
- No fluff      : Every sentence must carry information
- Completeness  : A developer who has never seen this codebase
                  must be able to fully understand AND extend it
                  using only this document

Produce the full documentation now.
Do not truncate any section.
Do not add disclaimers or meta-commentary.
Start directly with: # AI Connect — Technical Documentation
```
