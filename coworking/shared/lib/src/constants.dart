/// Spec: a room has at most 6 seats.
const maxSeatsPerRoom = 6;

/// Spec: time slots per day are constant (5 slots).
const timeSlots = ['09:00', '11:00', '13:00', '15:00', '17:00'];

/// Firestore collection names, used by both apps.
const categoriesCollection = 'categories';
const spacesCollection = 'spaces';
const bookingsCollection = 'bookings';

/// `2026-12-09`, the date part used in booking ids and queries.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
