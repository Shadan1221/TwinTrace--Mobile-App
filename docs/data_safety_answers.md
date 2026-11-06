# Google Play Console Data Safety Questionnaire Answers

Use the following exact answers when filling out the **Data Safety form** in the Google Play Console for **TwinTrace: Mirror Draw**.

---

## 1. Data Collection and Security

### Data collection and sharing:
- **Does your app collect or share any of the required user data types?**  
  👉 **No**  
  *(TwinTrace does not collect, transmit, or share any user data).*

### Security practices:
- **Is all of the user data collected by your app encrypted in transit?**  
  👉 **Not applicable** *(No data is collected or transmitted over any network).*
- **Do you provide a way for users to request that their data be deleted?**  
  👉 **Yes** *(Parents can tap "Reset All Progress" inside the in-app Parents Zone, or clear app storage in Android Settings).*

---

## 2. Target Audience and Content (Families Policy)

### Target age groups:
- Select: **Ages 5 and under** AND **Ages 6–8**  
  *(Target audience: children aged 3–7).*

### Appeal to children:
- **Could your store listing unintentionally appeal to children?**  
  👉 **Yes** *(The app is deliberately designed for young children and participates in the Designed for Families program).*

### Families Policy Requirements:
- **Does your app comply with the Google Play Families Policy Requirements?**  
  👉 **Yes**

### Ads:
- **Does your app contain ads?**  
  👉 **No** *(TwinTrace is 100% ad-free).*

---

## 3. Financial, Health & Sensitive Data
- **Location:** None
- **Personal info (Name, Email, Address, etc.):** None
- **Financial info:** None
- **Health and fitness:** None
- **Messages / SMS:** None
- **Photos / Videos:** None
- **Audio files / Voice recordings:** None
- **Files and docs:** None
- **Calendar / Contacts:** None
- **App activity / Page views:** None
- **Web browsing:** None
- **App info and performance (Diagnostics, Crash logs):** None
- **Device or other IDs (Advertising ID, Android ID, IMEI):** None

---

## 4. Permissions Declaration Summary
- `android.permission.INTERNET`: **NOT REQUESTED** (App is technically offline).
- `android.permission.ACCESS_NETWORK_STATE`: **NOT REQUESTED**.
- `android.permission.VIBRATE`: **REQUESTED** *(Only used for haptic feedback during tracing; exempt from data safety declaration as no data is collected).*
- `android.permission.WAKE_LOCK`: **REQUESTED** *(Used by wakelock_plus to keep screen active during child tracing).*

