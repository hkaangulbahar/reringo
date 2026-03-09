# 🤖 ReRing — Master Cursor Prompt
### Paste this at the start of every new Cursor session

---

## 📌 SESSION OPENER — Paste this first, every time

```
You are building "ReRing", a Flutter alarm app for iOS and Android.
The full project specification is in README.md at the root of this project.
Read README.md completely before writing any code.
Follow every rule in the "Hard Limits & Constraints" section without exception.
Do not add any feature, package, or architecture not described in the README.
Ask me before doing anything the README does not cover.
```

---

## 🧱 STEP 1 — Project Setup

```
Read README.md first.

Then do the following, in order:

1. Create a new Flutter project called "reringo"
2. Replace pubspec.yaml dependencies with exactly these:
   - alarm: ^4.0.0
   - flutter_local_notifications: ^17.0.0
   - shared_preferences: ^2.2.0
   - provider: ^6.1.0
   - uuid: ^4.0.0
   Do not add any other packages.

3. Create the full folder structure:
   lib/models/
   lib/services/
   lib/screens/
   lib/widgets/
   lib/utils/

4. Configure iOS:
   - Add to ios/Runner/Info.plist:
     UIBackgroundModes → audio, fetch
   - Do NOT touch Xcode project settings — just the plist.

5. Configure Android:
   - Add to AndroidManifest.xml inside <manifest>:
     SCHEDULE_EXACT_ALARM, USE_EXACT_ALARM, RECEIVE_BOOT_COMPLETED, VIBRATE, WAKE_LOCK
   - Register a BroadcastReceiver for BOOT_COMPLETED

6. Create empty placeholder files for every file in the project structure.
   Each file should have only the class/widget skeleton with a TODO comment.

Do not write any business logic yet. Setup only.
```

---

## 🧱 STEP 2 — Data Model & Persistence

```
Read README.md, specifically the "Data Model" section.

Create lib/models/alarm_model.dart with the AlarmModel class:
- id: String (UUID)
- time: TimeOfDay
- intervalMinutes: int (1–60)
- chainLength: int (default 12)
- label: String (optional, default empty)
- isEnabled: bool
- repeatDays: List<int> (0=Mon to 6=Sun, empty = one-time alarm)
- scheduledIds: List<String> (IDs of pre-scheduled alarm chain entries)

Requirements:
- Add toJson() and fromJson() methods for shared_preferences persistence
- Add copyWith() method
- All fields immutable (use final)
- Do not use any code generation (no build_runner, no freezed)

Then create a simple AlarmStorage class in lib/services/alarm_service.dart
with these methods only (no scheduling logic yet):
- Future<List<AlarmModel>> loadAlarms()
- Future<void> saveAlarms(List<AlarmModel> alarms)

Use shared_preferences with key "reringo_alarms" storing a JSON list.
```

---

## 🧱 STEP 3 — Alarm Service (Core Logic)

```
Read README.md, specifically the "Alarm Service Logic" section.

Implement the full AlarmService in lib/services/alarm_service.dart.

Rules:
- Use the `alarm` Flutter package for all scheduling. Do not use flutter_local_notifications for sound.
- Never schedule more than 12 alarms per chain.
- Never use background isolates or background audio sessions.
- Always generate unique IDs using uuid for each alarm in the chain.

Implement these methods:

1. scheduleAlarmChain(AlarmModel alarm) → Future<AlarmModel>
   - Cancel any existing chain for this alarm first
   - Calculate up to alarm.chainLength trigger times:
     first = alarm.time (next occurrence if time has passed today)
     subsequent = first + intervalMinutes, first + intervalMinutes*2, etc.
   - Schedule each using the alarm package
   - Return updated AlarmModel with scheduledIds populated
   - Save updated alarm list to shared_preferences

2. cancelAlarmChain(AlarmModel alarm) → Future<void>
   - Loop through alarm.scheduledIds and cancel each
   - Clear scheduledIds in the saved alarm

3. onDismiss(AlarmModel alarm) → Future<void>
   - Call cancelAlarmChain()
   - If alarm.repeatDays is not empty, call scheduleAlarmChain() for next week occurrence

4. reScheduleAllOnBoot() → Future<void>
   - Load all alarms from shared_preferences
   - For each enabled alarm, call scheduleAlarmChain()
   - Called from BOOT_COMPLETED receiver on Android and app launch on iOS

Do not build any UI in this step.
```

