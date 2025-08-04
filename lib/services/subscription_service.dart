import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscriptionService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseDatabase _database = FirebaseDatabase.instance;

  /// Check and update subscription expiration status when user logs in
  static Future<void> checkAndUpdateSubscriptionExpiration() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Get user data from Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return;

      final userData = userDoc.data() as Map<String, dynamic>;
      final subscriptionEnd = userData['subscriptionEnd'];
      final subscriptionStatus = userData['subscriptionStatus'];
      final rfidCardId = userData['rfidCardId'];

      // If no subscription end date or status is not active, return
      if (subscriptionEnd == null || subscriptionStatus != 'active') return;

      // Parse the subscription end date
      final endDate = DateTime.tryParse(subscriptionEnd);
      if (endDate == null) return;

      // Get today's date (start of day for comparison)
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final endDateStart = DateTime(endDate.year, endDate.month, endDate.day);

      // Check if subscription has expired (end date is today or in the past)
      if (endDateStart.isBefore(todayStart) ||
          endDateStart.isAtSameMomentAs(todayStart)) {
        await _expireSubscription(user.uid, rfidCardId);
      }
    } catch (e) {
      print('Error checking subscription expiration: $e');
    }
  }

  /// Expire the subscription in both Firestore and Realtime Database
  static Future<void> _expireSubscription(
      String userId, String rfidCardId) async {
    try {
      // Update subscription status in Firestore
      await _firestore.collection('users').doc(userId).update({
        'subscriptionStatus': 'expired',
      });

      // Set RFID card status to 0 in Realtime Database
      if (rfidCardId.isNotEmpty) {
        await _database.ref('/$rfidCardId').set(0);
      }

      print('Subscription expired for user: $userId');
    } catch (e) {
      print('Error expiring subscription: $e');
    }
  }

  /// Check if user's subscription is expired
  static Future<bool> isSubscriptionExpired(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return true;

      final userData = userDoc.data() as Map<String, dynamic>;
      final subscriptionStatus = userData['subscriptionStatus'];
      final subscriptionEnd = userData['subscriptionEnd'];

      // If status is already expired, return true
      if (subscriptionStatus == 'expired') return true;

      // If no end date, consider as expired
      if (subscriptionEnd == null) return true;

      // Parse and check the end date
      final endDate = DateTime.tryParse(subscriptionEnd);
      if (endDate == null) return true;

      return DateTime.now().isAfter(endDate);
    } catch (e) {
      print('Error checking if subscription is expired: $e');
      return true; // Assume expired on error
    }
  }

  /// Manually check and update all expired subscriptions
  static Future<void> checkAllExpiredSubscriptions() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();

      for (final doc in usersSnapshot.docs) {
        final userData = doc.data();
        final subscriptionStatus = userData['subscriptionStatus'];
        final subscriptionEnd = userData['subscriptionEnd'];
        final rfidCardId = userData['rfidCardId'];

        // Only check active subscriptions
        if (subscriptionStatus != 'active' || subscriptionEnd == null) continue;

        final endDate = DateTime.tryParse(subscriptionEnd);
        if (endDate == null) continue;

        // Check if subscription has expired
        if (DateTime.now().isAfter(endDate)) {
          await _expireSubscription(doc.id, rfidCardId);
        }
      }
    } catch (e) {
      print('Error checking all expired subscriptions: $e');
    }
  }

  /// Test method to manually expire a subscription (for testing purposes)
  static Future<void> testExpireSubscription(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        throw Exception('User not found');
      }

      final userData = userDoc.data() as Map<String, dynamic>;
      final rfidCardId = userData['rfidCardId'] ?? '';

      await _expireSubscription(userId, rfidCardId);
      print('Test: Subscription manually expired for user: $userId');
    } catch (e) {
      print('Error in test expiration: $e');
    }
  }
}
