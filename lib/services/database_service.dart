import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../screens/user/user_booking_screen.dart';
import '../screens/user/user_home_screen.dart';
import '../screens/user/user_my_reviews_screen.dart';
import 'auth_service.dart';
import 'firebase_service.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  FirebaseFirestore get _db => FirebaseService.firestore;

  CollectionReference<Map<String, dynamic>> get _propertiesRef =>
      _db.collection('properties');
  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _db.collection('reviews');
  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  bool _seeded = false;

  /// Seeds sample properties, bookings, reviews, and sample users into Firestore
  /// once when the database is initially empty.
  Future<void> seedInitialDataIfEmpty() async {
    if (!FirebaseService.isInitialized || _seeded) return;
    _seeded = true;
    try {
      final propsSnap = await _propertiesRef.limit(1).get();
      if (propsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final pg in HomeScreen.samplePGs) {
          final docRef = _propertiesRef.doc(pg.id);
          batch.set(docRef, pg.toMap());
        }
        await batch.commit();
      }

      final bookingsSnap = await _bookingsRef.limit(1).get();
      if (bookingsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final booking in BookingScreen.staticBookings) {
          final docRef = _bookingsRef.doc(booking.id);
          batch.set(docRef, booking.toMap());
        }
        await batch.commit();
      }

      final reviewsSnap = await _reviewsRef.limit(1).get();
      if (reviewsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final review in MyReviewsScreen.sampleReviews) {
          final docRef = _reviewsRef.doc(review.id);
          batch.set(docRef, review.toMap());
        }
        await batch.commit();
      }

      final usersSnap = await _usersRef.limit(2).get();
      if (usersSnap.docs.length < 2) {
        final demoUsers = [
          AppUser(
            uid: 'sample_u1',
            name: 'Aarav Sharma',
            email: 'aarav@example.com',
            phone: '+91 98765 11111',
            role: 'user',
            status: 'Active',
            createdAt: DateTime.now().subtract(const Duration(days: 30)),
          ),
          AppUser(
            uid: 'sample_u2',
            name: 'Neha Verma',
            email: 'neha@example.com',
            phone: '+91 98765 22222',
            role: 'user',
            status: 'Active',
            createdAt: DateTime.now().subtract(const Duration(days: 20)),
          ),
          AppUser(
            uid: 'sample_u3',
            name: 'Priya Patel',
            email: 'priya@example.com',
            phone: '+91 98765 33333',
            role: 'owner',
            status: 'Active',
            businessName: 'Sunshine Residences',
            createdAt: DateTime.now().subtract(const Duration(days: 15)),
          ),
        ];
        final batch = _db.batch();
        for (final u in demoUsers) {
          batch.set(_usersRef.doc(u.uid), u.toMap(), SetOptions(merge: true));
        }
        await batch.commit();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Database seeding skipped or failed: $e');
      }
    }
  }

  // ===========================================================================
  // PROPERTIES CRUD
  // ===========================================================================

  /// Live stream of all approved/active PG properties for User Home & Search.
  Stream<List<PGAccommodation>> streamApprovedProperties() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(HomeScreen.samplePGs);
    }
    return _propertiesRef.snapshots().map((snap) {
      return snap.docs
          .map((d) => PGAccommodation.fromMap(d.data(), d.id))
          .where(
            (pg) =>
                pg.status.toLowerCase() == 'active' ||
                pg.status.toLowerCase() == 'approved',
          )
          .toList();
    });
  }

  /// Live stream of all properties (Active, Pending, Inactive) for Admin Panel.
  Stream<List<PGAccommodation>> streamAllProperties() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(HomeScreen.samplePGs);
    }
    return _propertiesRef.snapshots().map((snap) {
      return snap.docs
          .map((d) => PGAccommodation.fromMap(d.data(), d.id))
          .toList();
    });
  }

  /// Live stream of properties owned by the current Owner.
  Stream<List<PGAccommodation>> streamOwnerProperties() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(
        HomeScreen.samplePGs
            .where(
              (pg) =>
                  pg.organizerId == 'organizer13' ||
                  pg.organizerId == 'owner13',
            )
            .toList(),
      );
    }
    final uid = AuthService.instance.currentUid;
    final isDemoOwner = AuthService.instance.isDemoOwnerEmail;

    return _propertiesRef.snapshots().map((snap) {
      return snap.docs
          .map((d) => PGAccommodation.fromMap(d.data(), d.id))
          .where((pg) {
            if (uid.isNotEmpty && pg.organizerId == uid) return true;
            if (isDemoOwner &&
                (pg.organizerId == 'organizer13' ||
                    pg.organizerId == 'owner13')) {
              return true;
            }
            return false;
          })
          .toList();
    });
  }

  Future<void> addProperty(PGAccommodation pg) async {
    if (!FirebaseService.isInitialized) return;
    final docRef =
        pg.id.isNotEmpty ? _propertiesRef.doc(pg.id) : _propertiesRef.doc();
    final map = pg.toMap();
    map['id'] = docRef.id;
    map['createdAt'] = FieldValue.serverTimestamp();
    await docRef.set(map);
  }

  Future<void> updatePropertyStatus(String pgId, String newStatus) async {
    if (!FirebaseService.isInitialized) return;
    await _propertiesRef.doc(pgId).update({'status': newStatus});
  }

  Future<void> updatePropertyRooms(String pgId, List<PGRoom> rooms) async {
    if (!FirebaseService.isInitialized) return;
    await _propertiesRef.doc(pgId).update({
      'rooms': rooms.map((r) => r.toMap()).toList(),
    });
  }

  Future<void> deleteProperty(String pgId) async {
    if (!FirebaseService.isInitialized) return;
    await _propertiesRef.doc(pgId).delete();
  }

  // ===========================================================================
  // BOOKINGS CRUD
  // ===========================================================================

  Future<void> createBooking(PGBooking booking) async {
    if (!FirebaseService.isInitialized) return;
    final docRef =
        booking.id.isNotEmpty ? _bookingsRef.doc(booking.id) : _bookingsRef.doc();
    final map = booking.toMap();
    map['id'] = docRef.id;
    await docRef.set(map);
  }

  Stream<List<PGBooking>> streamUserBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    final uid = AuthService.instance.currentUid;
    return _bookingsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => PGBooking.fromMap(d.data(), d.id))
          .where((b) {
            if (uid.isEmpty) return true;
            // Show bookings belonging to current user, or demo bookings when demo user logs in
            if (b.userId == uid) return true;
            if (b.userId.isEmpty &&
                AuthService.instance.currentEmail.toLowerCase() ==
                    'user@gmail.com') {
              return true;
            }
            return false;
          })
          .toList();
      list.sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
      return list;
    });
  }

  Stream<List<PGBooking>> streamOwnerBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    final uid = AuthService.instance.currentUid;
    final isDemoOwner = AuthService.instance.isDemoOwnerEmail;

    return _bookingsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => PGBooking.fromMap(d.data(), d.id))
          .where((b) {
            if (uid.isNotEmpty && b.ownerId == uid) return true;
            if (isDemoOwner &&
                (b.ownerId == 'organizer13' ||
                    b.ownerId == 'owner13' ||
                    b.ownerId.isEmpty)) {
              return true;
            }
            return false;
          })
          .toList();
      list.sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
      return list;
    });
  }

  Stream<List<PGBooking>> streamAllBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    return _bookingsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => PGBooking.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
      return list;
    });
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    if (!FirebaseService.isInitialized) return;
    await _bookingsRef.doc(bookingId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ===========================================================================
  // WISHLIST / SAVED PGs
  // ===========================================================================

  Stream<Set<String>> streamSavedPgIds() {
    if (!FirebaseService.isInitialized) return Stream.value({});
    final uid = AuthService.instance.currentUid;
    if (uid.isEmpty) return Stream.value({});
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return <String>{};
      final raw = doc.data()!['savedPgIds'];
      if (raw is List) {
        return raw.map((e) => e.toString()).toSet();
      }
      return <String>{};
    });
  }

  Future<void> toggleSavedPg(String pgId) async {
    if (!FirebaseService.isInitialized) return;
    final uid = AuthService.instance.currentUid;
    if (uid.isEmpty) return;

    final userDoc = _usersRef.doc(uid);
    final snap = await userDoc.get();
    final List<String> current = List<String>.from(
      snap.data()?['savedPgIds'] ?? const [],
    );

    if (current.contains(pgId)) {
      await userDoc.set({
        'savedPgIds': FieldValue.arrayRemove([pgId]),
      }, SetOptions(merge: true));
    } else {
      await userDoc.set({
        'savedPgIds': FieldValue.arrayUnion([pgId]),
      }, SetOptions(merge: true));
    }
  }

  // ===========================================================================
  // REVIEWS & RATINGS
  // ===========================================================================

  Future<void> submitReview(UserReview review) async {
    if (!FirebaseService.isInitialized) return;
    final docRef =
        review.id.isNotEmpty ? _reviewsRef.doc(review.id) : _reviewsRef.doc();
    final map = review.toMap();
    map['id'] = docRef.id;
    await docRef.set(map);

    await _recalculatePgRating(review.pgId);
  }

  Future<void> deleteReview(String reviewId, String pgId) async {
    if (!FirebaseService.isInitialized) return;
    await _reviewsRef.doc(reviewId).delete();
    await _recalculatePgRating(pgId);
  }

  Future<void> _recalculatePgRating(String pgId) async {
    if (!FirebaseService.isInitialized) return;
    try {
      final snap = await _reviewsRef.where('pgId', isEqualTo: pgId).get();
      if (snap.docs.isEmpty) return;
      double total = 0;
      for (final d in snap.docs) {
        total += (d.data()['rating'] as num?)?.toDouble() ?? 5.0;
      }
      final avg = double.parse((total / snap.docs.length).toStringAsFixed(1));
      await _propertiesRef.doc(pgId).update({'rating': avg});
    } catch (_) {
      // Ignore if property document doesn't exist
    }
  }

  Stream<List<UserReview>> streamUserReviews() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(MyReviewsScreen.sampleReviews);
    }
    final uid = AuthService.instance.currentUid;
    return _reviewsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => UserReview.fromMap(d.data(), d.id))
          .where((r) {
            if (uid.isEmpty) return true;
            if (r.userId == uid) return true;
            if (r.userId.isEmpty &&
                AuthService.instance.currentEmail.toLowerCase() ==
                    'user@gmail.com') {
              return true;
            }
            return false;
          })
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<UserReview>> streamAllReviews() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(MyReviewsScreen.sampleReviews);
    }
    return _reviewsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => UserReview.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // ===========================================================================
  // ADMIN: USERS MANAGEMENT
  // ===========================================================================

  Stream<List<AppUser>> streamAllUsers() {
    if (!FirebaseService.isInitialized) return Stream.value(const []);
    return _usersRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => AppUser.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> updateUserStatus(String uid, String newStatus) async {
    if (!FirebaseService.isInitialized) return;
    await _usersRef.doc(uid).update({'status': newStatus});
  }
}