---

## 🧱 STEP 4 — Provider & App State

```
Create lib/services/alarm_provider.dart as a ChangeNotifier.

State it holds:
- List<AlarmModel> alarms
- bool isLoading

Methods:
- loadAlarms() — load from AlarmService, notify
- addAlarm(AlarmModel) — schedule chain, add to list, save, notify
- deleteAlarm(String id) — cancel chain, remove, save, notify
- toggleAlarm(String id) — enable/disable, reschedule or cancel, save, notify
- dismissAlarm(String id) — call AlarmService.onDismiss(), notify

Wire AlarmProvider into main.dart using MultiProvider.
Do not use setState anywhere in the app. All state goes through this provider.
```

---

## 🧱 STEP 5 — Home Screen

```
Build lib/screens/home_screen.dart

Requirements:
- Scaffold with app bar titled "ReRing"
- If alarm list is empty: centered illustration + text "No alarms set. Tap + to add one."
- If alarms exist: ListView of AlarmCard widgets
- FloatingActionButton with + icon → navigates to SetAlarmScreen
- Use Consumer<AlarmProvider> to watch alarm list

Build lib/widgets/alarm_card.dart:
- Shows time in large bold text (32sp) — e.g. "7:00 AM"
- Shows interval as subtitle — e.g. "Re-rings every 5 min · 12 times"
- Shows label if not empty
- Toggle switch on the right to enable/disable
- Swipe left to delete (with confirmation snackbar + undo)

Design: dark background (#121212), primary text white, amber (#FFB300) for active toggle and time text.
No images, no icons except the FAB plus. Keep it clean.
```

---

## 🧱 STEP 6 — Set Alarm Screen

```
Build lib/screens/set_alarm_screen.dart

Requirements:
- AppBar with "New Alarm" title and back button
- Large time picker in the center (use Flutter's built-in showTimePicker, styled dark)
- Interval section:
  - Label: "Re-ring every"
  - Horizontal slider: 1 to 60, integer steps, shows current value as "X min" next to it
- Optional label text field: placeholder "Label (optional)"
- "Repeat" row: 7 day buttons (M T W T F S S), toggleable, amber when selected
- "Save" button at the bottom — full width, amber background

On Save:
- Validate that a time is selected
- Create AlarmModel with uuid id, selected time, interval, label, repeatDays
- Call provider.addAlarm()
- Pop back to Home Screen

Do not add any other fields or settings to this screen.
```

---

## 🧱 STEP 7 — Ringing Screen

```
Build lib/screens/ringing_screen.dart

This screen is shown when an alarm fires. It receives the AlarmModel as an argument.

Requirements:
- Full screen dark background
- Center: alarm time in huge text (64sp bold, amber)
- Below time: label text if not empty
- Below label: "Re-rings every X min" in grey
- DISMISS button — large, red, bottom of screen
  → calls provider.dismissAlarm(alarm.id)
  → navigates back to Home Screen
- SNOOZE button — smaller, grey, above Dismiss
  → does nothing — the next alarm in the chain will fire automatically
  → shows a snackbar: "Next alarm in X minutes"
  → pops screen

Auto-dismiss behavior:
- After 60 seconds with no interaction, automatically pop the screen
  (the next alarm in the chain will handle re-ringing)

Wire up the alarm package callback in main.dart or notification_helper.dart
so that when an alarm fires, this screen is pushed.
```

---

## 🧱 STEP 8 — Settings Screen

