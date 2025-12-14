import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

/// Service to initialize Firebase Firestore structure
/// Use ONLY during first setup
class FirebaseInitService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Random _random = Random();

  /// Initialize entire Firebase structure with test data
  Future<void> initializeFirebaseStructure() async {
    try {
      // 1. Create test user if necessary
      final userId = await _createTestUser();

      // 2. Create test colocation
      final colocationId = await _createTestColocation(userId);

      // 3. Create test tasks
      await _createTestTasks(colocationId, userId);

      // 4. Create test expenses
      await _createTestExpenses(colocationId, userId);

      // 5. Create test settlements
      await _createTestSettlements(colocationId, userId);

      // 6. Create test documents
      await _createTestDocuments(colocationId, userId);

      // 7. Create test messages
      await _createTestMessages(colocationId, userId);

      // 8. Create test events
      await _createTestEvents(colocationId, userId);

      // 9. Create test shopping list
      await _createTestShoppingList(colocationId, userId);

      // 10. Create test notifications
      await _createTestNotifications(userId, colocationId);
    } catch (e) {
      rethrow;
    }
  }

  /// Create a test user
  Future<String> _createTestUser() async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      await _firestore.collection('users').doc(currentUser.uid).set({
        'userId': currentUser.uid,
        'email': currentUser.email ?? 'test@colocapp.com',
        'displayName': currentUser.displayName ?? 'Test User',
        'photoURL': currentUser.photoURL,
        'phoneNumber': null,
        'createdAt': FieldValue.serverTimestamp(),
        'currentColocationId': null,
        'notifications': {
          'tasks': true,
          'expenses': true,
          'messages': true,
          'events': true,
        },
        'preferences': {
          'theme': 'light',
          'language': 'en',
        },
      }, SetOptions(merge: true));
      return currentUser.uid;
    }
    throw Exception('No authenticated user');
  }

  /// Create a test colocation
  Future<String> _createTestColocation(String adminId) async {
    final colocationRef = _firestore.collection('colocations').doc();
    final colocationId = colocationRef.id;

    await colocationRef.set({
      'colocationId': colocationId,
      'name': 'Test Colocation',
      'address': '123 Main Street',
      'inviteCode': _generateInviteCode(),
      'createdAt': FieldValue.serverTimestamp(),
      'adminId': adminId,
      'members': [adminId],
      'memberDetails': {
        adminId: {
          'role': 'admin',
          'joinedAt': FieldValue.serverTimestamp(),
          'nickname': 'Admin',
        },
      },
      'rules': {
        'taskRotation': 'weekly',
        'expenseApproval': true,
        'rentAmount': 600.00,
        'rentDueDay': 1,
      },
      'settings': {
        'currency': 'USD',
        'timezone': 'America/New_York',
      },
    });

    // Update user with colocation ID
    await _firestore.collection('users').doc(adminId).update({
      'currentColocationId': colocationId,
    });

    return colocationId;
  }

  /// Create test tasks
  Future<void> _createTestTasks(String colocationId, String userId) async {
    final tasks = [
      {
        'title': 'Take out trash',
        'description': 'Put bags outside before 8am',
        'category': 'cleaning',
        'priority': 'high',
        'dueDate': DateTime.now().add(const Duration(days: 1)),
        'isRecurring': true,
        'recurringPattern': 'weekly',
        'recurringDays': [1, 4],
        'points': 5,
      },
      {
        'title': 'Wash dishes',
        'description': 'Clean all dishes from the day',
        'category': 'cleaning',
        'priority': 'medium',
        'dueDate': DateTime.now().add(const Duration(hours: 6)),
        'isRecurring': true,
        'recurringPattern': 'daily',
        'points': 3,
      },
      {
        'title': 'Grocery shopping',
        'description': 'Buy basic products for the week',
        'category': 'shopping',
        'priority': 'high',
        'dueDate': DateTime.now().add(const Duration(days: 2)),
        'isRecurring': false,
        'points': 10,
      },
      {
        'title': 'Clean living room',
        'description': 'Vacuum and tidy up',
        'category': 'cleaning',
        'priority': 'medium',
        'dueDate': DateTime.now().add(const Duration(days: 3)),
        'isRecurring': true,
        'recurringPattern': 'weekly',
        'points': 7,
      },
    ];

    for (var task in tasks) {
      await _firestore.collection('tasks').add({
        'colocationId': colocationId,
        'title': task['title'],
        'description': task['description'],
        'category': task['category'],
        'assignedTo': userId,
        'assignedBy': userId,
        'status': 'pending',
        'priority': task['priority'],
        'dueDate': Timestamp.fromDate(task['dueDate'] as DateTime),
        'createdAt': FieldValue.serverTimestamp(),
        'completedAt': null,
        'isRecurring': task['isRecurring'],
        'recurringPattern': task['recurringPattern'],
        'recurringDays': task['recurringDays'] ?? [],
        'points': task['points'],
      });
    }
  }

  /// Create test expenses
  Future<void> _createTestExpenses(String colocationId, String userId) async {
    final expenses = [
      {
        'title': 'Groceries',
        'description': 'Weekly groceries',
        'amount': 120.50,
        'category': 'groceries',
      },
      {
        'title': 'Electricity Bill',
        'description': 'Monthly electricity',
        'amount': 85.00,
        'category': 'utilities',
      },
      {
        'title': 'Internet',
        'description': 'Monthly subscription',
        'amount': 50.00,
        'category': 'internet',
      },
      {
        'title': 'Cleaning supplies',
        'description': 'Detergent, sponges, etc.',
        'amount': 35.75,
        'category': 'cleaning',
      },
    ];

    for (var expense in expenses) {
      await _firestore.collection('expenses').add({
        'colocationId': colocationId,
        'title': expense['title'],
        'description': expense['description'],
        'amount': expense['amount'],
        'currency': 'USD',
        'category': expense['category'],
        'paidBy': userId,
        'paidAt': FieldValue.serverTimestamp(),
        'splitType': 'equal',
        'participants': [userId],
        'shares': {
          userId: expense['amount'],
        },
        'status': 'approved',
        'approvedBy': userId,
        'receiptURL': null,
        'tags': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Create test settlements
  Future<void> _createTestSettlements(
      String colocationId, String userId) async {
    await _firestore.collection('settlements').add({
      'colocationId': colocationId,
      'fromUserId': userId,
      'toUserId': userId,
      'amount': 40.17,
      'currency': 'USD',
      'relatedExpenses': [],
      'status': 'pending',
      'dueDate':
          Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
      'paidAt': null,
      'paymentMethod': null,
      'notes': 'Share of groceries',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Create test documents
  Future<void> _createTestDocuments(String colocationId, String userId) async {
    final documents = [
      {
        'title': 'Lease Agreement',
        'description': 'Signed on 01/01/2025',
        'category': 'contract',
      },
      {
        'title': 'Electricity Bill October',
        'description': 'October 2025 electricity',
        'category': 'bill',
      },
    ];

    for (var doc in documents) {
      await _firestore.collection('documents').add({
        'colocationId': colocationId,
        'title': doc['title'],
        'description': doc['description'],
        'category': doc['category'],
        'fileURL': null,
        'fileName': 'document.pdf',
        'fileSize': 0,
        'mimeType': 'application/pdf',
        'uploadedBy': userId,
        'uploadedAt': FieldValue.serverTimestamp(),
        'tags': [],
        'expiryDate': null,
        'isArchived': false,
      });
    }
  }

  /// Create test messages
  Future<void> _createTestMessages(String colocationId, String userId) async {
    final messages = [
      'Hello everyone! 👋',
      'Don\'t forget to take out the trash tomorrow',
      'Anyone want bread? I\'m going to the bakery',
      'Meeting tonight at 8pm to discuss groceries',
    ];

    for (var content in messages) {
      await _firestore.collection('messages').add({
        'colocationId': colocationId,
        'senderId': userId,
        'senderName': 'Admin',
        'content': content,
        'type': 'text',
        'attachments': [],
        'replyTo': null,
        'reactions': {},
        'isEdited': false,
        'isDeleted': false,
        'readBy': [userId],
        'sentAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Create test events
  Future<void> _createTestEvents(String colocationId, String userId) async {
    final events = [
      {
        'title': 'Monthly Meeting',
        'description': 'Review expenses',
        'type': 'meeting',
        'startDate': DateTime.now().add(const Duration(days: 7)),
        'endDate': DateTime.now().add(const Duration(days: 7, hours: 1)),
      },
      {
        'title': 'Rent Payment',
        'description': 'Deadline to pay rent',
        'type': 'payment_due',
        'startDate': DateTime(DateTime.now().year, DateTime.now().month + 1, 1),
        'endDate': DateTime(DateTime.now().year, DateTime.now().month + 1, 1),
      },
    ];

    for (var event in events) {
      await _firestore.collection('events').add({
        'colocationId': colocationId,
        'title': event['title'],
        'description': event['description'],
        'type': event['type'],
        'startDate': Timestamp.fromDate(event['startDate'] as DateTime),
        'endDate': Timestamp.fromDate(event['endDate'] as DateTime),
        'location': 'Colocation',
        'createdBy': userId,
        'participants': [userId],
        'reminders': [],
        'isRecurring': false,
        'recurringPattern': null,
        'color': '#FF5722',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Create test shopping list
  Future<void> _createTestShoppingList(
      String colocationId, String userId) async {
    final items = [
      {
        'name': 'Milk',
        'quantity': 2,
        'unit': 'L',
        'category': 'dairy',
        'price': 4.50
      },
      {
        'name': 'Bread',
        'quantity': 3,
        'unit': 'pieces',
        'category': 'other',
        'price': 1.50
      },
      {
        'name': 'Tomatoes',
        'quantity': 1,
        'unit': 'kg',
        'category': 'vegetables',
        'price': 3.00
      },
      {
        'name': 'Chicken',
        'quantity': 1,
        'unit': 'kg',
        'category': 'meat',
        'price': 12.00
      },
      {
        'name': 'Rice',
        'quantity': 2,
        'unit': 'kg',
        'category': 'other',
        'price': 6.00
      },
    ];

    for (var item in items) {
      await _firestore.collection('shopping_list').add({
        'colocationId': colocationId,
        'name': item['name'],
        'quantity': item['quantity'],
        'unit': item['unit'],
        'category': item['category'],
        'estimatedPrice': item['price'],
        'addedBy': userId,
        'isPurchased': false,
        'purchasedBy': null,
        'purchasedAt': null,
        'notes': null,
        'priority': 'medium',
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Create test notifications
  Future<void> _createTestNotifications(
      String userId, String colocationId) async {
    final notifications = [
      {
        'type': 'task_assigned',
        'title': 'New task',
        'body': 'You have been assigned to: Take out trash',
      },
      {
        'type': 'expense_added',
        'title': 'New expense',
        'body': 'Admin added: Groceries (120.50 USD)',
      },
    ];

    for (var notif in notifications) {
      await _firestore.collection('notifications').add({
        'userId': userId,
        'colocationId': colocationId,
        'type': notif['type'],
        'title': notif['title'],
        'body': notif['body'],
        'data': {},
        'isRead': false,
        'sentAt': FieldValue.serverTimestamp(),
        'readAt': null,
      });
    }
  }

  /// Generate a random invitation code
  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(8, (index) => chars[_random.nextInt(chars.length)])
        .join();
  }
}
