# شرح تفصيلي — Chat · Course · Quiz Features
## AI Connect / ERU Tawasol — Flutter Frontend

---

# جدول المحتويات

1. [Chat Feature — نظرة عامة](#1-chat-feature--نظرة-عامة)
2. [Chat — Data Layer (Models + WebSocket)](#2-chat--data-layer-models--websocket)
3. [ChatCubit — إدارة قائمة المحادثات](#3-chatcubit--إدارة-قائمة-المحادثات)
4. [PrivateChatCubit — أعقد cubit في الكود بالكامل](#4-privatechatcubit--أعقد-cubit-في-الكود-بالكامل)
5. [Chat — Presentation Layer (Views + Widgets)](#5-chat--presentation-layer-views--widgets)
6. [Course Feature — نظرة عامة](#6-course-feature--نظرة-عامة)
7. [Course — Data Layer (Models)](#7-course--data-layer-models)
8. [CoursesCubit + CourseDetailsCubit](#8-coursescubit--coursedetailscubit)
9. [Course — Presentation Layer](#9-course--presentation-layer)
10. [Quiz Feature — نظرة عامة](#10-quiz-feature--نظرة-عامة)
11. [Quiz — Data Layer (Models)](#11-quiz--data-layer-models)
12. [QuizCubit + QuizState](#12-quizcubit--quizstate)
13. [Quiz — Presentation Layer](#13-quiz--presentation-layer)
14. [خريطة التدفق الكاملة للـ Features الثلاثة](#14-خريطة-التدفق-الكاملة)

---

# 1. Chat Feature — نظرة عامة

## الهيكل الكامل

```
features/chat/
├── data/
│   ├── models/
│   │   ├── chat_message.dart        ← نموذج الرسالة الواحدة
│   │   ├── chat_conversation.dart   ← نموذج المحادثة في القائمة
│   │   ├── chat_user.dart           ← نموذج المستخدم
│   │   ├── message_status.dart      ← enum: sending/delivered/seen
│   │   ├── message_type.dart        ← enum: text/voice/file/image
│   │   └── chat_ws_events.dart      ← sealed class hierarchy للأحداث
│   ├── repos/
│   │   └── chat_repo.dart           ← واجهة + implementation
│   └── services/
│       ├── chat_websocket_service.dart  ← singleton WebSocket connection
│       └── attachment_service.dart      ← file picker + upload
├── presentation/
│   ├── manager/
│   │   ├── chat_cubit/              ← إدارة قائمة المحادثات
│   │   └── private_chat_cubit/      ← إدارة المحادثة الواحدة
│   └── view/
│       ├── chat_view.dart           ← entry point
│       ├── private_chat_view.dart   ← entry point للمحادثة
│       └── widgets/
│           ├── chat_list/           ← ChatViewBody, ChatHeader, ChatBody
│           └── private_chat/        ← PrivateChatBody, MessageBubble, ChatInputBar
```

## لماذا Chat معقدة؟

الـ Chat feature هي الأكثر تعقيداً في التطبيق لأنها تجمع:
- **WebSocket real-time** + **REST fallback** في نفس الوقت
- **Optimistic UI**: الرسالة تظهر فوراً قبل تأكيد الـ server
- **FIFO pending queue**: لمطابقة التأكيدات مع الرسائل المؤقتة بالترتيب الصحيح
- **Shared singleton**: نفس WebSocket connection يخدم شاشتين (قائمة + محادثة)
- **Debounced search** في مكانين مختلفين (بحث عن مستخدم جديد server-side، بحث في المحادثة client-side)

---

# 2. Chat — Data Layer (Models + WebSocket)

## 2.1 `ChatMessage` — نموذج الرسالة

```dart
// chat_message.dart
class ChatMessage {
  final String id;           // "temp_1718000000" أثناء الإرسال، رقم حقيقي بعد التأكيد
  final String senderId;     
  final MessageType type;    // text / voice / file / image
  final String? text;        
  final String? fileUrl;     
  final String? fileName;    
  final double? fileSizeMB;  
  final Duration? voiceDuration;
  final DateTime timestamp;
  final MessageStatus status; // sending / delivered / seen
  final bool isFromMe;        // محسوبة في fromJson: senderId == myUserId
  final bool isDeleted;       // الرسالة المحذوفة لا تُخفى، تُعرض كـ "This message was deleted"
  final DateTime? editedAt;   
  final String? replyToId;    // ID الرسالة المُرد عليها
}
```

### `canEdit` و `canDelete` — Business Logic داخل الـ Model

```dart
bool get canEdit =>
    isFromMe &&
    type == MessageType.text &&   // فقط نصوص يمكن تعديلها
    !isDeleted &&
    DateTime.now().difference(timestamp).inMinutes < 15;  // نافذة 15 دقيقة

bool get canDelete =>
    isFromMe &&
    !isDeleted &&
    DateTime.now().difference(timestamp).inMinutes < 15;
```

**لماذا هذا داخل الـ model وليس في الـ cubit أو الـ widget؟**

لأن هذه قواعد بيانات تخص الرسالة نفسها (business rules)، وليس منطق عرض. إذا وضعتها في الـ widget، ستكرر نفس الشرط في كل مكان تستخدم فيه الـ widget. إذا وضعتها في الـ cubit، تكون مخفية عن الـ view. وضعها في الـ model يجعلها accessible من أي طبقة.

### `fromJson` — كيف تُبنى الرسالة من الـ server

```dart
factory ChatMessage.fromJson(Map<String, dynamic> json, {required int myUserId}) {
  final senderId = json['sender_id'] as int;
  final sizeBytes = json['file_size_bytes'] as int?;
  return ChatMessage(
    id: (json['chat_id'] as int).toString(),
    senderId: senderId.toString(),
    type: MessageTypeExt.fromString(json['content_type'] as String? ?? 'text'),
    fileSizeMB: sizeBytes != null ? sizeBytes / (1024 * 1024) : null,  // تحويل bytes → MB
    voiceDuration: voiceSecs != null ? Duration(seconds: voiceSecs) : null,
    isFromMe: senderId == myUserId,   // يُحسب هنا مرة واحدة
    ...
  );
}
```

**ملاحظة مهمة**: `myUserId` يُمرر كـ parameter لـ `fromJson` لأن الـ model لا يعرف من هو المستخدم الحالي. هذه المعلومة تأتي من الـ cubit الذي يحفظها من الـ SecureStorage.

---

## 2.2 `WsEvent` — Sealed Class Hierarchy للأحداث

```dart
// chat_ws_events.dart
sealed class WsEvent {}                              // القاعدة — abstract بالفعل

class WsConnectedEvent extends WsEvent {
  final int userId;
  final List<int> onlineUsers;                       // كل المستخدمين المتصلين حالياً
}

final class WsMessageReceivedEvent extends WsEvent {
  final Map<String, dynamic> data;                   // رسالة واردة من شخص آخر
}

final class WsMessageSentEvent extends WsEvent {
  final Map<String, dynamic> data;                   // تأكيد server بأن رسالتنا وصلت
}

final class WsTypingEvent extends WsEvent {
  final int senderId;
  final bool isTyping;                               // true = بدأ يكتب، false = توقف
}

final class WsSeenEvent extends WsEvent {
  final int receiverId;                              // الشريك قرأ رسائلنا
}

final class WsDeliveredEvent extends WsEvent {
  final int receiverId;                              // الرسائل وصلت لجهاز الشريك
}

final class WsMessageEditedEvent extends WsEvent {
  final int chatId;
  final String newText;
  final String editedAt;
}

final class WsMessageDeletedEvent extends WsEvent {
  final int chatId;
}

final class WsErrorEvent extends WsEvent {
  final String detail;
}
```

### لماذا `sealed class` وليس `abstract class` أو `enum`؟

| الأسلوب | المشكلة |
|---------|---------|
| `enum` | لا يمكنها حمل بيانات مختلفة لكل حالة |
| `abstract class` | الـ Dart compiler لا يُنبهك إذا نسيت حالة في `switch` |
| `sealed class` | الـ compiler يُجبرك على معالجة كل الحالات في الـ `switch` = exhaustive matching |

عندما تكتب:
```dart
switch (event) {
  case WsConnectedEvent e => ...,
  case WsMessageReceivedEvent e => ...,
  // إذا نسيت أي حالة — خطأ في compile time
}
```

هذا يعني أنك لن تنسى أبداً معالجة نوع جديد من الأحداث إذا أضفته لاحقاً.

---

## 2.3 `ChatWebSocketService` — الـ Singleton

```dart
class ChatWebSocketService {
  // Singleton pattern
  static final ChatWebSocketService _instance = ChatWebSocketService._();
  factory ChatWebSocketService() => _instance;
  ChatWebSocketService._();

  WebSocketChannel? _socket;
  int? _connectedUserId;
  
  // broadcast() يسمح لمشتركين متعددين على نفس الـ stream
  final _controller = StreamController<WsEvent>.broadcast();
  Stream<WsEvent> get events => _controller.stream;
  
  bool get isConnected => _socket != null;
}
```

### لماذا singleton؟

لأن المحادثتان (`ChatCubit` لقائمة المحادثات و `PrivateChatCubit` للمحادثة المفتوحة) يجب أن يسمعا على **نفس** WebSocket connection. لو كان كل cubit يفتح connection خاصة به:
- سيكون هناك اتصالان للـ server في نفس الوقت
- الأحداث ستصل على واحدة منهما فقط عشوائياً

### `ensureConnected()` — ليس مجرد connect

```dart
Future<void> ensureConnected(int userId, String token) async {
  // إذا كنا متصلين بنفس المستخدم — لا تعمل شيئاً
  if (_socket != null && _connectedUserId == userId) return;
  
  // إذا كنا متصلين بمستخدم آخر (تبديل حسابات) — أغلق الاتصال القديم
  await disconnect();
  
  // افتح اتصالاً جديداً
  _socket = WebSocketChannel.connect(uri);
  _connectedUserId = userId;
  _socket!.stream.listen(_handleRawEvent, onDone: _onDisconnect, onError: ...);
}
```

### `_handleRawEvent` — Dart 3 Switch Expression للـ Parsing

```dart
void _handleRawEvent(dynamic raw) {
  final json = jsonDecode(raw as String) as Map<String, dynamic>;
  final type = json['type'] as String?;
  
  final event = switch (type) {
    'connected'        => WsConnectedEvent(userId: ..., onlineUsers: ...),
    'message_received' => WsMessageReceivedEvent(json['data']),
    'message_sent'     => WsMessageSentEvent(json['data']),
    'typing'           => WsTypingEvent(senderId: ..., isTyping: ...),
    'seen'             => WsSeenEvent(json['receiver_id']),
    'delivered'        => WsDeliveredEvent(json['receiver_id']),
    'message_edited'   => WsMessageEditedEvent(chatId: ..., newText: ..., editedAt: ...),
    'message_deleted'  => WsMessageDeletedEvent(json['chat_id']),
    'error'            => WsErrorEvent(json['detail']),
    _                  => null,   // أحداث غير معروفة تُتجاهل
  };
  
  if (event != null) _controller.add(event);
}
```

**لماذا switch expression وليس if-else chain؟**

- أوضح بصرياً وأسهل في القراءة
- الـ Dart compiler يُحسّن switch بشكل أفضل من if-else
- يُرجع قيمة مباشرة بدلاً من التعيين المتكرر

### الـ Outgoing Messages — طرق الإرسال

```dart
void sendText(String text, int receiverId, {String? tempId, int? replyToId}) {
  _send({'type': 'send_message', 'receiver_id': receiverId, 'message': text, ...});
}

void sendVoice(String fileUrl, int receiverId, int durationSecs) {
  _send({'type': 'send_voice', 'file_url': fileUrl, 'voice_duration_seconds': durationSecs, ...});
}

void sendFile(String fileUrl, String fileName, int receiverId) {
  _send({'type': 'send_file', 'file_url': fileUrl, 'file_name': fileName, ...});
}

void sendTyping({required bool isTyping, required int receiverId}) {
  _send({'type': 'typing', 'is_typing': isTyping, 'receiver_id': receiverId});
}

void sendSeen(int senderId) {
  _send({'type': 'mark_seen', 'sender_id': senderId});
}

void _send(Map<String, dynamic> data) {
  if (_socket == null) return;   // fail silently إذا لم يكن هناك اتصال
  _socket!.sink.add(jsonEncode(data));
}
```

**لاحظ**: لا يوجد auto-reconnect هنا (على عكس `AnnouncementWsService`). عند قطع الاتصال، يُعين `_socket = null` فقط. الـ `ChatCubit` و `PrivateChatCubit` يتعاملان مع غياب الاتصال بـ fallback إلى REST.

---

# 3. ChatCubit — إدارة قائمة المحادثات

## 3.1 `ChatState`

```dart
// chat_state.dart
sealed class ChatState {}

class ChatInitial extends ChatState {}
class ChatLoading extends ChatState {}
class ChatError extends ChatState { final String message; }

class ChatLoaded extends ChatState {
  final List<ChatConversation> conversations;  // القائمة الكاملة (مرتبة: pinned أولاً، ثم بالتاريخ)
  final List<ChatConversation> filtered;       // ما يُعرض فعلياً (بعد البحث)
  final String query;                          // نص البحث الحالي
  final bool isSearching;                      // هل مربع البحث مفتوح؟
  final List<ChatUser> userSearchResults;      // نتائج البحث عن مستخدمين جدد
  final bool isLoadingUserSearch;              // spinner لبحث المستخدمين
}
```

**لماذا `conversations` و `filtered` منفصلتان؟**

لو استخدمنا قائمة واحدة وفلترناها، ستضيع القائمة الأصلية. نريد:
- الاحتفاظ بـ `conversations` كمصدر الحقيقة الكامل
- `filtered` تُحسب من `conversations` بعد تطبيق الـ search query

## 3.2 `ChatCubit` — المتغيرات المهمة

```dart
class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  final ChatWebSocketService _wsService;
  final SecureStorageService _storage;

  int? _myUserId;                 // يُحمل من SecureStorage في loadConversations()
  int? _openChatPartnerId;        // ID المحادثة المفتوحة حالياً (للـ unread logic)
  String _activeNewUserQuery = '';// آخر query بحث عن مستخدم جديد (للـ stale guard)
  Timer? _searchDebounce;         // debounce timer للبحث عن مستخدم جديد
  StreamSubscription<WsEvent>? _wsSub;
}
```

## 3.3 `loadConversations()` — التحميل الأولي

```dart
Future<void> loadConversations() async {
  emit(ChatLoading());
  
  // 1. احصل على userId من SecureStorage
  final userIdStr = await _storage.getUserId();
  _myUserId = int.tryParse(userIdStr ?? '');
  
  // 2. تأكد من الاتصال بالـ WebSocket
  await _wsService.ensureConnected(_myUserId!, token);
  
  // 3. اجلب المحادثات من الـ API
  final conversations = await _repo.getConversations();
  
  // 4. أزل نفسك من القائمة (بعض الـ APIs ترجع المستخدم في محادثاته مع نفسه)
  final filtered = conversations.where((c) => c.otherUser.id != _myUserId).toList();
  
  emit(ChatLoaded(conversations: filtered, filtered: filtered, ...));
  
  // 5. اشترك في أحداث الـ WebSocket
  _subscribeToWsEvents();
}
```

## 3.4 `_subscribeToWsEvents()` — معالجة الأحداث

```dart
void _subscribeToWsEvents() {
  _wsSub = _wsService.events.listen((event) {
    switch (event) {
      case WsMessageReceivedEvent e:
        // رسالة جديدة واردة — حدّث المحادثة وحرّكها لأعلى القائمة
        _updateConversationWithMessage(e.data, fromMe: false);
        
      case WsMessageSentEvent e:
        // تأكيد بأن رسالتنا وصلت — حدّث المحادثة
        _updateConversationWithMessage(e.data, fromMe: true);
        
      case WsMessageEditedEvent e:
        // الشريك عدّل رسالة — لو كانت آخر رسالة في المحادثة، حدّث النص
        _handleMessageEdited(e);
        
      case WsMessageDeletedEvent e:
        // الشريك حذف رسالة
        _handleMessageDeleted(e);
        
      default:
        break;  // بقية الأحداث (typing, seen, etc.) يعالجها PrivateChatCubit فقط
    }
  });
}
```

## 3.5 `_updateConversationWithMessage()` — تحريك المحادثة لأعلى

```dart
void _updateConversationWithMessage(Map<String, dynamic> data, {required bool fromMe}) {
  final current = state;
  if (current is! ChatLoaded) return;
  
  // ابنِ رسالة موقتة لتحديث الـ preview
  final msg = ChatMessage.fromJson(data, myUserId: _myUserId!);
  final partnerId = fromMe ? msg.receiverId : msg.senderId;
  
  // ابحث عن المحادثة الموجودة
  final idx = current.conversations.indexWhere((c) => c.otherUser.id == partnerId);
  
  ChatConversation updated;
  if (idx >= 0) {
    final existing = current.conversations[idx];
    // زد الـ unread فقط لو المحادثة مش مفتوحة الآن
    final newUnread = (!fromMe && _openChatPartnerId != partnerId)
        ? existing.unreadCount + 1
        : existing.unreadCount;
    updated = existing.copyWith(lastMessage: msg, unreadCount: newUnread);
  } else {
    // محادثة جديدة — أنشئها
    updated = ChatConversation.fromMessage(data, myUserId: _myUserId!);
  }
  
  // أزل المحادثة من موقعها الحالي
  final newList = List<ChatConversation>.from(current.conversations);
  if (idx >= 0) newList.removeAt(idx);
  
  // أضفها في الموضع الصحيح:
  // - لو pinned: في أول الـ pinned، لو مش pinned: بعد آخر pinned
  if (updated.isPinned) {
    newList.insert(0, updated);
  } else {
    final firstUnpinned = newList.indexWhere((c) => !c.isPinned);
    newList.insert(firstUnpinned == -1 ? 0 : firstUnpinned, updated);
  }
  
  emit(current.copyWith(conversations: newList, filtered: _applySearch(newList, current.query)));
}
```

**هذا الكود يضمن**:
- المحادثات المثبتة (pinned) تبقى في الأعلى دائماً
- أحدث محادثة غير مثبتة تظهر مباشرة بعد آخر محادثة مثبتة
- الـ unread badge يزيد فقط إذا كانت المحادثة ليست مفتوحة حالياً

## 3.6 `openChat()` — مسح الـ Unread فوراً

```dart
void openChat(int partnerId) {
  _openChatPartnerId = partnerId;
  
  final current = state;
  if (current is! ChatLoaded) return;
  
  // امسح الـ unread count محلياً بدون API call
  final newList = current.conversations.map((c) {
    if (c.otherUser.id == partnerId) return c.copyWith(unreadCount: 0);
    return c;
  }).toList();
  
  emit(current.copyWith(conversations: newList, filtered: _applySearch(newList, current.query)));
}
```

**لماذا بدون API call؟**

لأن الـ `PrivateChatCubit.loadMessages()` سيرسل `sendSeen()` لوحده، والـ server سيحدث الـ database. أما الـ UI فيحتاج يتحدث فوراً بدون انتظار.

## 3.7 `searchConversations()` — بحث Client-Side

```dart
void searchConversations(String query) {
  final current = state;
  if (current is! ChatLoaded) return;
  
  final trimmed = query.trim().toLowerCase();
  final filtered = trimmed.isEmpty
      ? current.conversations
      : current.conversations
          .where((c) => c.otherUser.name.toLowerCase().contains(trimmed))
          .toList();
  
  emit(current.copyWith(
    query: query,
    isSearching: query.isNotEmpty,
    filtered: filtered,
  ));
}
```

**لاحظ**: البحث في المحادثات الموجودة = client-side (filter محلي فوري). أما البحث عن مستخدمين جدد = server-side (API call مع debounce).

## 3.8 `searchNewUsers()` — Debounce + Stale Guard

```dart
void searchNewUsers(String q) {
  _searchDebounce?.cancel();  // ألغِ الـ timer القديم
  
  if (q.trim().isEmpty) {
    // مسح البحث — أعد الحالة فوراً
    _activeNewUserQuery = '';
    ...
    return;
  }
  
  // انتظر 350ms قبل الـ API call
  _searchDebounce = Timer(const Duration(milliseconds: 350), () {
    _doSearchNewUsers(q);
  });
}

Future<void> _doSearchNewUsers(String q) async {
  _activeNewUserQuery = q;     // سجّل الـ query الحالية
  
  // أرسل API request
  final results = await _repo.searchUsers(q);
  
  // Stale guard: لو المستخدم غيّر البحث أثناء انتظار الـ response — تجاهل
  if (_activeNewUserQuery != q) return;
  
  emit(current.copyWith(userSearchResults: results, isLoadingUserSearch: false));
}
```

**مشكلة بدون stale guard**:
- المستخدم يكتب "Ahmed" → يرسل request
- ثم يكتب "Ali" → يرسل request آخر
- لو جاء رد "Ali" أولاً ثم رد "Ahmed" — ستظهر نتائج "Ahmed" وهو يريد "Ali"!

الـ stale guard يحل هذه المشكلة بمقارنة الـ query الحالية مع الـ query التي أرسل من أجلها الطلب.

## 3.9 `pinConversation()` — Optimistic Update مع Rollback

```dart
Future<void> pinConversation(ChatConversation conversation) async {
  final current = state;
  if (current is! ChatLoaded) return;
  
  // 1. Optimistic: حرّك المحادثة لأول القائمة فوراً
  final pinned = conversation.copyWith(isPinned: true);
  final newList = [pinned, ...current.conversations.where((c) => c != conversation)];
  emit(current.copyWith(conversations: newList, filtered: ...));
  
  // 2. أرسل للـ API
  try {
    await _repo.pinConversation(conversation.otherUser.id);
  } catch (_) {
    // 3. Rollback: إذا فشل الـ API، أعد الحالة الأصلية
    await refresh();
  }
}
```

**لماذا Optimistic Update هنا؟**

عملية الـ pin لا تؤثر على بيانات مهمة (ليست رسالة، ليست تعديل). المستخدم يتوقع أن يرى الاستجابة فوراً. في أسوأ الحالات (فشل الـ API)، تُعاد الحالة لما كانت عليه وهو أمر مقبول.

## 3.10 `syncLastMessage()` — تزامن عند الخروج من المحادثة

```dart
void syncLastMessage(int partnerId, ChatMessage? lastMsg) {
  final current = state;
  if (current is! ChatLoaded || lastMsg == null) return;
  
  final idx = current.conversations.indexWhere((c) => c.otherUser.id == partnerId);
  if (idx < 0) return;
  
  final updated = current.conversations[idx].copyWith(
    lastMessage: lastMsg,
    unreadCount: 0,   // صفّر الـ unread لأن المستخدم قرأها للتو
  );
  
  final newList = List<ChatConversation>.from(current.conversations);
  newList[idx] = updated;
  emit(current.copyWith(conversations: newList, filtered: _applySearch(newList, current.query)));
}
```

يُستدعى هذا عند الـ pop من `PrivateChatView`. يُمرر له آخر رسالة من حالة `PrivateChatCubit` عبر `onLastMessageChanged` callback في `PopScope`.

---

# 4. PrivateChatCubit — أعقد cubit في الكود بالكامل

## 4.1 `PrivateChatState`

```dart
class PrivateChatLoaded extends PrivateChatState {
  final List<ChatMessage> messages;     // كل الرسائل بالترتيب الزمني (الأقدم أولاً)
  final bool isOtherTyping;            // هل الشريك يكتب الآن؟
  final bool isSearching;              // وضع البحث داخل المحادثة
  final String searchQuery;
  final List<String> searchResults;    // IDs الرسائل التي تطابق البحث (مرتبة من الأقدم للأحدث)
  final int searchResultIndex;         // الـ index الحالي في searchResults (0 = الأقدم)
  final String? sendError;             // رسالة خطأ الإرسال
  final ChatMessage? replyingTo;       // الرسالة التي يرد عليها
  
  // الرسائل تُعرض دائماً كاملة — البحث overlay وليس filter
  List<ChatMessage> get displayMessages => messages;
  
  // الـ ID الحالي في نتائج البحث
  String? get currentResultId => searchResults.isEmpty
      ? null
      : searchResults[searchResultIndex];
}
```

## 4.2 الـ FIFO Pending Queue — أهم مفهوم في الـ Chat

### المشكلة التي يحلها

لنقل أن المستخدم أرسل رسالتين نصيتين "مرحبا" ثم "كيف حالك" في ثوانٍ متتالية:

```
حالة القائمة المحلية:
[temp_100: "مرحبا"] → [temp_101: "كيف حالك"]
```

يصل من الـ server تأكيدان:
```
WsMessageSentEvent {chat_id: 500, message: "مرحبا"}  ← أيهما هذا؟
WsMessageSentEvent {chat_id: 501, message: "كيف حالك"}
```

إذا طابقنا بالمحتوى فقط:
- "مرحبا" موجودة في temp_100 → نستبدل temp_100 بـ 500 ✓
- لكن لو كانت رسالتان نصيتان بنفس المحتوى "مرحبا":

```
[temp_100: "مرحبا"] → [temp_101: "مرحبا"]

يصل: chat_id: 500 → نستبدل أي منهما؟
```

هنا يُخطئ الـ matching! الحل = FIFO Queue مقسمة حسب النوع.

### تطبيق الـ FIFO Queue

```dart
class PrivateChatCubit extends Cubit<PrivateChatState> {
  // قائمة انتظار منفصلة لكل نوع رسالة
  final Map<MessageType, List<String>> _pendingByType = {};
  Timer? _pendingRefreshTimer;
}
```

### `_trackPending()` — تسجيل الرسالة المؤقتة

```dart
void _trackPending(String tempId, MessageType type) {
  _pendingByType.putIfAbsent(type, () => []).add(tempId);
  // putIfAbsent: أنشئ القائمة إذا لم تكن موجودة، ثم أضف
}
```

### `_popOldestPending()` — سحب أقدم رسالة لنوع معين

```dart
String? _popOldestPending(MessageType type) {
  final queue = _pendingByType[type];
  if (queue == null || queue.isEmpty) return null;
  return queue.removeAt(0);   // FIFO: أزل من الأمام
}
```

### `_onMessageConfirmed()` — استبدال الـ temp ID بالـ real ID

```dart
void _onMessageConfirmed(Map<String, dynamic> data) {
  final current = state;
  if (current is! PrivateChatLoaded) return;
  
  final realId = (data['chat_id'] as int).toString();
  final type = MessageTypeExt.fromString(data['content_type'] as String? ?? 'text');
  
  // Dedup: لو الرسالة موجودة بالـ real ID بالفعل — تجاهل (إذا وصل WS echo مرتين)
  if (current.messages.any((m) => m.id == realId)) return;
  
  // سحب أقدم temp ID لهذا النوع من القائمة
  final tempId = _popOldestPending(type);
  if (tempId == null) return;  // لا يوجد pending — تجاهل
  
  // استبدل الرسالة المؤقتة بالحقيقية مع الحفاظ على fileUrl وvoiceDuration
  final messages = current.messages.map((m) {
    if (m.id != tempId) return m;
    return ChatMessage.fromJson(data, myUserId: _myUserId)
        .copyWith(
          fileUrl: m.fileUrl,         // الـ fileUrl المحلي (قبل أن يُعيد الـ server URL)
          voiceDuration: m.voiceDuration,  // مدة الصوت المحسوبة محلياً
        );
  }).toList();
  
  emit(_withMessages(current, messages));
}
```

**لماذا نحتفظ بـ `fileUrl` من الرسالة المؤقتة؟**

لأن الـ file يُرفع أولاً، ثم نرسل الـ WS message بالـ URL. عندما يؤكد الـ server، قد لا يُعيد الـ URL نفسه (أو قد يُعيد URL مختلف). الحفاظ على الـ URL الأصلي يمنع اختفاء الملف من الـ UI مؤقتاً.

## 4.3 `sendTextMessage()` — دورة حياة الرسالة النصية

```dart
Future<void> sendTextMessage(String text) async {
  final current = state;
  if (current is! PrivateChatLoaded) return;
  
  // 1. إنشاء رسالة مؤقتة
  final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
  final optimistic = ChatMessage(
    id: tempId,
    type: MessageType.text,
    text: text,
    status: MessageStatus.sending,  // الأيقونة: ساعة رمادية
    isFromMe: true,
    timestamp: DateTime.now(),
    ...
  );
  
  // 2. أضفها للقائمة فوراً (optimistic UI)
  final messages = [...current.messages, optimistic];
  _trackPending(tempId, MessageType.text);  // سجّلها في queue
  emit(_withMessages(current.copyWith(replyingTo: null), messages));
  
  // 3. جدول timer للـ fallback
  _schedulePendingRefresh();
  
  // 4. أرسل عبر WebSocket أو REST
  if (_wsService.isConnected) {
    _wsService.sendText(text, _partnerId!, tempId: tempId, replyToId: replyingToId);
  } else {
    // WebSocket غير متصل — REST fallback
    final sent = await _repo.sendMessage(text, _partnerId!);
    _onMessageConfirmed(sent.toJson());
  }
}
```

## 4.4 `_schedulePendingRefresh()` — الـ Safety Net

```dart
void _schedulePendingRefresh() {
  _pendingRefreshTimer?.cancel();
  _pendingRefreshTimer = Timer(const Duration(seconds: 5), _refreshIfPending);
}

Future<void> _refreshIfPending() async {
  // لو لا تزال هناك رسائل pending بعد 5 ثوانٍ
  final hasPending = _pendingByType.values.any((q) => q.isNotEmpty);
  if (!hasPending) return;
  
  // أعد تحميل الرسائل من الـ API (يُصحح أي temp IDs متبقية)
  await _loadMessages(_partnerId!.toString());
}
```

**سيناريو الـ safety net**:
- المستخدم يرسل رسالة عبر WebSocket
- الـ WS connection ينقطع في نفس اللحظة بعد الإرسال
- لا يصل `WsMessageSentEvent`
- بعد 5 ثوانٍ: يُعاد تحميل الرسائل من الـ REST API
- الرسالة تظهر بـ ID حقيقي

## 4.5 `sendVoiceMessage()` — رسالة الصوت

```dart
Future<void> sendVoiceMessage({
  required String filePath,
  required int durationSeconds,
}) async {
  // 1. إنشاء رسالة مؤقتة بدون URL
  final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
  final optimistic = ChatMessage(
    id: tempId,
    type: MessageType.voice,
    voiceDuration: Duration(seconds: durationSeconds),
    status: MessageStatus.sending,
    isFromMe: true,
    ...
  );
  
  // 2. أضفها فوراً
  _trackPending(tempId, MessageType.voice);
  emit(_withMessages(current, [...current.messages, optimistic]));
  
  // 3. ارفع الملف أولاً (blocking)
  final fileUrl = await _repo.uploadFile(filePath);
  
  // 4. الآن أرسل عبر WS مع الـ URL
  if (_wsService.isConnected) {
    _wsService.sendVoice(fileUrl, _partnerId!, durationSeconds);
  } else {
    final sent = await _repo.sendVoiceMessage(fileUrl, _partnerId!, durationSeconds);
    _onMessageConfirmed(sent.toJson());
  }
}
```

**الفرق بين voice وtext في الـ optimistic UI**:
- text: يُعرض النص فوراً قبل أي upload
- voice: يُعرض شريط الصوت (بمدته) فوراً، لكن لا يمكن تشغيله حتى ينتهي الـ upload

## 4.6 `sendAttachment()` — الملفات والصور

```dart
Future<void> sendAttachment({
  required String filePath,
  required String fileName,
  required MessageType pickedType,
}) async {
  // 1. Optimistic: رسالة بدون URL
  final tempId = 'temp_...';
  _trackPending(tempId, pickedType);
  emit(_withMessages(current, [...current.messages, optimisticMsg]));
  
  // 2. ارفع الملف
  final fileUrl = await _repo.uploadFile(filePath);
  
  // 3. حدّث الـ optimistic message بالـ URL (لعرض الصورة قبل الـ WS echo)
  final updatedMessages = current.messages.map((m) {
    if (m.id == tempId) return m.copyWith(fileUrl: fileUrl);
    return m;
  }).toList();
  emit(_withMessages(current, updatedMessages));
  
  // 4. أرسل عبر WS
  if (_wsService.isConnected) {
    _wsService.sendFile(fileUrl, fileName, _partnerId!);
  } else {
    ...
  }
}
```

**هنا خطوة إضافية غير موجودة في voice**: تحديث الـ temp message بالـ `fileUrl` بعد الـ upload. هذا لأن الصور تُعرض في الـ UI مباشرة — لا نريد انتظار الـ WS echo لعرضها.

## 4.7 `editMessage()` و `deleteMessage()` — Optimistic مع Rollback

```dart
Future<void> editMessage(String messageId, String newText) async {
  final current = state;
  if (current is! PrivateChatLoaded) return;
  
  // 1. Optimistic: حدّث النص فوراً
  final original = current.messages.firstWhere((m) => m.id == messageId);
  final messages = current.messages.map((m) {
    if (m.id != messageId) return m;
    return m.copyWith(text: newText, editedAt: DateTime.now());
  }).toList();
  emit(_withMessages(current, messages));
  
  // 2. أرسل للـ API
  try {
    await _repo.editMessage(messageId, newText);
  } catch (_) {
    // 3. Rollback: أعد النص القديم
    final rollback = current.messages.map((m) {
      if (m.id != messageId) return m;
      return original;
    }).toList();
    emit(_withMessages(current.copyWith(sendError: 'Failed to edit message'), rollback));
  }
}
```

نفس النمط في `deleteMessage()`:
- Optimistic: `isDeleted: true` (يُظهر "This message was deleted")
- على خطأ: يُعيد `isDeleted: false`

## 4.8 `_onTyping()` — مؤشر الكتابة مع Auto-Clear

```dart
Timer? _typingTimer;

void _onTyping(bool isTyping) {
  _typingTimer?.cancel();
  
  if (!isTyping) {
    // توقف عن الكتابة صراحةً
    emit((state as PrivateChatLoaded).copyWith(isOtherTyping: false));
    return;
  }
  
  // بدأ يكتب: أظهر المؤشر
  emit((state as PrivateChatLoaded).copyWith(isOtherTyping: true));
  
  // أخفِه تلقائياً بعد 5 ثوانٍ (لو لم يأتِ "stopped typing" event)
  _typingTimer = Timer(const Duration(seconds: 5), () {
    if (state is PrivateChatLoaded) {
      emit((state as PrivateChatLoaded).copyWith(isOtherTyping: false));
    }
  });
}
```

**لماذا 5 ثوانٍ auto-clear؟**

لأنه لا يمكن الاعتماد على أن الشريك سيرسل "stopped typing" دائماً. إذا أغلق التطبيق أو انقطع اتصاله، لن يُرسل هذا الحدث. بدون auto-clear، سيبقى مؤشر الكتابة للأبد.

## 4.9 `searchMessages()` — البحث داخل المحادثة

```dart
void searchMessages(String query) {
  final current = state;
  if (current is! PrivateChatLoaded) return;
  
  if (query.isEmpty) {
    emit(current.copyWith(isSearching: true, searchQuery: '', searchResults: [], searchResultIndex: 0));
    return;
  }
  
  // ابحث في كل الرسائل (client-side)
  final lower = query.toLowerCase();
  final matches = current.messages
      .where((m) => !m.isDeleted && m.text?.toLowerCase().contains(lower) == true)
      .toList();
  
  // الـ results مرتبة من الأقدم للأحدث (index 0 = الأقدم)
  // نبدأ بآخر نتيجة (الأحدث) = matches.length - 1
  final resultIds = matches.map((m) => m.id).toList();
  final startIndex = resultIds.isNotEmpty ? resultIds.length - 1 : 0;
  
  emit(current.copyWith(
    isSearching: true,
    searchQuery: query,
    searchResults: resultIds,
    searchResultIndex: startIndex,  // نبدأ من الأحدث
  ));
}

void navigateSearchUp() {  // ↑ = رسالة أحدث = index أعلى
  final current = state as PrivateChatLoaded;
  emit(current.copyWith(searchResultIndex: current.searchResultIndex + 1));
}

void navigateSearchDown() {  // ↓ = رسالة أقدم = index أقل
  final current = state as PrivateChatLoaded;
  emit(current.copyWith(searchResultIndex: current.searchResultIndex - 1));
}
```

## 4.10 `_withMessages()` — Helper لإعادة بناء الـ State

```dart
PrivateChatLoaded _withMessages(PrivateChatLoaded base, List<ChatMessage> messages) {
  // إذا كان البحث نشطاً، أعد حساب النتائج بعد تغيير الرسائل
  if (base.isSearching && base.searchQuery.isNotEmpty) {
    final lower = base.searchQuery.toLowerCase();
    final matches = messages
        .where((m) => !m.isDeleted && m.text?.toLowerCase().contains(lower) == true)
        .toList();
    return base.copyWith(
      messages: messages,
      searchResults: matches.map((m) => m.id).toList(),
      searchResultIndex: 0,
    );
  }
  return base.copyWith(messages: messages);
}
```

**لماذا هذا helper مهم؟**

في كل مكان نُعدّل الرسائل (إضافة، تأكيد، تعديل، حذف)، نحتاج إعادة حساب نتائج البحث. بدون هذا الـ helper، كنا سنكرر نفس الـ logic في 6-7 أماكن مختلفة.

---

# 5. Chat — Presentation Layer (Views + Widgets)

## 5.1 `ChatView` — Entry Point

```dart
class ChatView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatCubit(
        getIt<ChatRepo>(),
        getIt<ChatWebSocketService>(),
        getIt<SecureStorageService>(),
      )..loadConversations(),
      child: const ChatViewBody(),
    );
  }
}
```

بسيطة: تنشئ `ChatCubit` وتُطلق `loadConversations()` فوراً.

## 5.2 `ChatViewBody` — الشاشة الرئيسية

```dart
class _ChatViewBodyState extends State<ChatViewBody> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // كل تغيير في الـ search field → searchConversations()
    _searchController.addListener(
      () => context.read<ChatCubit>().searchConversations(_searchController.text),
    );
  }

  Future<void> _openChat(ChatConversation conversation) async {
    final cubit = context.read<ChatCubit>();
    cubit.openChat(conversation.otherUser.id);  // مسح unread فوراً
    
    // Navigator.push (وليس GoRouter) لأننا نحتاج await للـ pop callback
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrivateChatView(
          conversation: conversation,
          onLastMessageChanged: (msg) => cubit.syncLastMessage(conversation.otherUser.id, msg),
        ),
      ),
    );
    
    if (mounted) cubit.closeChat();  // مسح _openChatPartnerId
  }
  
  void _openNewChat() {
    showModalBottomSheet(
      context: context,
      builder: (sheetCtx) => BlocProvider.value(
        value: cubit,    // مشاركة نفس الـ cubit مع الـ bottom sheet
        child: NewChatSheet(onSelectUser: _openChatWithUser),
      ),
    );
  }
}
```

**لماذا `BlocProvider.value` في الـ bottom sheet؟**

الـ `showModalBottomSheet` ينشئ route جديد. الـ BlocProvider الأصلي لا يُرى من هذا الـ route. `BlocProvider.value` يُعيد استخدام نفس الـ cubit (بدون إنشاء instance جديد وبدون إغلاقه).

## 5.3 `PrivateChatView` — PopScope Pattern

```dart
class PrivateChatView extends StatelessWidget {
  final ChatConversation conversation;
  final ValueChanged<ChatMessage?>? onLastMessageChanged;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrivateChatCubit(...)..loadMessages(conversation.otherUser.id),
      
      // Builder لإعطاء context يرى PrivateChatCubit
      child: Builder(
        builder: (ctx) => PopScope(
          // PopScope.onPopInvokedWithResult: يُستدعى عند الخروج (بأي طريقة)
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop || onLastMessageChanged == null) return;
            
            // اقرأ آخر رسالة من الـ cubit قبل الـ pop
            final s = ctx.read<PrivateChatCubit>().state;
            final last = s is PrivateChatLoaded && s.messages.isNotEmpty
                ? s.messages.last
                : null;
            onLastMessageChanged!(last);
          },
          child: Scaffold(
            appBar: ChatAppBar(user: conversation.otherUser),
            body: PrivateChatBody(conversation: conversation),
          ),
        ),
      ),
    );
  }
}
```

**لماذا `Builder` هنا؟**

`BlocProvider` يجعل `PrivateChatCubit` متاحاً لـ children فقط، وليس لـ widget الذي يحتوي الـ `BlocProvider` نفسه. الـ `PopScope` كان في نفس مستوى `BlocProvider`، لذا احتاج `Builder` لإنشاء context داخل شجرة الـ BlocProvider.

## 5.4 `PrivateChatBody` — أكبر widget في الـ Chat

### الـ Scroll Logic

```dart
// في reverse:true ListView، pixel 0 = قاع القائمة
void _onScroll() {
  final shouldShow = _scrollController.position.pixels > 120;
  if (shouldShow != _showScrollToBottom) {
    setState(() => _showScrollToBottom = shouldShow);
  }
}
```

**لماذا reverse:true؟**

قوائم الـ chat تُعرض عكسياً: الأحدث في الأسفل. `ListView` بـ `reverse: true` يجعل الأسفل هو pixel 0، مما يعني:
- لا حاجة لـ `scrollToEnd()` عند إضافة رسالة جديدة — فقط `jumpTo(0)`.
- `pixels > 120` = المستخدم سحب لأعلى (للقديم) أكثر من 120px.

### `_scrollToMessage()` — التمرير للرسالة

```dart
Future<void> _scrollToMessage(String messageId) async {
  // المحاولة 1: لو الرسالة مرئية بالفعل
  var ctx = GlobalObjectKey(messageId).currentContext;
  if (ctx != null) {
    await Scrollable.ensureVisible(ctx, duration: 420ms, alignment: 0.5);
    _triggerHighlight(messageId);
    return;
  }
  
  // المحاولة 2: احسب موضعها التقريبي وانتقل إليه
  final reversed = cubitState.displayMessages.reversed.toList();
  final idx = reversed.indexWhere((m) => m.id == messageId);
  final fraction = idx / reversed.length.toDouble();
  _scrollController.jumpTo(maxExtent * fraction);
  
  // انتظر 80ms لبناء الـ widget ثم اضبط الموضع بدقة
  await Future.delayed(80ms);
  ctx = GlobalObjectKey(messageId).currentContext;
  if (ctx != null) {
    await Scrollable.ensureVisible(ctx, duration: 350ms, alignment: 0.5);
  }
  _triggerHighlight(messageId);
}
```

**`GlobalObjectKey(messageId)`**: كل `MessageBubble` يُعطى `key: GlobalObjectKey(message.id)`. هذا المفتاح يُمكّن من إيجاد الـ widget في الشجرة دون البحث اليدوي.

### `_triggerHighlight()` — وميض الرسالة

```dart
void _triggerHighlight(String messageId) {
  _highlightedId.value = messageId;  // ValueNotifier → يُخبر الـ widget بالوميض
  Future.delayed(1400ms, () {
    if (mounted && _highlightedId.value == messageId) {
      _highlightedId.value = null;  // أزل الـ highlight
    }
  });
}
```

`ValueNotifier` بدلاً من `setState` لأن الـ highlight يؤثر فقط على رسالة واحدة. `setState` سيُعيد بناء كل الـ widget، بينما `ValueNotifier.value =` يُحدث فقط الـ widgets التي تستمع له.

### الـ `BlocConsumer` — listenWhen مُحسّن

```dart
BlocConsumer<PrivateChatCubit, PrivateChatState>(
  listenWhen: (prev, curr) {
    if (curr is! PrivateChatLoaded || prev is! PrivateChatLoaded) return false;
    
    // أحداث يجب الاستجابة لها:
    if (curr.sendError != null && curr.sendError != prev.sendError) return true;
    
    if (curr.isSearching) {
      // في وضع البحث: استجب فقط عند تغيير النتيجة المحددة أو مجيء نتائج جديدة
      if (curr.searchResultIndex != prev.searchResultIndex) return true;
      if (curr.searchResults != prev.searchResults && curr.searchResults.isNotEmpty) return true;
      return false;  // لا تُعيد بناء الـ UI لمجرد وصول رسالة جديدة أثناء البحث
    }
    
    // في الوضع العادي: استجب فقط عند إضافة رسالة جديدة
    return curr.messages.length > prev.messages.length;
  },
  listener: (context, state) {
    if (state is! PrivateChatLoaded) return;
    
    if (state.sendError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.sendError!)));
      return;
    }
    
    if (state.isSearching) {
      // انتقل للرسالة المحددة في البحث
      final id = state.currentResultId;
      if (id != null) _scrollToMessage(id);
      return;
    }
    
    // في الوضع العادي:
    final lastMsg = state.messages.isNotEmpty ? state.messages.last : null;
    if (lastMsg?.isFromMe == true) {
      _jumpToBottom();  // رسالتنا الخاصة: اذهب للأسفل دائماً
      return;
    }
    
    // رسالة واردة: اذهب للأسفل فقط لو كنا قريبين منه
    final isNearBottom = _scrollController.position.pixels < 120;
    if (isNearBottom) _jumpToBottom();
  },
  builder: (context, state) { ... }
)
```

**لماذا `listenWhen` مُعقد هنا؟**

بدونه، كل تغيير في الـ state سيُطلق الـ listener:
- تغيير حالة الـ typing → scroll للأسفل ← خطأ!
- تأكيد رسالة (temp→real) → scroll للأسفل ← مزعج
- تغيير status الرسالة → scroll للأسفل ← خطأ

الـ `listenWhen` يُصفي هذه الحالات ويُطلق الـ listener فقط عند الحاجة الحقيقية.

---

# 6. Course Feature — نظرة عامة

## الهيكل الكامل

```
features/course/
├── data/
│   ├── models/
│   │   ├── course.dart           ← نموذج الكورس (مع accentColor من الـ hash)
│   │   ├── course_content.dart   ← نموذج المحتوى (3 factory constructors)
│   │   ├── course_enums.dart     ← ContentType, CourseRole, ContentFileType
│   │   └── content_attachment.dart ← ملف مرفق بالمحتوى
│   └── repos/
│       └── course_repo.dart
└── presentation/
    ├── manager/
    │   ├── courses_cubit/        ← قائمة الكورسات
    │   └── course_details_cubit/ ← محتوى كورس واحد
    └── view/
        ├── course_view.dart       ← entry point القائمة
        ├── course_details_view.dart ← entry point التفاصيل
        └── widgets/
            ├── home/             ← CourseViewBody, CoursesList, CourseCard
            └── details/          ← CourseBanner, CourseDetailsBody, CourseFileTile
```

---

# 7. Course — Data Layer (Models)

## 7.1 `Course` — الـ Model الأساسي

```dart
class Course {
  final String id;          // = material_id من الـ API
  final String name;
  final String code;        // = id أيضاً (اسم مختلف لنفس الشيء)
  final String doctorName;
  final String description;
  final Color accentColor;  // لون مولّد تلقائياً — لا يأتي من الـ API
  final int studentCount;
  final int contentCount;
  final int duration;
}
```

### `_accentColorFromId()` — اللون التلقائي

```dart
static Color _accentColorFromId(String id) {
  const colors = [
    Color(0xff3D6FFF),  // أزرق
    Color(0xff7C3AED),  // بنفسجي
    Color(0xff059669),  // أخضر
    Color(0xffEA580C),  // برتقالي
    Color(0xff0891B2),  // سماوي
    Color(0xffF59E0B),  // ذهبي
    Color(0xffEF4444),  // أحمر
    Color(0xff10B981),  // أخضر فاتح
  ];
  return colors[id.hashCode.abs() % colors.length];
}
```

**لماذا هذا النمط؟**

- الكورس ليس له لون محدد من الـ API
- لو أعطيناه لوناً عشوائياً في كل مرة: الكورس سيغير لونه عند كل refresh
- `id.hashCode.abs() % colors.length` = نفس الـ id يُعطي دائماً نفس اللون
- اللون ثابت ومتسق، ومختلف بين الكورسات المختلفة

### `initials` — الحروف الأولى

```dart
String get initials {
  final words = name.trim().split(' ');
  if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
  return name.length >= 2
      ? name.substring(0, 2).toUpperCase()
      : name.toUpperCase();
}
```

"Computer Science" → "CS" | "Mathematics" → "MA" | "AI" → "AI"

---

## 7.2 `CourseContent` — أعقد Model في الـ Course Feature

هذا الـ model يمثل محتوى واحد داخل الكورس، وله **3 factory constructors** لأن الـ API يُعيد المحتوى بتنسيقات مختلفة:

```dart
class CourseContent {
  final String id;
  final String title;
  final String body;
  final ContentType type;       // announcement / material / assignment
  final List<ContentAttachment> attachments;
  final bool isFromAdmin;
  final String authorName;
  final DateTime? deadline;
  final Announcement? announcement;  // الـ model الأصلي إذا كان من نظام الإعلانات
  final int? fileIdInt;              // ID الملف للـ Quiz generation
  final String? authorTypeCode;      // 'DR', 'TA', 'ADM' — لتحديد quiz eligibility
}
```

### Factory Constructor 1: `fromAnnouncement()` — من إعلان

```dart
factory CourseContent.fromAnnouncement(Map<String, dynamic> json) {
  final ann = Announcement.fromJson(json);
  
  // ترجمة AnnouncementType → ContentType
  final contentType = switch (ann.type) {
    AnnouncementType.materialFile => ContentType.material,
    AnnouncementType.assignment   => ContentType.assignment,
    _                             => ContentType.announcement,
  };
  
  return CourseContent(
    id: ann.id,
    title: ann.title,
    body: ann.body,
    type: contentType,
    announcement: ann,            // نحتفظ بالـ Announcement الأصلي للعرض
    fileIdInt: contentType == ContentType.material && attachments.isNotEmpty
        ? attachments.first.fileId  // أول ملف = ملف Quiz المحتمل
        : null,
    authorTypeCode: ann.isFromAdmin ? 'ADM' : 'DR',
    ...
  );
}
```

### Factory Constructor 2: `fromAssignment()` — من تكليف

```dart
factory CourseContent.fromAssignment(Map<String, dynamic> json) {
  // التكاليف قد تأتي بـ attachments array أو بـ file واحد مباشرة
  final rawAttachments = json['attachments'] as List<dynamic>?;
  
  final List<ContentAttachment> attachments;
  if (rawAttachments != null && rawAttachments.isNotEmpty) {
    attachments = rawAttachments.map(_attachmentFromFileJson).toList();
  } else {
    // تكليف بدون attachments array — قد يكون له file_path أو link_url
    final filePath = json['file_path'] as String?;
    final linkUrl = json['link_url'] as String?;
    attachments = filePath != null
        ? [ContentAttachment(url: _resolveUrl(filePath), ...)]
        : linkUrl != null
            ? [ContentAttachment(url: linkUrl, sizeLabel: 'URL', ...)]
            : const [];
  }
  
  return CourseContent(
    id: (json['assignment_id'] as int).toString(),
    type: ContentType.assignment,
    body: _assignmentBody(json),   // يجمع description + text_content + deadline
    ...
  );
}
```

### Factory Constructor 3: `fromFile()` — ملف محاضرة مباشر

```dart
factory CourseContent.fromFile(Map<String, dynamic> json) {
  final fileId = json['file_id'] as int;
  return CourseContent(
    id: fileId.toString(),
    type: ContentType.material,
    attachments: [_attachmentFromFileJson(json)],
    fileIdInt: fileId,
    authorTypeCode: json['author_type_code'] as String?,
    ...
  );
}
```

**لماذا 3 factory constructors؟**

لأن الـ backend API له 3 endpoints مختلفة تُعيد بيانات بتنسيقات مختلفة:
1. `/announcements/course/{id}` → array من إعلانات
2. `/assignments/{id}` → array من تكاليف
3. `/materials/{id}` → array من ملفات

كل endpoint له بنية JSON مختلفة، ولكن يجب تحويلها جميعاً لـ `CourseContent` موحد.

### `isQuizEligible` — هل يمكن توليد Quiz لهذا المحتوى؟

```dart
bool get isQuizEligible =>
    type == ContentType.material &&              // فقط مواد (ليس تكاليف أو إعلانات)
    fileIdInt != null &&                         // له ID ملف
    (authorTypeCode == 'DR' || authorTypeCode == 'TA') &&  // أستاذ أو مساعد (ليس إداري)
    attachments.isNotEmpty &&
    (attachments.first.fileType == ContentFileType.pdf ||
     attachments.first.fileType == ContentFileType.doc);   // PDF أو DOC فقط (ليس صورة)
```

هذا الشرط يحدد متى يظهر زر "Generate Quiz". الـ Quiz AI يعمل فقط على ملفات نصية قابلة للقراءة.

### `withAnnouncement()` — تحديث المحتوى من إعلان مُحدَّث

```dart
CourseContent withAnnouncement(Announcement ann) {
  // تحويل مرفقات الإعلان لـ ContentAttachment
  final updatedAttachments = ann.attachments.map((a) => ContentAttachment(
    name: a.name,
    fileType: _contentFileTypeFrom(a.fileType),
    url: a.url.isNotEmpty ? a.url : null,
    fileId: a.fileId,
    ...
  )).toList();
  
  return CourseContent(
    id: id,
    type: type,            // لا يتغير
    announcement: ann,     // الإعلان الجديد
    title: ann.title,      // تحديث العنوان
    body: ann.body,
    attachments: updatedAttachments,
    ...
  );
}
```

يُستخدم عندما يُعدّل الأستاذ إعلاناً — نحدث الـ `CourseContent` المرتبط به بدون إعادة تحميل كل المحتوى.

---

# 8. CoursesCubit + CourseDetailsCubit

## 8.1 `CoursesCubit` — الأبسط في الـ Codebase

```dart
class CoursesCubit extends Cubit<CoursesState> {
  final CourseRepo _repo;
  
  Future<void> loadForStudent() async {
    emit(CoursesLoading());
    try {
      final courses = await _repo.getStudentCourses();
      emit(CoursesLoaded(courses: courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }
  
  Future<void> loadForDoctor() async {
    emit(CoursesLoading());
    try {
      final courses = await _repo.getDoctorCourses();
      emit(CoursesLoaded(courses: courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }
  
  // الـ role يُحدد أي method تُستدعى
  Future<void> loadForRole(CourseRole role) async {
    switch (role) {
      case CourseRole.student: return loadForStudent();
      case CourseRole.doctor:  return loadForDoctor();
    }
  }
  
  Future<void> refresh(CourseRole role) => loadForRole(role);
}
```

**لماذا هو بسيط؟** لأن الكورسات لا تتغير في real-time (لا WebSocket). المستخدم يسحب للتحديث فقط.

## 8.2 `CourseDetailsCubit` — الأقوى

### `filterContent()` — فلترة بدون API

```dart
void filterContent(ContentType? type) {
  final current = state;
  if (current is! CourseDetailsLoaded) return;
  
  emit(current.copyWith(
    activeFilter: type,
    clearFilter: type == null,  // null = "الكل"
  ));
}
```

```dart
// في CourseDetailsState:
List<CourseContent> get filteredContent {
  if (activeFilter == null) return content;   // "الكل"
  return content.where((c) => c.type == activeFilter).toList();
}
```

**لماذا computed getter في الـ state؟**

بدلاً من تخزين قائمتين (`content` و `filteredContent`)، نخزن `content` الكاملة و `activeFilter` فقط. الـ getter `filteredContent` يحسب النتيجة عند الطلب. هذا يُبسط الـ mutations: عند وصول محتوى جديد، نُحدث `content` فقط، والـ filter يُطبق تلقائياً.

### Local Operations — تحديثات فورية بدون API

```dart
// حذف محتوى محلياً (بعد حذفه من الـ API)
void removeContent(String id) {
  final current = state;
  if (current is! CourseDetailsLoaded) return;
  emit(current.copyWith(
    content: current.content.where((c) => c.id != id).toList(),
  ));
}

// تحديث إعلان بعد تعديله
void updateAnnouncementContent(Announcement updated) {
  final current = state;
  if (current is! CourseDetailsLoaded) return;
  emit(current.copyWith(
    content: current.content.map((c) {
      if (c.announcement?.id == updated.id) return c.withAnnouncement(updated);
      return c;
    }).toList(),
  ));
}

// تحديد إعلان كمقروء
void localMarkAnnouncementRead(String id) {
  final current = state;
  if (current is! CourseDetailsLoaded) return;
  emit(current.copyWith(
    content: current.content.map((c) {
      final ann = c.announcement;
      if (ann == null || ann.id != id) return c;
      return c.withAnnouncement(ann.copyWith(isRead: true));
    }).toList(),
  ));
}
```

**لماذا هذه العمليات "محلية"؟**

لأن الـ `CourseDetailsBody` يستمع لـ `AnnouncementChangeNotifier`. عندما يُعدّل المستخدم إعلاناً في شاشة التفاصيل، نُعيد الحالة محلياً بدلاً من إعادة تحميل كل المحتوى.

### `silentRefresh()` — تحديث غير مرئي

```dart
Future<void> silentRefresh(CourseRole role, Course course) async {
  final current = state;
  if (current is! CourseDetailsLoaded) return;
  
  try {
    final content = switch (role) {
      CourseRole.student => await _repo.getAllCourseContent(course.id),
      CourseRole.doctor  => await _repo.getDoctorCourseContent(course.id),
    };
    // لا يُصدر CourseDetailsLoading — المستخدم لا يرى تغييراً في الـ UI
    emit(current.copyWith(content: content));
  } catch (_) {
    // صمت عند الخطأ — المستخدم يبقى يرى البيانات القديمة
  }
}
```

يُستدعى عند وصول حدث WebSocket من `AnnouncementWsService`. الفرق عن `refresh()` العادي: لا يُظهر loading skeleton أثناء التحديث.

---

# 9. Course — Presentation Layer

## 9.1 `CourseDetailsBody` — StatefulWidget يتكامل مع WS وChangeNotifier

```dart
class _CourseDetailsBodyState extends State<CourseDetailsBody> {
  StreamSubscription<int>? _wsSub;
  
  @override
  void initState() {
    super.initState();
    _connectWs();
    getIt<AnnouncementChangeNotifier>().addListener(_onAnnouncementChanged);
  }
  
  void _connectWs() {
    final wsService = getIt<AnnouncementWsService>();
    wsService.ensureConnected();
    _wsSub = wsService.newAnnouncements.listen((_) {
      if (mounted) {
        context.read<CourseDetailsCubit>().silentRefresh(widget.role, widget.course);
      }
    });
  }
  
  void _onAnnouncementChanged() {
    if (!mounted) return;
    final notifier = getIt<AnnouncementChangeNotifier>();
    final cubit = context.read<CourseDetailsCubit>();
    
    if (notifier.deletedId != null) {
      cubit.removeContent(notifier.deletedId!);          // حذف محلي
    } else if (notifier.replaced != null) {
      cubit.updateAnnouncementContent(notifier.replaced!);  // تحديث محلي
    } else if (notifier.markedReadId != null) {
      cubit.localMarkAnnouncementRead(notifier.markedReadId!);  // تحديد كمقروء
    }
  }
  
  @override
  void dispose() {
    _wsSub?.cancel();
    getIt<AnnouncementChangeNotifier>().removeListener(_onAnnouncementChanged);
    super.dispose();
  }
}
```

**اثنان من الـ event sources**:
1. **WebSocket**: حدث جديد وصل → `silentRefresh()` → يُعيد تحميل كل المحتوى من الـ API
2. **AnnouncementChangeNotifier**: تغيير محلي (من نفس الجلسة) → `removeContent()` / `updateAnnouncementContent()` / `localMarkAnnouncementRead()`

**لماذا نحتاج الاثنين؟**

- WS: لتلقي التحديثات من مستخدمين آخرين (أستاذ أضاف ملفاً)
- ChangeNotifier: لتزامن الشاشات داخل التطبيق (إذا عدّل الأستاذ إعلاناً وفتح CourseDetails في نفس الوقت)

## 9.2 `CourseDetailsLoadedScaffold` — قلب شاشة تفاصيل الكورس

```dart
class CourseDetailsLoadedScaffold extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = state.filteredContent;  // يطبق الفلتر تلقائياً
    
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => cubit.refresh(role, course),
        child: CustomScrollView(
          slivers: [
            CourseBanner(course: course),       // SliverAppBar بصورة الكورس
            SliverToBoxAdapter(
              child: FeatureFilterRow<ContentType>(
                items: filterItems,             // [الكل, إعلانات, مواد, تكاليف]
                activeValue: state.activeFilter,
                onChanged: cubit.filterContent,
              ),
            ),
            SliverToBoxAdapter(
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),  // scroll يتحكم فيه CustomScrollView
                shrinkWrap: true,
                itemBuilder: (context, i) {
                  final item = items[i];
                  final isStudent = ...;
                  
                  // اختيار Widget بناءً على نوع المحتوى
                  final Widget card = item.announcement == null
                      ? CourseFileTile(content: item)          // ملف مباشر
                      : AnnounCardContent(                     // إعلان مع خيارات
                          announcement: item.announcement!,
                          onQuizTap: isStudent && item.isQuizEligible
                              ? () => context.push(AppRouter.kQuizView, extra: QuizArgs(...))
                              : null,
                          onReplaced: ...,        // تعديل الإعلان
                          onDeleteConfirmed: ..., // حذف الإعلان
                        );
                  
                  return AnimatedCard(
                    key: ValueKey(item.id),   // ValueKey لمنع إعادة بناء الـ widget بعد الفلترة
                    index: i,                 // للـ stagger animation
                    child: card,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**لماذا `NeverScrollableScrollPhysics` على الـ ListView الداخلي؟**

لأن الـ `CustomScrollView` هو المسؤول عن الـ scroll. لو تركنا الـ ListView يتحكم بنفسه، سيكون هناك scroll داخل scroll ← سيتعطل الـ `CourseBanner` (SliverAppBar) ولن يُطوى عند الـ scroll.

---

# 10. Quiz Feature — نظرة عامة

## الفكرة العامة

الـ Quiz هو AI-powered feature:
1. المستخدم يفتح ملف محاضرة (PDF/DOC) من شاشة تفاصيل الكورس
2. يضغط "Generate Quiz" 
3. الـ backend يُرسل الملف لـ Gemini AI
4. Gemini يولّد أسئلة MCQ
5. المستخدم يُجيب على كل سؤال
6. الـ server يُقيّم كل إجابة ويُعطي explanation

```
features/quiz/
├── data/
│   ├── models/
│   │   ├── quiz_session.dart       ← session_id + questions list
│   │   ├── quiz_question.dart      ← question text + options
│   │   ├── quiz_option.dart        ← A,B,C,D مع [] operator
│   │   ├── quiz_attempt.dart       ← question + selectedAnswer + result
│   │   └── quiz_answer_result.dart ← correct + correctAnswer + explanation
│   └── repos/quiz_repo.dart
└── presentation/
    ├── manager/quiz_cubit/
    │   ├── quiz_cubit.dart         ← generateQuiz → submitAnswer → nextQuestion
    │   └── quiz_state.dart         ← Initial→Generating→Ready→Evaluating→Finished/Error
    └── view/
        ├── quiz_view.dart          ← BlocProvider entry point
        ├── quiz_scaffold.dart      ← state machine UI
        └── widgets/
            ├── quiz_generating_view.dart ← loading animation
            ├── quiz_question_card.dart   ← السؤال + الخيارات
            ├── option_tile.dart          ← خيار واحد (A/B/C/D)
            ├── explanation_card.dart     ← شرح الإجابة الصحيحة
            ├── quiz_result_view.dart     ← النتيجة النهائية
            ├── score_ring.dart           ← دائرة النسبة المئوية
            └── review_tile.dart          ← مراجعة سؤال واحد
```

---

# 11. Quiz — Data Layer (Models)

## 11.1 `QuizSession` — جلسة الـ Quiz

```dart
class QuizSession {
  final String sessionId;         // UUID — يُستخدم في كل API calls لهذه الجلسة
  final int fileId;               // رقم الملف الذي وُلّدت منه الأسئلة
  final List<QuizQuestion> questions;
  
  factory QuizSession.fromJson(Map<String, dynamic> json) => QuizSession(
    sessionId: json['session_id'] as String,
    fileId: json['file_id'] as int,
    questions: (json['questions'] as List)
        .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
        .toList(),
  );
}
```

**لماذا `sessionId` مهم؟**

يربط كل API call بجلسة AI محددة. الـ server يحتاجه لإيجاد السياق عند تقييم كل إجابة (معرفة نص السؤال، الإجابة الصحيحة، الـ explanation المُولّدة من AI).

## 11.2 `QuizOption` — الخيارات الأربعة

```dart
class QuizOption {
  final String a;
  final String b;
  final String c;
  final String d;
  
  // [] operator يسمح بـ option['A'] مباشرة
  String operator [](String key) {
    switch (key.toUpperCase()) {
      case 'A': return a;
      case 'B': return b;
      case 'C': return c;
      case 'D': return d;
      default:  return '';
    }
  }
}
```

**لماذا `[]` operator؟**

في `QuizQuestionCard`:
```dart
...['A', 'B', 'C', 'D'].map(
  (key) => OptionTile(
    optionKey: key,
    text: attempt.question.options[key],  // ← هنا يُستخدم الـ operator
    ...
  ),
),
```

بدل استخدام `options.a`, `options.b`, etc. في كل مكان، يمكننا map على قائمة المفاتيح ونستخدم `options[key]`. هذا يمكّننا من بناء الـ UI بـ loop نظيف.

## 11.3 `QuizAttempt` — حالة سؤال واحد

```dart
class QuizAttempt {
  final QuizQuestion question;
  final String? selectedAnswer;   // null = لم يُجب بعد
  final QuizAnswerResult? result; // null = لم يُقيَّم بعد
  
  bool get isAnswered => selectedAnswer != null;
  
  QuizAttempt copyWith({String? selectedAnswer, QuizAnswerResult? result}) => ...;
}
```

هذا الـ model يمثل حالة كل سؤال عبر دورة حياة الـ Quiz:
- `selectedAnswer == null` → لم يُختار شيء
- `selectedAnswer != null && result == null` → تحت التقييم (QuizEvaluating)
- `selectedAnswer != null && result != null` → تم التقييم ← يظهر `ExplanationCard`

## 11.4 `QuizAnswerResult` — نتيجة تقييم الـ AI

```dart
class QuizAnswerResult {
  final bool correct;             // صحيح أم خاطئ؟
  final String correctAnswer;    // 'A', 'B', 'C', أو 'D'
  final String explanation;      // شرح AI للإجابة الصحيحة
  final String? selectedAnswer;  // الاختيار الذي اختاره المستخدم
}
```

---

# 12. QuizCubit + QuizState

## 12.1 `QuizState` — State Machine

```
QuizInitial
    ↓ generateQuiz()
QuizGenerating
    ↓ (success)
QuizReady (currentIndex: 0)
    ↓ submitAnswer()
QuizEvaluating (carries QuizReady as base)
    ↓ (success)
QuizReady (same index, attempt.result != null)
    ↓ nextQuestion()
QuizReady (currentIndex + 1) ← لو ليس آخر سؤال
    ↓ nextQuestion() على آخر سؤال
QuizFinished
    ↓ retakeQuiz()
QuizGenerating ← يبدأ من جديد
```

وفي أي وقت:
```
QuizGenerating أو QuizReady أو QuizEvaluating
    ↓ (API error)
QuizError
    ↓ retry
QuizGenerating
```

### `QuizReady` — حمولة الـ State الرئيسية

```dart
class QuizReady extends QuizState {
  final String sessionId;
  final List<QuizAttempt> attempts;  // كل الأسئلة
  final int currentIndex;            // السؤال الحالي
  
  QuizAttempt get currentAttempt => attempts[currentIndex];
  bool get isLastQuestion => currentIndex == attempts.length - 1;
  bool get isCurrentAnswered => currentAttempt.isAnswered;
  
  int get totalQuestions => attempts.length;
  int get answeredCount => attempts.where((a) => a.isAnswered).length;
  int get correctCount => attempts.where((a) => a.result?.correct == true).length;
  
  // إنشاء state جديد مع attempt محدّث
  QuizReady withUpdatedAttempt(int index, QuizAttempt updated) {
    final list = List<QuizAttempt>.from(attempts);
    list[index] = updated;
    return QuizReady(sessionId: sessionId, attempts: list, currentIndex: currentIndex);
  }
  
  // إنشاء state جديد مع index مختلف
  QuizReady withIndex(int index) => QuizReady(
    sessionId: sessionId,
    attempts: attempts,
    currentIndex: index,
  );
}
```

**لماذا helper methods في الـ state؟**

لأن الـ `QuizReady` immutable. لتغيير أي شيء، يجب إنشاء instance جديد. الـ helper methods تُبسّط هذا: بدلاً من كتابة الـ constructor الطويل في كل مكان في الـ cubit.

### `QuizEvaluating` — Wrapper حول `QuizReady`

```dart
class QuizEvaluating extends QuizState {
  final QuizReady base;    // الـ state الأصلي أثناء التقييم
  QuizEvaluating(this.base);
}
```

**لماذا نحمل `QuizReady` داخل `QuizEvaluating`؟**

في الـ UI:
```dart
final ready = state is QuizReady
    ? state
    : (state is QuizEvaluating ? state.base : null);
```

هذا يسمح بعرض نفس السؤال أثناء التقييم، فقط مع CircularProgressIndicator فوقه وحجب التفاعل بـ `AbsorbPointer`.

## 12.2 `QuizCubit` — الـ Flow

### `generateQuiz()` — بداية كل شيء

```dart
Future<void> generateQuiz(int fileId) async {
  emit(QuizGenerating());
  try {
    // API call → backend يُرسل الملف لـ Gemini → Gemini يُولّد الأسئلة
    final session = await _repo.generateQuiz(fileId);
    
    // تحويل كل QuizQuestion إلى QuizAttempt (بدون إجابة بعد)
    final attempts = session.questions
        .map((q) => QuizAttempt(question: q))
        .toList();
    
    emit(QuizReady(sessionId: session.sessionId, attempts: attempts));
  } catch (e) {
    emit(QuizError(_friendlyError(e)));
  }
}
```

**لماذا `QuizAttempt` وليس `QuizQuestion` مباشرة؟**

لأن الـ UI يحتاج تتبع حالة كل سؤال (هل أُجيب؟ ما هي الإجابة؟ ما هي النتيجة؟). `QuizAttempt` هو envelope يجمع السؤال مع حالته.

### `submitAnswer()` — التقييم السؤال بسؤال

```dart
Future<void> submitAnswer(String selected) async {
  final current = state;
  if (current is! QuizReady) return;
  if (current.isCurrentAnswered) return;   // منع التغيير بعد الإجابة
  
  // 1. أظهر loading مع حفظ الـ state الأصلي
  emit(QuizEvaluating(current));
  
  try {
    // 2. أرسل للـ API (sessionId + questionId + selected)
    final result = await _repo.evaluateAnswer(
      sessionId: current.sessionId,
      questionId: current.currentAttempt.question.id,
      selected: selected,
    );
    
    // 3. أضف selectedAnswer للـ result (المجيء من الـ API لا يحمله)
    final updatedResult = QuizAnswerResult(
      correct: result.correct,
      correctAnswer: result.correctAnswer,
      explanation: result.explanation,
      selectedAnswer: selected,  // ← نضيفه نحن لأن الـ API لا يُعيده
    );
    
    // 4. حدّث الـ attempt الحالي
    final updatedAttempt = current.currentAttempt.copyWith(
      selectedAnswer: selected,
      result: updatedResult,
    );
    
    // 5. أعد الـ QuizReady مع الـ attempt المحدث
    emit(current.withUpdatedAttempt(current.currentIndex, updatedAttempt));
  } catch (e) {
    emit(QuizError(_friendlyError(e)));
  }
}
```

### `nextQuestion()` — الانتقال للسؤال التالي أو النهاية

```dart
void nextQuestion() {
  final current = state;
  if (current is! QuizReady) return;
  if (!current.isCurrentAnswered) return;   // لا يمكن المضي قدماً بدون إجابة
  
  if (current.isLastQuestion) {
    emit(QuizFinished(current.attempts));   // كل الأسئلة أُجيبت
  } else {
    emit(current.withIndex(current.currentIndex + 1));
  }
}
```

### `_friendlyError()` — ترجمة أخطاء Gemini AI

```dart
String _friendlyError(Object e) {
  final msg = e.toString();
  
  if (msg.contains('rate limit') || msg.contains('quota') || msg.contains('429')) {
    return 'AI rate limit reached. Please wait a minute and try again.';
  }
  if (msg.contains('503') || msg.contains('not running') || msg.contains('504')) {
    return 'AI service is unavailable. Please try again later.';
  }
  if (msg.contains('session') || msg.contains('404')) {
    return 'Quiz session expired. Please generate a new quiz.';
  }
  // لو الـ server أعاد رسالة وصفية مباشرة — أظهرها
  if (msg.isNotEmpty && !msg.contains('Exception') && !msg.contains('Error')) {
    return msg;
  }
  
  return 'Could not generate quiz. Please try again.';
}
```

**لماذا هذا مهم؟**

Gemini AI free tier له حدود صارمة. المستخدم سيصطدم بـ 429 كثيراً. رسالة "429" لا تعني شيئاً للمستخدم، أما "AI rate limit reached. Please wait a minute" فمفيدة.

---

# 13. Quiz — Presentation Layer

## 13.1 `QuizView` — Entry Point

```dart
class QuizView extends StatelessWidget {
  final QuizArgs args;   // fileId + lectureTitle

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizCubit(getIt<QuizRepo>())..generateQuiz(args.fileId),
      child: QuizScaffold(args: args),
    );
  }
}
```

`QuizArgs` يُمرر عبر GoRouter extra:
```dart
// في CourseDetailsLoadedScaffold:
context.push(AppRouter.kQuizView, extra: QuizArgs(
  fileId: item.fileIdInt!,
  lectureTitle: item.title,
));
```

## 13.2 `QuizScaffold` — UI State Machine

```dart
class QuizScaffold extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Quiz'),                    // العنوان الثابت
            Text(args.lectureTitle),         // اسم المحاضرة (مقتطع إذا طال)
          ],
        ),
      ),
      body: BlocBuilder<QuizCubit, QuizState>(
        builder: (context, state) {
          // حالات بسيطة مباشرة
          if (state is QuizGenerating) return const QuizGeneratingView();
          if (state is QuizError) return QuizErrorView(
            message: state.message,
            onRetry: () => context.read<QuizCubit>().retakeQuiz(args.fileId),
          );
          if (state is QuizFinished) return QuizResultView(
            attempts: state.attempts,
            onRetake: () => context.read<QuizCubit>().retakeQuiz(args.fileId),
            onExit: () => Navigator.of(context).pop(),
          );
          
          // حالة السؤال (QuizReady أو QuizEvaluating)
          final ready = state is QuizReady
              ? state
              : (state is QuizEvaluating ? state.base : null);
          if (ready == null) return const QuizGeneratingView();
          
          final isEvaluating = state is QuizEvaluating;
          
          return AbsorbPointer(
            absorbing: isEvaluating,     // حجب كل التفاعل أثناء التقييم
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: QuizQuestionCard(
                    attempt: ready.currentAttempt,
                    questionNumber: ready.currentIndex + 1,
                    totalQuestions: ready.totalQuestions,
                    onOptionSelected: (key) => context.read<QuizCubit>().submitAnswer(key),
                    onNext: () => context.read<QuizCubit>().nextQuestion(),
                  ),
                ),
                if (isEvaluating)
                  const Center(child: CircularProgressIndicator()),  // overlay فوق السؤال
              ],
            ),
          );
        },
      ),
    );
  }
}
```

**`AbsorbPointer` + Stack بدلاً من تعطيل كل button منفرداً**:

بدلاً من تمرير `isEvaluating` لكل `OptionTile` و `ElevatedButton` وتعطيلها، `AbsorbPointer(absorbing: true)` يحجب كل تفاعل مع الـ subtree بالكامل. أبسط وأكثر موثوقية.

## 13.3 `QuizQuestionCard` — عرض السؤال

```dart
class QuizQuestionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final result = attempt.result;
    final isAnswered = attempt.isAnswered;
    final isLast = questionNumber == totalQuestions;

    return Column(
      children: [
        // شريط التقدم
        LinearProgressIndicator(
          value: (questionNumber - 1) / totalQuestions,  // السؤال 1 = 0%, السؤال 10 = 90%
          color: AppColors.accent,
          minHeight: 6,
        ),
        
        // نص السؤال
        Container(
          decoration: BoxDecoration(color: colorSurface, boxShadow: AppShadows.card),
          child: Text(attempt.question.question),
        ),
        
        // الخيارات A B C D
        ...['A', 'B', 'C', 'D'].map(
          (key) => OptionTile(
            optionKey: key,
            text: attempt.question.options[key],  // [] operator
            isSelected: attempt.selectedAnswer == key,
            isAnswered: isAnswered,
            result: result,
            onTap: isAnswered ? null : () => onOptionSelected(key),  // تعطيل بعد الإجابة
          ),
        ),
        
        // الـ Explanation (تظهر بعد الإجابة)
        if (isAnswered && result != null)
          ExplanationCard(result: result),
        
        // الزر: "Next Question" أو "View Results"
        if (isAnswered)
          FilledButton(
            onPressed: onNext,
            child: Text(isLast ? 'View Results' : 'Next Question'),
          ),
      ],
    );
  }
}
```

## 13.4 `QuizResultView` — النتيجة النهائية

```dart
class QuizResultView extends StatelessWidget {
  int get _correct => attempts.where((a) => a.result?.correct == true).length;
  int get _total => attempts.length;
  double get _pct => _total == 0 ? 0 : _correct / _total;

  @override
  Widget build(BuildContext context) {
    final pctInt = (_pct * 100).round();
    
    // لون يتغير بناءً على الدرجة
    final Color scoreColor = _pct >= 0.8
        ? AppColors.success   // أخضر: 80%+
        : _pct >= 0.5
            ? AppColors.warning  // أصفر: 50-79%
            : AppColors.error;   // أحمر: أقل من 50%

    return ListView(
      children: [
        // بطاقة النتيجة
        Container(
          child: Column(
            children: [
              Text('Quiz Complete'),
              ScoreRing(percent: _pct, color: scoreColor),  // دائرة متحركة
              Text('$_correct / $_total'),
              Text(pctInt >= 80 ? 'Excellent!' : pctInt >= 60 ? 'Good Effort' : 'Keep Studying'),
              
              // زران: Exit + Retake
              Row(
                children: [
                  OutlinedButton(onPressed: onExit, child: Text('Exit')),
                  FilledButton(onPressed: onRetake, child: Text('Retake Quiz')),
                ],
              ),
            ],
          ),
        ),
        
        // مراجعة كل سؤال
        Text('Review Answers'),
        ...attempts.asMap().entries.map((e) => ReviewTile(
          number: e.key + 1,
          attempt: e.value,
        )),
      ],
    );
  }
}
```

**`retakeQuiz` = `generateQuiz(fileId)` من جديد**:

لا يُعيد استخدام نفس الـ sessionId. الـ backend يُولّد مجموعة أسئلة جديدة من Gemini. هذا يضمن أن الـ retake ليس مجرد نفس الأسئلة بنفس الترتيب.

---

# 14. خريطة التدفق الكاملة

## Chat Flow

```
HomeView
    ↓ BNB tab: Chat
ChatView (creates ChatCubit → loadConversations())
    ↓ WS connected, conversations loaded
ChatViewBody
    ├── ChatHeader (search bar)
    ├── ChatBody (قائمة المحادثات)
    │   └── ConversationTile
    │       ├── tap → _openChat()
    │       └── long press → ConversationActionsSheet (pin/unpin)
    ├── ChatNewFab → NewChatSheet → _openChatWithUser()
    └── search → searchConversations() [client-side filter]
                 searchNewUsers() [debounced API call]
    
_openChat() → openChat(id) [مسح unread] → Navigator.push(PrivateChatView)
    ↓
PrivateChatView (creates PrivateChatCubit → loadMessages())
    ├── ChatAppBar (اسم + صورة الشريك)
    └── PrivateChatBody
        ├── ChatSearchBar [إذا isSearching]
        ├── ChatMessageList (reverse ListView)
        │   └── MessageBubble (text/voice/file/image/deleted)
        │       ├── tap على reply → setReplyTo()
        │       └── long press → EditDeleteSheet
        ├── ScrollToBottomButton
        └── ChatInputBar [إذا !isSearching]
            ├── TextField → send text
            ├── VoiceRecorder → send voice
            └── AttachmentPicker → send file/image/camera
    
على الـ pop → PopScope → onLastMessageChanged(lastMsg) → syncLastMessage()
```

## Course Flow

```
HomeView
    ↓ BNB tab: Courses
CourseView (creates CoursesCubit → loadForRole(role))
    ↓
CourseViewBody
    ├── CoursesAppBar
    └── CoursesList → CourseCard
        ↓ tap
CourseDetailsView (creates CourseDetailsCubit → loadForRole(role, course))
    ↓
CourseDetailsBody [StatefulWidget]
    ├── يتصل بـ AnnouncementWsService.newAnnouncements → silentRefresh()
    ├── يستمع لـ AnnouncementChangeNotifier → remove/update/markRead محلياً
    └── BlocBuilder → CourseDetailsLoadedScaffold
        ├── CourseBanner (SliverAppBar)
        ├── FeatureFilterRow [الكل / إعلانات / مواد / تكاليف]
        └── ListView.builder
            ├── CourseFileTile (ملف مباشر)
            │   └── زر "Generate Quiz" [إذا isQuizEligible]
            └── AnnounCardContent (إعلان)
                ├── onQuizTap → GoRouter.push(QuizView)
                ├── onReplaced → updateAnnouncementContent()
                └── onDeleteConfirmed → repo.delete() + removeContent()
```

## Quiz Flow

```
CourseDetailsLoadedScaffold
    ↓ tap "Generate Quiz"
    GoRouter.push(QuizView, extra: QuizArgs(fileId, lectureTitle))
    
QuizView (creates QuizCubit → generateQuiz(fileId))
    ↓ QuizGenerating → API → Gemini AI
    QuizReady (attempts list, currentIndex: 0)
    ↓
QuizScaffold → QuizQuestionCard
    ↓ tap خيار
    submitAnswer(key) → QuizEvaluating
    ↓ API تقييم → QuizAnswerResult
    QuizReady (attempt.result != null)
    ← تظهر ExplanationCard
    ↓ tap "Next Question"
    QuizReady (currentIndex + 1)
    ... [تكرار لكل سؤال]
    ↓ tap "View Results" على آخر سؤال
    QuizFinished
    ↓
QuizResultView
    ├── ScoreRing (نسبة الإجابات الصحيحة)
    ├── ReviewTile × n (مراجعة كل سؤال)
    ├── "Retake Quiz" → generateQuiz() من جديد [أسئلة جديدة]
    └── "Exit" → Navigator.pop()
```

---

## ملخص المقارنات والأنماط المستخدمة

| المشكلة | النمط المستخدم | البديل المرفوض |
|---------|----------------|----------------|
| WS connection مشترك بين cubitين | Singleton service | كل cubit له connection |
| تطابق تأكيدات الـ server مع الرسائل المؤقتة | FIFO Queue مقسمة بالنوع | Match by content (يُخطئ مع رسائل متشابهة) |
| UI يستجيب فوراً لأفعال المستخدم | Optimistic UI + Rollback | انتظار الـ API |
| WS انقطع بعد الإرسال | 5s refresh timer | إعادة الإرسال التلقائية |
| بحث عن مستخدمين جدد | 350ms debounce + stale guard | API call لكل حرف |
| بحث في قائمة المحادثات | Client-side filter | API call |
| ألوان الكورسات | `id.hashCode % colors.length` | لون عشوائي / ثابت واحد |
| محتوى كورس من 3 مصادر مختلفة | 3 factory constructors | 3 models مختلفة |
| تحديث قائمة الكورس بعد تعديل إعلان | AnnouncementChangeNotifier | إعادة تحميل كامل |
| تعطيل تفاعل أثناء تقييم الإجابة | AbsorbPointer | تعطيل كل button منفرداً |
| أسئلة Quiz بخيارات A-D | `[]` operator على QuizOption | if-else chain |
| أخطاء Gemini AI | `_friendlyError()` mapping | إظهار رسالة الـ server خاماً |

---

*هذا الملف يُغطي Chat و Course و Quiz بنفس مستوى التفصيل الموجود في الملفين السابقين لـ Splash/Onboarding/Home و Auth/Announcement/Profile.*
