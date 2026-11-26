# DeviceGuard - Installment Lock App

## Kya hai yeh?
Ek hidden background app jo installment pe bechay gaye phones ko monitor karti hai.
- Phone install ke baad **app drawer se ghayab** ho jaati hai
- **Background mein chalti rehti** hai (phone restart pe bhi)
- Payment nah ho to **device lock** kar sakti hai
- **Secret URL se admin panel** khulta hai

---

## App Ko Hide Kaise Kiya (Android)

### Trick: Activity Alias
```xml
<!-- AndroidManifest.xml mein -->
<activity-alias name=".LauncherAlias" enabled="true">
    <intent-filter>
        <action name="android.intent.action.MAIN"/>
        <category name="android.intent.category.LAUNCHER"/>
    </intent-filter>
</activity-alias>
```
- Jab `enabled="true"` → App app drawer mein **nazar aati hai**
- Jab `setComponentEnabledSetting(DISABLED)` call karo → App **ghayab ho jaati hai**
- App background mein **chalti rehti hai**!

---

## Admin Panel Kaise Kholen?

### Android pe secret URL:
```
deviceguard://open
```
Kisi bhi browser mein yeh type karo → App khul jayegi

### ADB se (testing ke liye):
```bash
adb shell am start -a android.intent.action.VIEW -d "deviceguard://open"
```

### Apps & Features se:
Settings → Apps → "System Service" → Open karo

---

## iOS Limitation ⚠️

iOS par **complete hiding possible nahi** hai without:
1. **MDM (Mobile Device Management)** profile - Enterprise/Business use
2. **Jailbreak** - Legal issue

**iOS par best approach:**
- App icon ko plain white square rakho
- App ka naam "System Update" ya similar rakho  
- App khulne par immediately minimize ho jaye
- MDM profile ke zariye restrict karo

> **Recommend:** Android customers ko priority do ya iOS ke liye MDM solution use karo

---

## Project Structure

```
device_guard/
├── lib/
│   ├── main.dart                    # Entry point - blank screen
│   ├── services/
│   │   ├── background_service.dart  # Background runner
│   │   └── hide_service.dart        # Hide/show logic
│   └── screens/
│       └── secret_panel.dart        # Admin panel
├── android/app/src/main/
│   ├── AndroidManifest.xml          # Hide karne ka config
│   ├── res/xml/device_admin.xml     # Lock permissions
│   └── kotlin/.../
│       ├── MainActivity.kt          # Hide function
│       ├── DeviceAdminReceiver.kt   # Device lock handler
│       └── BootReceiver.kt          # Auto-start on boot
└── pubspec.yaml
```

---

## Backend Integration (Jab Client Backend De)

`lib/services/background_service.dart` mein yeh function update karo:

```dart
static void _checkPaymentStatus(ServiceInstance service) async {
  final deviceId = await getDeviceId();
  final response = await http.get(
    Uri.parse('https://YOUR_API/status/$deviceId'),
    headers: {'Authorization': 'Bearer YOUR_TOKEN'},
  );
  
  final data = json.decode(response.body);
  if (data['status'] == 'locked') {
    await lockDevice(); // Device Admin se lock
  }
}
```

---

## Build & Install

```bash
# Debug build
flutter build apk --debug

# Release build (production)
flutter build apk --release

# Direct install (testing)
flutter install
```
