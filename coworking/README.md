# Co-Working Space & Meeting Room Reservation (Project 2)

Two Flutter apps over one Firebase project (Firestore + Auth), plus a tiny shared package.

| Folder | What |
|---|---|
| `vendor_app/` | Venue owner app, no login. Manage categories, register spaces (photo from gallery/camera, location from the device), see booked rooms, get a notification per booking. |
| `customer_app/` | Customer app, email/password auth. Browse categories, search by name, view details, book room + seats + date + free slot. |
| `shared/` | Pure-Dart entities (`Space`, `Booking`, `WorkspaceCategory`), constants (6 seats max, 5 slots) and Firestore mappers, so both apps use one data contract. |

## Architecture

Clean architecture per feature, state with Cubit, DI with `get_it`:

```
features/<feature>/
  domain/        entities (shared), repository interfaces, use cases   (no Flutter/Firebase)
  data/          repository implementations (Firestore / Auth / Geolocator)
  presentation/  cubit + pages
```

Dependencies point inwards: presentation -> domain <- data.

## Setup

1. Create a Firebase project; enable **Firestore** and **Authentication > Email/Password**.
2. Firebase is already configured for project `coworking-booking-5516d` (see `lib/firebase_options.dart` in each app). To use your own project, run `flutterfire configure` in each app folder.
3. Publish `firestore.rules` (Firebase console > Firestore > Rules).
4. `flutter run` in `vendor_app/` and `customer_app/` (two devices/emulators).

## Design notes

- **No double booking:** a booking's document id is `spaceId_room_date_slot`, created inside a Firestore transaction that aborts if the id exists. Two customers racing for one slot cannot both win. The booking screen listens to that day's bookings, so a slot taken by another customer greys out instantly.
- **Images** are downscaled (800 px, quality 60) and stored as base64 in the Firestore document, which avoids Firebase Storage (paid plan). Move to Storage if photos get large.
- **Vendor notifications** are local notifications driven by a Firestore listener, so they fire while the app is running. Delivery with the app closed needs FCM plus a Cloud Function.
- Search filters on the device; fine for a small catalogue.

## Push notifications when the vendor app is closed

The vendor app subscribes to the FCM topic `vendor`. After a booking, the customer app sends the push
straight to FCM (no server, no paid plan).

Setup, once per Firebase project:
1. Google Cloud → IAM → Service accounts → create `fcm-sender` with only the **Firebase Cloud Messaging API Admin** role.
2. Add a JSON key and save it as `customer_app/assets/fcm_service_account.json` (git-ignored).

Notes:
- The key is bundled into the customer APK, so anyone with the APK can extract it. The role limits the damage to sending pushes.
  Use a Cloud Function instead for anything beyond a demo.
- Devices need to resolve `firebaseinstallations.googleapis.com`; some DNS filters block it and registration then fails.
- Without the key file the booking still succeeds; only the push is skipped.
