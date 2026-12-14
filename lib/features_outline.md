# Dermatosis — App Features Outline

Dermatology clinic companion app. Local-first: all data lives in the on-device
shared SQLite database (`shared_database`), with doctor/patient accounts.

Status legend: ✅ implemented · 🚧 in progress · 💡 proposed

---

## 1. Authentication & Accounts

- ✅ Local accounts (doctor / patient roles) stored in the `accounts`
  collection — salted SHA-256 password hashes, no plaintext.
- ✅ Login / register / session persistence across restarts (`session`
  collection).
- ✅ Role-aware UI (role badge on home, segmented role switch).
- 💡 Role-based permissions: patient accounts get a read-only portal;
  doctors get full editing.
- 💡 Staff management screen: add/remove clinic accounts (admin role).
- 💡 Password change inside Settings (verify old hash, re-salt).

## 2. Home Dashboard

- ✅ Greeting header with user name, clinic name, role chip.
- ✅ Stat cards: patients today, total patients, recent updates.
- ✅ Quick actions grid: add patient, search, all patients, settings.
- ✅ Recent updates card (top 5 by `modifiedOn`).
- 💡 Today's appointment queue / OPD list.
- 💡 Follow-up reminders (patients due for review).

## 3. Patient Management

### Patient list
- ✅ Card list with initials avatar, name, complaints, chevron.
- ✅ Dedicated search page (name contains, clear button, empty states).
- 💡 Filters: gender, age range, visit date, diagnosis.
- 💡 Sort options: name, newest, recently modified.
- 💡 Swipe actions: quick edit / delete with confirm.

### Patient details
- ✅ Sections: Details (name, complaints, management), Lesions, Diagnosis,
  Details (address, gender, date of birth).
- ✅ Embedded lesions list with add/edit dialog.
- ✅ Edit-mode toggle; every change persists immediately.
- 💡 Profile photo.
- 💡 Contact info section (phone/country code fields exist in the model).
- 💡 Medical history / notes timeline (append-only visit notes).
- 💡 Body-map lesion tagging (tap region on a body diagram).
- 💡 Vital signs (weight, BP, temperature) per visit.

### Add patient
- ✅ Dialog with name + complaints → creates record with UUID.
- 💡 Expand form: age/DOB, gender, contact, initial diagnosis.
- 💡 Duplicate detection warning on similar names.

## 4. Images

- ✅ `imageries` collection + `Imagery.image` byte loader exist.
- 🚧 File picker import (`pickAndSave`) exists but is not surfaced in UI.
- 💡 Camera capture (`camera` package) from patient page.
- 💡 Link images to patients via `patient.images` (embedded list ready).
- 💡 Thumbnail grid + full-screen viewer with pinch zoom.
- 💡 Image captions, timestamp, delete/replace.
- 💡 Filter gallery by patient / date / diagnosis.

## 5. Appointments & Scheduling

- 💡 Appointment entity: patient, date/time, reason, status
  (scheduled / completed / cancelled).
- 💡 "Today" queue on home; calendar or agenda view.
- 💡 Reminder badge for upcoming visits.

## 6. Reports & Export

- 💡 Per-patient visit summary (printable / PDF).
- 💡 Clinic-wide report: visits per day/week, common diagnoses.
- 💡 Full backup: export all collections (`patients`, `doctors`,
  `imageries`, `accounts`) to a JSON file; restore via file import.
  Enables device migration and clinic-wide sharing.

## 7. Settings

- ✅ Clinic/hospital name.
- ✅ Theme: Light / Dark / System (Material 3).
- ✅ Account card with sign out.
- ✅ App version footer.
- 💡 Notification settings (follow-up reminders).
- 💡 Data management: backup now, restore, clear all patient data.

## 8. Platform & Architecture

- ✅ shared_database (SQLite via host app) — collections:
  `patients`, `doctors`, `imageries`, `accounts`, `session`.
- ✅ Provider for state, go_router for navigation, Material 3 UI.
- ✅ Works on Android + Windows (shared_database supports both).
- 💡 Optional sync layer later (PocketBase or similar) if multi-device
  access is needed — the repository layer isolates storage already.
- 💡 Web/desktop polish: responsive layout already via constrained
  content widths.

---

## Suggested next steps (priority order)

1. **Appointments/queue** — biggest daily-use win for a clinic.
2. **Backup/restore export** — protects data, enables device moves.
3. **Image capture + patient gallery** — completes the imagery feature.
4. **Clinical notes timeline** — turns the app into a real record system.
5. **Body map for lesions** — differentiating dermatology feature.