```
Build lib/screens/settings_screen.dart

Add a settings icon to the HomeScreen AppBar that navigates here.

Settings to include (use shared_preferences to persist each):
1. Default interval — slider 1 to 60 min (pre-fills SetAlarmScreen)
2. Default chain length — slider 3 to 20 (pre-fills SetAlarmScreen)
3. 24-hour mode toggle — affects time display app-wide

Do not add any other settings.
No account, no sync, no notifications settings page — those are handled by the OS.
```

---

## 🧱 STEP 9 — Permissions & Edge Cases

```
Implement lib/utils/notification_helper.dart

On first app launch:
1. Request notification permissions using flutter_local_notifications
2. On iOS: also request critical alert permission
3. If denied:
   - Show a non-dismissable banner at top of HomeScreen:
     "Notifications are disabled. ReRing won't work. Tap here to open Settings."
   - Tapping the banner opens app settings using url_launcher or permission_handler

Edge cases to handle:
1. Setting an alarm for a time that has already passed today
   → Schedule for tomorrow automatically, show snackbar: "Alarm set for tomorrow"

2. App launched after device reboot
   → Call AlarmService.reScheduleAllOnBoot() in main.dart initState

3. Deleting an alarm while it is currently ringing
   → Cancel chain, pop ringing screen if currently shown

4. Two alarms set for the same time
   → Allow it, both chains are independent

5. Interval set to 1 minute with chain length 12
   → Correctly schedules 12 alarms 1 minute apart — test this explicitly
```

---

## 🧱 STEP 10 — Polish & Final Pass

```
Do a final polish pass across the whole app.

1. Dark mode: ensure the entire app uses dark theme. Set ThemeData.dark() in app.dart with:
   - scaffoldBackgroundColor: #121212
   - primaryColor: #1A237E
   - colorScheme accent: #FFB300

2. Animations:
   - Alarm card entrance: subtle slide-in from bottom on list load
   - Delete: fade out + slide left
   - Ringing screen: pulsing animation on the time text

3. Typography:
   - Use system font (SF Pro / Roboto)
   - Time displays: bold, large
   - All secondary text: 70% white opacity

4. Empty state on Home Screen: a simple clock illustration (use Flutter's built-in Icon or draw with CustomPaint — no image assets)

5. App icon: leave as default Flutter icon for now

6. Run through the full testing checklist in README.md and fix any failures.

Final check: search the entire codebase for any setState() calls inside Provider-managed widgets and replace with proper provider calls.
```

---

## 🐛 DEBUG PROMPT — Use when something breaks

```
Something is not working correctly. Before suggesting a fix:

1. Re-read the relevant section of README.md
2. Check that the fix does not violate any rule in the "Hard Limits" section
3. Do not introduce any new packages to fix this issue
4. Do not use background processes or platform channels unless README.md explicitly calls for it
5. Explain what is broken, why, and what you will change before making any edits

The problem: [DESCRIBE THE BUG HERE]
```

---

## ➕ ADD FEATURE PROMPT — Use when adding something new

```
I want to add a new feature. Before writing any code:

1. Confirm this feature does not conflict with anything in README.md
2. Confirm it does not require adding new packages (prefer using existing ones)
3. Confirm it does not break the pre-schedule/cancel alarm architecture
4. Tell me which files you will create or modify
5. Wait for my approval before writing any code

The feature I want to add: [DESCRIBE FEATURE HERE]
```

---

## 📋 QUICK REFERENCE — Rules to paste if Cursor goes off track

```
STOP. Re-read README.md before continuing.

Reminder of absolute rules:
- No Firebase, no cloud, no backend. Local only.
- No background isolates or background audio re-triggering. Pre-schedule + cancel only.
- Max 12 alarms per chain.
- Use the `alarm` package for sound. Not flutter_local_notifications for sound.
- All state via Provider. No setState in large widgets.
- One file = one responsibility. Keep files small.
- Do not add features not in README.md without asking first.
```
