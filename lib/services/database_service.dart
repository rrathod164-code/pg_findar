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
    if (!FirebaseService.isInitialized ||
        AuthService.instance.currentUser == null ||
        _seeded) {
      return;
    }
    try {
      await _seedIfEmpty<PGAccommodation>(
        ref: _propertiesRef,
        items: HomeScreen.samplePGs,
        idOf: (pg) => pg.id,
        toMap: (pg) => pg.toMap(),
      );
      await _seedIfEmpty<PGBooking>(
        ref: _bookingsRef,
        items: BookingScreen.staticBookings,
        idOf: (b) => b.id,
        toMap: (b) => b.toMap(),
      );
      await _seedIfEmpty<UserReview>(
        ref: _reviewsRef,
        items: MyReviewsScreen.sampleReviews,
        idOf: (r) => r.id,
        toMap: (r) => r.toMap(),
      );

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
      await _seedIfEmpty<AppUser>(
        ref: _usersRef,
        items: demoUsers,
        idOf: (u) => u.uid,
        toMap: (u) => u.toMap(),
        checkLimit: 2,
        merge: true,
      );
      _seeded = true;
    } catch (e) {
      debugPrint('Database seeding skipped or failed: $e');
    }
  }

  Future<void> _seedIfEmpty<T>({
    required CollectionReference<Map<String, dynamic>> ref,
    required List<T> items,
    required String Function(T) idOf,
    required Map<String, dynamic> Function(T) toMap,
    int checkLimit = 1,
    bool merge = false,
  }) async {
    final snap = await ref.limit(checkLimit).get();
    if (snap.docs.length >= checkLimit) return;
    final batch = _db.batch();
    for (final item in items) {
      batch.set(ref.doc(idOf(item)), toMap(item), SetOptions(merge: merge));
    }
    await batch.commit();
  }

  // ===========================================================================
  // PROPERTIES CRUD
  // ===========================================================================

  Stream<List<PGAccommodation>> _streamProperties([
    bool Function(PGAccommodation)? filter,
  ]) {
    return _propertiesRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => PGAccommodation.fromMap(d.data(), d.id))
          .toList();
      return filter == null ? list : list.where(filter).toList();
    });
  }

  /// Live stream of all approved/active PG properties for User Home & Search.
  Stream<List<PGAccommodation>> streamApprovedProperties() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(HomeScreen.samplePGs);
    }
    return _streamProperties(
      (pg) =>
          pg.status.toLowerCase() == 'active' ||
          pg.status.toLowerCase() == 'approved',
    );
  }

  /// Live stream of all properties (Active, Pending, Inactive) for Admin Panel.
  Stream<List<PGAccommodation>> streamAllProperties() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(HomeScreen.samplePGs);
    }
    return _streamProperties();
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

    return _streamProperties((pg) {
      if (uid.isNotEmpty && pg.organizerId == uid) return true;
      return isDemoOwner &&
          (pg.organizerId == 'organizer13' || pg.organizerId == 'owner13');
    });
  }

  Future<void> _saveDocWithId(
    CollectionReference<Map<String, dynamic>> ref,
    String existingId,
    Map<String, dynamic> data,
  ) async {
    final docRef = existingId.isNotEmpty ? ref.doc(existingId) : ref.doc();
    data['id'] = docRef.id;
    await docRef.set(data);
  }

  Future<void> addProperty(PGAccommodation pg) async {
    if (!FirebaseService.isInitialized) return;
    final map = pg.toMap()..['createdAt'] = FieldValue.serverTimestamp();
    await _saveDocWithId(_propertiesRef, pg.id, map);
  }

  Future<void> updateProperty(PGAccommodation pg) async {
    if (!FirebaseService.isInitialized) return;
    final map = pg.toMap()
      ..['id'] = pg.id
      ..['updatedAt'] = FieldValue.serverTimestamp();
    await _propertiesRef.doc(pg.id).set(map, SetOptions(merge: true));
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
    await _saveDocWithId(_bookingsRef, booking.id, booking.toMap());
  }

  bool get _isDemoUserEmail {
    final email = AuthService.instance.currentEmail.toLowerCase();
    return email == 'user@gmail.com' || email == 'user@pgfindar.com';
  }

  Stream<List<PGBooking>> _streamBookings([bool Function(PGBooking)? filter]) {
    return _bookingsRef.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => PGBooking.fromMap(d.data(), d.id))
          .where((b) => filter == null || filter(b))
          .toList()
        ..sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
      return list;
    });
  }

  Stream<List<PGBooking>> streamUserBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    final uid = AuthService.instance.currentUid;
    return _streamBookings((b) {
      if (uid.isEmpty || b.userId == uid) return true;
      return b.userId.isEmpty && _isDemoUserEmail;
    });
  }

  Stream<List<PGBooking>> streamOwnerBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    final uid = AuthService.instance.currentUid;
    final isDemoOwner = AuthService.instance.isDemoOwnerEmail;
    return _streamBookings((b) {
      if (uid.isNotEmpty && b.ownerId == uid) return true;
      return isDemoOwner &&
          (b.ownerId == 'organizer13' ||
              b.ownerId == 'owner13' ||
              b.ownerId.isEmpty);
    });
  }

  Stream<List<PGBooking>> streamAllBookings() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(BookingScreen.staticBookings);
    }
    return _streamBookings();
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    if (!FirebaseService.isInitialized) return;
    final docRef = _bookingsRef.doc(bookingId);
    final snap = await docRef.get();
    final data = snap.data();

    await docRef.update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (data != null) {
      final oldStatus = (data['status'] as String? ?? '').toLowerCase();
      final newStatus = status.toLowerCase();
      final wasConfirmed = oldStatus == 'confirmed' || oldStatus == 'approved';
      final isNowConfirmed = newStatus == 'confirmed' || newStatus == 'approved';

      if (!wasConfirmed && isNowConfirmed) {
        await _adjustConfirmedBookingBeds(data, 1);
      } else if (wasConfirmed && newStatus == 'cancelled') {
        await _adjustConfirmedBookingBeds(data, -1);
      }
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    if (!FirebaseService.isInitialized) return;
    final docRef = _bookingsRef.doc(bookingId);
    final snap = await docRef.get();
    final data = snap.data();

    await docRef.delete();

    if (data != null) {
      final oldStatus = (data['status'] as String? ?? '').toLowerCase();
      if (oldStatus == 'confirmed' || oldStatus == 'approved') {
        await _adjustConfirmedBookingBeds(data, -1);
      }
    }
  }

  Future<void> _adjustConfirmedBookingBeds(
    Map<String, dynamic> data,
    int sign,
  ) {
    final pgId = (data['pgId'] as String?) ?? '';
    final roomNumber = (data['roomNumber'] as String?) ?? '';
    final members = (data['members'] as num?)?.toInt() ?? 1;
    return _adjustRoomOccupiedBeds(pgId, roomNumber, members * sign);
  }

  Future<void> _adjustRoomOccupiedBeds(
    String pgId,
    String roomNumber,
    int delta,
  ) async {
    if (pgId.isEmpty || roomNumber.isEmpty || delta == 0) return;
    try {
      final pgRef = _propertiesRef.doc(pgId);
      final pgSnap = await pgRef.get();
      if (!pgSnap.exists || pgSnap.data() == null) return;
      final pg = PGAccommodation.fromMap(pgSnap.data()!, pgSnap.id);
      final updatedRooms = pg.roomsList.map((room) {
        if (room.roomNumber != roomNumber) return room;
        final nextOccupied = (room.occupiedBeds + delta).clamp(0, room.totalBeds);
        return PGRoom(
          id: room.id,
          roomNumber: room.roomNumber,
          floor: room.floor,
          sharingType: room.sharingType,
          totalBeds: room.totalBeds,
          occupiedBeds: nextOccupied,
          price: room.price,
          amenities: room.amenities,
        );
      }).toList();
      await updatePropertyRooms(pgId, updatedRooms);
    } catch (_) {
      // Keep status update intact even if room metadata is absent
    }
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
    await _saveDocWithId(_reviewsRef, review.id, review.toMap());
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
      if (snap.docs.isEmpty) {
        await _propertiesRef.doc(pgId).update({'rating': 4.5});
        return;
      }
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

  Stream<List<UserReview>> _streamReviews({
    String? pgId,
    bool Function(UserReview)? filter,
  }) {
    final query =
        pgId != null ? _reviewsRef.where('pgId', isEqualTo: pgId) : _reviewsRef;
    return query.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => UserReview.fromMap(d.data(), d.id))
          .where((r) => filter == null || filter(r))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<UserReview>> streamUserReviews() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(MyReviewsScreen.sampleReviews);
    }
    final uid = AuthService.instance.currentUid;
    return _streamReviews(
      filter: (r) => uid.isEmpty || r.userId == uid || (r.userId.isEmpty && _isDemoUserEmail),
    );
  }

  Stream<List<UserReview>> streamPgReviews(String pgId) {
    if (!FirebaseService.isInitialized) {
      return Stream.value(
        MyReviewsScreen.sampleReviews.where((r) => r.pgId == pgId).toList(),
      );
    }
    return _streamReviews(pgId: pgId);
  }

  Stream<List<UserReview>> streamAllReviews() {
    if (!FirebaseService.isInitialized) {
      return Stream.value(MyReviewsScreen.sampleReviews);
    }
    return _streamReviews();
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

  Future<void> updateUserRole(String uid, String newRole) async {
    if (!FirebaseService.isInitialized) return;
    await _usersRef.doc(uid).update({'role': newRole});
  }

  Future<void> deleteUser(String uid) async {
    if (!FirebaseService.isInitialized) return;
    await _usersRef.doc(uid).delete();
  }
}
