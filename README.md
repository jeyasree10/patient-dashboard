# 🏥 MedEmergency - Emergency Medical App

A complete Flutter web/mobile application for emergency medical assistance.

---

## 📱 Features

### Patient Dashboard
- **Login / Register** (email + password)
- **Bottom Navigation** with 5 tabs:
  1. Emergency Report Form
  2. Nearest Hospitals
  3. Chatbot Support
  4. Admission Status
  5. Profile

### Emergency Report Form
- Dropdown: Accident, Heart Problem, Breathing Difficulty, Fever, Surgery, Trauma, Pregnancy, Poisoning, Others
- Current Symptoms chips (Chest Pain, Breathing Difficulty, Severe Injury, etc.)
- Describe injury/disease text box
- Upload document (Prescription / Doctor referral / Medical report)
- Auto location detection (GPS)
- Submit button

### Nearest Hospitals List
- Filter by ICU availability, Oxygen availability
- Shows distance, rating, beds, ICU/Oxygen status
- Click hospital → see direct route + distance
- "Take Appointment" button → request goes to Admin Panel

### Chatbot Support
- Quick topic chips
- AI responses for hospital resources, admission questions, emergency doubts

### Admission Status
- Reports tab: all submitted emergency reports with status
- Admissions tab: hospital admission records with admit/discharge dates

### Profile
- Patient details
- Medical history (all hospital visits)
- All reports with status

---

### Admin Panel
- **Dashboard**: Stats overview, pending action items
- **Reports**: Accept Appointment / Reject Appointment / Admit / Discharge
- **Admissions**: Manage current admissions, discharge patients
- **Patients**: View all registered patients

---

## 🚀 Setup Instructions

### Prerequisites
```bash
# Install Flutter (https://docs.flutter.dev/get-started/install)
flutter --version  # Should be 3.x or higher
```

### Run the App

```bash
# Clone/navigate to project
cd emergency_app

# Get dependencies
flutter pub get

# Run on Chrome (web)
flutter run -d chrome

# Run on Android
flutter run -d android

# Run on iOS
flutter run -d ios

# Build for web deployment
flutter build web
```

### Demo Credentials

| Role    | Email                   | Password  |
|---------|-------------------------|-----------|
| Patient | rahul@email.com         | rahul123  |
| Admin   | admin@hospital.com      | admin123  |

---

## 📁 Project Structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   └── models.dart                  # UserModel, EmergencyReport, Hospital, etc.
├── services/
│   ├── app_state.dart               # State management (Provider)
│   └── theme.dart                   # AppTheme, colors, constants
└── screens/
    ├── login_screen.dart            # Login page
    ├── register_screen.dart         # Registration page
    ├── patient_dashboard.dart       # Bottom nav dashboard
    ├── emergency_form_screen.dart   # Emergency report form
    ├── hospitals_screen.dart        # Hospitals list + booking
    ├── chatbot_screen.dart          # Medical chatbot
    ├── admission_status_screen.dart # Reports & admissions status
    ├── profile_screen.dart          # Patient profile + history
    └── admin_panel.dart             # Admin management panel
```

---

## 🔧 Dependencies

```yaml
provider: ^6.1.1         # State management
intl: ^0.18.1            # Date formatting
google_maps_flutter      # Maps (configure API key)
geolocator               # GPS location
image_picker             # Document upload
http                     # API calls
url_launcher             # Open links/maps
```

---

## 🗺️ For Real GPS + Maps (Production)

1. Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com)
2. Add to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_API_KEY"/>
   ```
3. Add to `ios/Runner/AppDelegate.swift`:
   ```swift
   GMSServices.provideAPIKey("YOUR_API_KEY")
   ```

---

## 🏗️ Future Enhancements

- Firebase backend for real-time data
- Real GPS + Google Maps integration
- Push notifications for status updates
- PDF report generation on discharge
- Payment integration for appointments
- Video consultation feature
