# NutriLogic AI — GitHub Copilot Development Master Plan

> **App:** NutriLogic AI — Intelligent BMI Analysis & Personal Wellness Orchestration System  
> **Platform:** Flutter (Android & iOS)  
> **AI Engine:** Google Gemini 2.5 Flash API  
> **Database:** sqflite (SQLite)  
> **State Management:** Riverpod  
> **Methodology:** Agile Scrum (4 Sprints)

---

## DESIGN PHILOSOPHY & VISUAL IDENTITY

Build a **dark-mode-first, medical-grade premium** application. The aesthetic is "Clinical Futurism" — think a high-end health wearable app crossed with a luxury wellness clinic. Every screen must feel precise, trustworthy, and intelligent.

**Color Palette:**
- Background: `#0A0E1A` (deep navy-black)
- Surface Cards: `#121827`
- Primary Accent: `#00C6A2` (bioluminescent teal — signals health & vitality)
- Secondary Accent: `#4F8EF7` (electric blue — for AI/data elements)
- Danger/Alert: `#FF5C5C`
- Text Primary: `#F0F4FF`
- Text Secondary: `#8A94B2`

**Typography:**
- Display / Headings: `Syne` (bold, geometric — premium feel)
- Body / Labels: `DM Sans` (clean, readable, modern)
- Numerics / BMI values: `Orbitron` (futuristic monospaced, makes numbers feel scientific)

**Design Rules:**
- Rounded cards with `borderRadius: 20` and subtle `BoxShadow` with teal glow on active elements
- Use `glassmorphism` (frosted glass) for overlaid cards — `BackdropFilter` with blur + semi-transparent background
- Smooth `Hero` transitions between screens
- All AI-loading states must show an animated neural-pulse indicator (custom `AnimationController` + `CustomPainter`), never a plain spinner
- Micro-animations on every interactive element using `AnimatedContainer` and `TweenAnimationBuilder`
- Bottom navigation bar with animated indicator that slides between tabs

---

## PROJECT STRUCTURE

```
nutrilogic_ai/
├── lib/
│   ├── main.dart
│   ├── app.dart                        # MaterialApp, theme, routing
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_theme.dart          # Full ThemeData (dark + light)
│   │   │   ├── app_colors.dart         # Color constants
│   │   │   └── app_typography.dart     # TextStyle definitions
│   │   ├── constants/
│   │   │   ├── app_strings.dart
│   │   │   └── app_routes.dart
│   │   └── utils/
│   │       ├── bmi_calculator.dart     # BMI, BMR, TDEE logic
│   │       ├── validators.dart
│   │       └── disclaimer_helper.dart
│   ├── data/
│   │   ├── models/
│   │   │   ├── user_profile_model.dart
│   │   │   ├── bmi_record_model.dart
│   │   │   └── ai_plan_model.dart
│   │   ├── repositories/
│   │   │   ├── database_repository.dart    # All sqflite CRUD
│   │   │   └── gemini_repository.dart      # All Gemini API calls
│   │   └── services/
│   │       └── gemini_service.dart         # HTTP + prompt construction
│   ├── providers/                          # All Riverpod providers
│   │   ├── user_provider.dart
│   │   ├── bmi_provider.dart
│   │   ├── history_provider.dart
│   │   └── ai_plan_provider.dart
│   └── presentation/
│       ├── screens/
│       │   ├── onboarding/
│       │   │   └── onboarding_screen.dart
│       │   ├── home/
│       │   │   └── home_screen.dart
│       │   ├── calculator/
│       │   │   └── calculator_screen.dart
│       │   ├── ai_plan/
│       │   │   └── ai_plan_screen.dart
│       │   ├── history/
│       │   │   └── history_screen.dart
│       │   └── profile/
│       │       └── profile_screen.dart
│       └── widgets/
│           ├── bmi_gauge_widget.dart
│           ├── ai_pulse_loader.dart
│           ├── glass_card.dart
│           ├── metric_imperial_toggle.dart
│           ├── plan_pillar_card.dart
│           └── history_chart_widget.dart
├── assets/
│   ├── fonts/
│   ├── images/
│   └── animations/                     # Lottie JSON files
└── pubspec.yaml
```

---

## PUBSPEC.YAML DEPENDENCIES

Include these packages:
- `flutter_riverpod` — state management
- `sqflite` — local SQLite database
- `path_provider` — database path resolution
- `http` — Gemini API calls
- `google_fonts` — Syne, DM Sans, Orbitron
- `fl_chart` — BMI history line chart
- `lottie` — AI loading animations
- `flutter_animate` — declarative micro-animations
- `shared_preferences` — unit preference & onboarding flag
- `intl` — date formatting for history records
- `flutter_dotenv` — API key management from `.env` file
- `percent_indicator` — circular BMI gauge

---

## SPRINT 1 — UI/UX FOUNDATION & BMI LOGIC ENGINE

### 1.1 App Entry & Onboarding (`onboarding_screen.dart`)

Build a 3-page `PageView` onboarding flow that only shows on first launch (gated by `shared_preferences` flag `onboarding_complete`).

**Page 1:** Full-screen animated hero — pulsing teal circle with "Know Your Body" headline. `Syne Bold 36px`.

**Page 2:** Illustration of the AI plan feature with 3 animated icons (Calories, Exercise, Nutrition) fading in sequentially using `flutter_animate` with staggered delays.

**Page 3:** Unit preference selection — large pill toggle buttons for **Metric (kg/cm)** vs **Imperial (lbs/ft·in)**. Store selection in `shared_preferences`. "Get Started" button navigates to Home.

### 1.2 Main Navigation Shell (`home_screen.dart`)

Use `IndexedStack` (not `Navigator`) so screens preserve state when switching tabs.

Bottom nav bar with 4 tabs: **Calculate**, **My Plan**, **History**, **Profile**.  
Custom animated bottom nav: active tab shows filled icon + label + sliding teal underline indicator animated with `AnimatedPositioned`.

### 1.3 Calculator Screen (`calculator_screen.dart`)

This is the primary screen. Build it as a single scrollable `Column` with these sections:

**Unit Toggle Row:**  
A pill-shaped segmented control (`Metric` / `Imperial`). Switching units must instantly convert displayed values and re-validate inputs. Store preference in Riverpod state.

**Input Fields — Metric Mode:**
- Height input: `TextField` with suffix `cm`, numeric keyboard, range validation 50–300cm
- Weight input: `TextField` with suffix `kg`, range validation 10–500kg

**Input Fields — Imperial Mode:**
- Height: Two fields side-by-side — `ft` (1–9) and `in` (0–11)
- Weight: `TextField` with suffix `lbs`, range validation 22–1100lbs
- Internally convert to metric before any calculation

**Goal Selector:**  
3 large selectable cards in a `Row` — **Lose Weight**, **Maintain**, **Gain Muscle**.  
Selected card shows teal border + glow shadow. Unselected cards are muted.  
Store selection in Riverpod `bmi_provider`.

**Calculate CTA Button:**  
Full-width, teal gradient background, `Syne Bold` label "Analyze My Body".  
Triggers validation → BMI calculation → navigates to results (or shows inline results below with animation).

### 1.4 BMI Calculation Engine (`bmi_calculator.dart`)

Implement these as pure Dart functions:

**BMI Formula:**
```
BMI = weight_kg / (height_m * height_m)
```

**WHO Category Classification:**
- Below 18.5 → Underweight
- 18.5–24.9 → Normal Weight
- 25.0–29.9 → Overweight
- 30.0–34.9 → Obese Class I
- 35.0–39.9 → Obese Class II
- 40.0 and above → Obese Class III (Morbid)

**BMR Formula (Mifflin-St Jeor):**
- Male: `(10 × weight_kg) + (6.25 × height_cm) − (5 × age) + 5`
- Female: `(10 × weight_kg) + (6.25 × height_cm) − (5 × age) − 161`

**TDEE:** BMR × activity multiplier (Sedentary: 1.2, Light: 1.375, Moderate: 1.55, Active: 1.725)

Return a `BmiResult` model containing: bmi value (double, 1 decimal), category (enum), bmr, tdee, timestamp.

### 1.5 BMI Results Display (inline on Calculator Screen)

After calculation, animate a results section into view using `AnimatedSwitcher`.

**BMI Gauge Widget (`bmi_gauge_widget.dart`):**  
A semicircular gauge built with `CustomPainter`. Draw the arc in 6 colored segments matching WHO categories. An animated needle/pointer sweeps to the user's BMI position using `AnimationController` with `CurvedAnimation(curve: Curves.elasticOut)`. Display the numeric BMI in `Orbitron Bold 48px` at center.

**Category Badge:**  
A `Container` with dynamic color (teal for Normal, amber for Overweight, red for Obese, blue for Underweight) displaying the category label. `Syne SemiBold 18px`.

**Stats Row:**  
3 `GlassCard` widgets side by side showing: BMR (kcal/day), TDEE (kcal/day), Healthy Weight Range (kg).

**"Generate AI Plan" CTA Button:**  
Only appears after BMI is calculated. Full-width, deep blue gradient. Navigates to AI Plan screen passing `BmiResult` as argument.

---

## SPRINT 2 — DATABASE & HISTORY

### 2.1 Database Setup (`database_repository.dart`)

Initialize `sqflite` database at app startup via Riverpod provider.

**Create these tables on first launch:**

**`user_profile` table:**
```
id INTEGER PRIMARY KEY
name TEXT
age INTEGER
gender TEXT (male/female)
unit_preference TEXT (metric/imperial)
activity_level TEXT
created_at TEXT
```

**`bmi_records` table:**
```
id INTEGER PRIMARY KEY AUTOINCREMENT
bmi REAL
category TEXT
bmr REAL
tdee REAL
weight_kg REAL
height_cm REAL
goal TEXT
timestamp TEXT
```

**`ai_plans` table:**
```
id INTEGER PRIMARY KEY AUTOINCREMENT
record_id INTEGER (FK → bmi_records.id)
caloric_target TEXT
nutritional_focus TEXT
exercise_plan TEXT
weekly_schedule TEXT
generated_at TEXT
```

Implement these repository methods:
- `insertBmiRecord(BmiRecord record) → Future<int>`
- `getAllBmiRecords() → Future<List<BmiRecord>>`
- `getRecordById(int id) → Future<BmiRecord>`
- `insertAiPlan(AiPlan plan) → Future<int>`
- `getAiPlanByRecordId(int recordId) → Future<AiPlan?>`
- `deleteRecord(int id) → Future<void>`

### 2.2 User Profile Screen (`profile_screen.dart`)

A form screen for collecting user data needed for accurate BMR:
- Name (TextField)
- Age (Numeric TextField, range 10–120)
- Gender (Segmented control: Male / Female)
- Activity Level (Dropdown: Sedentary, Lightly Active, Moderately Active, Very Active)

Data saved to `user_profile` table. Riverpod `user_provider` exposes this globally.

If profile is incomplete when user tries to generate an AI plan, show a `SnackBar` prompting them to complete their profile first.

### 2.3 History Screen (`history_screen.dart`)

**Top Section — Line Chart (`history_chart_widget.dart`):**  
Use `fl_chart` `LineChart` widget. Plot BMI value (Y-axis) against date (X-axis) for last 30 records. Line color: teal `#00C6A2`. Show a horizontal dashed reference line at BMI 25 (Overweight threshold) in amber. Points are interactive — tapping a point scrolls the list below to that record.

**Bottom Section — Records List:**  
`ListView.builder` of `GlassCard` widgets. Each card shows:
- Date (formatted: `DD MMM YYYY`)
- BMI value in `Orbitron` font with category color
- Goal label (Lose / Maintain / Gain)
- Two icon buttons: View AI Plan (if exists) | Delete record (shows `AlertDialog` confirmation)

Empty state: a centered illustration with text "No records yet. Calculate your first BMI!" and a button that navigates to Calculator tab.

---

## SPRINT 3 — GEMINI AI INTEGRATION

### 3.1 API Key Security

Store the Gemini API key in a `.env` file at project root:
```
GEMINI_API_KEY=your_key_here
```

Load with `flutter_dotenv` at app startup in `main.dart`. Add `.env` to `.gitignore` immediately. Access via `dotenv.env['GEMINI_API_KEY']`.

### 3.2 Gemini Service (`gemini_service.dart`)

Endpoint: `POST https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={API_KEY}`

**Prompt Construction:**  
Build a structured, role-assigned prompt with this exact format:

```
You are NutriLogic AI, an expert clinical nutritionist and certified personal trainer. 
A user has provided their biometric data. Generate a precise, safe, and personalized 4-pillar wellness plan.

USER BIOMETRIC DATA:
- BMI: {bmi_value} ({bmi_category})
- BMR: {bmr} kcal/day
- TDEE: {tdee} kcal/day
- Goal: {user_goal}
- Age: {age}
- Gender: {gender}
- Activity Level: {activity_level}
- Unit Preference: {metric/imperial}

CRITICAL SAFETY RULE: If BMI > 30, recommend ONLY low-impact exercises (walking, swimming, cycling, chair yoga). Never suggest running or high-impact activities for obese users.

Respond ONLY in the following valid JSON format with no extra text:
{
  "caloric_target": {
    "daily_calories": NUMBER,
    "deficit_or_surplus": "string explaining adjustment",
    "meal_distribution": "string e.g. 30% breakfast, 35% lunch, 35% dinner"
  },
  "nutritional_focus": {
    "primary_macros": "string",
    "protein_grams": NUMBER,
    "carb_grams": NUMBER,
    "fat_grams": NUMBER,
    "key_foods": ["food1", "food2", "food3", "food4", "food5"],
    "foods_to_avoid": ["food1", "food2", "food3"]
  },
  "exercise_plan": {
    "primary_activity": "string",
    "secondary_activity": "string",
    "session_duration_minutes": NUMBER,
    "intensity": "Low/Moderate/High",
    "safety_note": "string specific to their BMI category"
  },
  "weekly_schedule": {
    "monday": "string",
    "tuesday": "string",
    "wednesday": "string",
    "thursday": "string",
    "friday": "string",
    "saturday": "string",
    "sunday": "string"
  },
  "motivational_insight": "string - one powerful, personalized sentence"
}
```

**HTTP Call:**
- Use `http` package `POST` request
- Set header: `Content-Type: application/json`
- Request body: `{"contents": [{"parts": [{"text": promptString}]}]}`
- Parse response: `response.body → jsonDecode → content[0].parts[0].text → jsonDecode again`
- Implement retry logic: if response fails (status != 200), retry once after 2 seconds
- Throw typed `GeminiException` on failure with the error message

### 3.3 AI Plan Provider (`ai_plan_provider.dart`)

Riverpod `StateNotifierProvider` with states: `AiPlanInitial`, `AiPlanLoading`, `AiPlanSuccess(AiPlan plan)`, `AiPlanError(String message)`.

`generatePlan(BmiResult result)` method:
1. Set state to `AiPlanLoading`
2. Call `GeminiService.generatePlan(prompt)`
3. Parse JSON response into `AiPlan` model
4. Save to database via `DatabaseRepository.insertAiPlan()`
5. Set state to `AiPlanSuccess`
6. On error: set state to `AiPlanError`

### 3.4 AI Plan Screen (`ai_plan_screen.dart`)

**Loading State:**  
Display the `AiPulseLoader` widget — a full-screen centered animation. Custom `CustomPainter` draws 3 concentric circles pulsing outward in teal, with "NutriLogic AI is analyzing..." text below in `DM Sans`. Use a `Lottie` animation for the brain/neural graphic.

**Success State — 4 Pillar Cards (`plan_pillar_card.dart`):**  
Each pillar is a `GlassCard` with:
- Icon (unique per pillar: flame for calories, leaf for nutrition, dumbbell for exercise, calendar for schedule)
- Pillar title in `Syne SemiBold`
- Content in `DM Sans Regular`

**Pillar 1 — Caloric Target:**  
Large numeric display of daily calories in `Orbitron Bold`. Below: deficit/surplus explanation + meal distribution.

**Pillar 2 — Nutritional Focus:**  
Macro breakdown shown as 3 horizontal progress bars (Protein / Carbs / Fat) with gram amounts. Key foods displayed as scrollable `Chip` widgets in teal. Foods to avoid in red chips.

**Pillar 3 — Exercise Plan:**  
Primary and secondary activities with intensity badge. Session duration. Safety note displayed in an amber warning card if BMI > 25.

**Pillar 4 — Weekly Schedule:**  
7-day grid, each day a small card. Active days (exercise) highlighted in teal. Rest days in muted color.

**Motivational Insight:**  
Full-width card at bottom with a quote-mark icon and the AI-generated personalized insight in italic `DM Sans`.

**Medical Disclaimer:**  
A non-dismissable footer `Container` at the very bottom of the scroll view in muted text:  
*"This plan is AI-generated for educational purposes only and is not a substitute for professional medical advice. Consult a healthcare provider before making significant dietary or exercise changes."*

**Action Buttons:**  
- "Save Plan" — saves to database (if not already saved), shows `SnackBar` confirmation
- "Recalculate" — pops back to Calculator screen

**Error State:**  
Centered error card with red icon, error message, and "Try Again" button that retries the API call.

---

## SPRINT 4 — POLISH, EDGE CASES & APK

### 4.1 Glass Card Widget (`glass_card.dart`)

Reusable widget used throughout the app:
- `BackdropFilter` with `ImageFilter.blur(sigmaX: 10, sigmaY: 10)`
- Background: `Color(0xFF121827).withOpacity(0.7)`
- Border: `Border.all(color: Color(0xFF00C6A2).withOpacity(0.15), width: 1)`
- `borderRadius: BorderRadius.circular(20)`
- Accepts `child` widget, optional `padding`, optional `onTap` for tappable variant

### 4.2 App Theme (`app_theme.dart`)

Define a complete `ThemeData.dark()` override:
- `scaffoldBackgroundColor: Color(0xFF0A0E1A)`
- `colorScheme` with primary teal, secondary blue
- `InputDecorationTheme` with filled dark backgrounds, teal focused border
- `ElevatedButtonTheme` with teal gradient (use `Ink` + `InkWell` or `DecoratedBox` wrapper)
- `CardTheme` with glass card styling
- `AppBarTheme` transparent, no elevation, with `Syne` font title

### 4.3 Animations & Transitions

- Screen transitions: `PageRouteBuilder` with `SlideTransition` (bottom-to-top for detail screens, fade for tab switches)
- BMI gauge needle: `Tween<double>` animating from 0 to actual BMI angle over 1200ms with `Curves.elasticOut`
- Plan cards: staggered `FadeTransition` + `SlideTransition` — each pillar fades in 150ms after the previous one
- History chart line draws itself: use `fl_chart`'s `minX/maxX` animation capability

### 4.4 Input Validation (`validators.dart`)

All validation must be real-time (on `onChanged`, not just on submit):
- Show inline error text below each field using `TextField`'s `errorText`
- Height (metric): must be 50–300 cm
- Weight (metric): must be 10–500 kg
- Height feet: 1–9; inches: 0–11
- Weight (imperial): 22–1100 lbs
- Age: 10–120 (required for BMR, collected in profile)
- Disable Calculate button if any field is invalid (use Riverpod state to drive `onPressed: null`)

### 4.5 No Internet / API Failure Handling

- Check connectivity before calling Gemini; if offline show `SnackBar`: "No internet connection. Please check your network."
- If a plan already exists in the database for a `record_id`, load from DB instead of calling API again (cache-first approach)
- All database operations wrapped in try-catch with error logging

### 4.6 APK Build Preparation

- Set `minSdkVersion 21` in `android/app/build.gradle`
- Enable R8/ProGuard shrinking in release mode
- Add internet permission to `AndroidManifest.xml`: `<uses-permission android:name="android.permission.INTERNET"/>`
- Create launcher icon using `flutter_launcher_icons` package — provide a teal circular icon with a DNA/brain graphic
- Set app name to "NutriLogic AI" in `AndroidManifest.xml` and `Info.plist`
- Run `flutter build apk --release` for final deliverable

---

## DATA FLOW SUMMARY

```
User Input (Calculator Screen)
        ↓
Riverpod bmi_provider validates & stores inputs
        ↓
bmi_calculator.dart computes BMI, BMR, TDEE → BmiResult model
        ↓
BmiResult saved to sqflite bmi_records table
        ↓
User taps "Generate AI Plan"
        ↓
ai_plan_provider checks DB for existing plan → if found, display immediately
        ↓ (if not found)
gemini_service.dart constructs structured prompt → POST to Gemini 2.5 Flash API
        ↓
JSON response parsed → AiPlan model
        ↓
AiPlan saved to sqflite ai_plans table (linked by record_id)
        ↓
AI Plan Screen renders 4 pillar cards with staggered animations
        ↓
History Screen reads all records from DB → renders chart + list
```

---

## RIVERPOD PROVIDERS REFERENCE

| Provider | Type | Responsibility |
|---|---|---|
| `userProfileProvider` | `StateNotifierProvider` | User name, age, gender, activity level |
| `unitPreferenceProvider` | `StateProvider<String>` | `'metric'` or `'imperial'` |
| `bmiInputProvider` | `StateNotifierProvider` | Height, weight, goal — raw inputs |
| `bmiResultProvider` | `StateNotifierProvider` | Computed `BmiResult` after calculation |
| `aiPlanProvider` | `StateNotifierProvider` | AI plan states: loading/success/error |
| `historyProvider` | `FutureProvider` | List of all `BmiRecord` from DB |
| `databaseProvider` | `Provider` | Singleton `DatabaseRepository` instance |

---

## KEY IMPLEMENTATION NOTES FOR COPILOT

1. **Never hardcode the Gemini API key** — always use `flutter_dotenv`
2. **The BMR formula requires age and gender** — always check `userProfileProvider` is populated before allowing AI plan generation
3. **Unit conversion must be bidirectional** — when user switches metric↔imperial, convert the currently displayed values in the text fields
4. **The weekly schedule JSON has day keys** — iterate over a fixed list `['monday', 'tuesday', ...]` to render them in correct order
5. **sqflite is not thread-safe for concurrent writes** — use a single `DatabaseRepository` singleton via Riverpod `Provider`
6. **The BMI gauge is a `CustomPainter`** — do not use any image; it must be drawn in code using `canvas.drawArc` for segments and `canvas.drawLine` for the needle
7. **Gemini response is nested** — the actual text is at `response['candidates'][0]['content']['parts'][0]['text']`
8. **`fl_chart` `LineChart` requires `FlSpot` list** — convert `BmiRecord` list to `List<FlSpot>` where X is the record index and Y is the BMI value
9. **Lottie animations go in `assets/animations/`** — reference a free neural/brain Lottie JSON from lottiefiles.com
10. **The medical disclaimer must appear on EVERY screen that shows AI output** — it is non-negotiable for ethical compliance

---

## DELIVERABLES CHECKLIST

- [ ] Flutter project initialized with all dependencies in `pubspec.yaml`
- [ ] Full dark theme implemented in `app_theme.dart`
- [ ] Onboarding flow (3 pages) with unit preference selection
- [ ] Bottom navigation with 4 tabs (Calculate, My Plan, History, Profile)
- [ ] Calculator screen with metric/imperial toggle and real-time validation
- [ ] BMI calculation engine (`bmi_calculator.dart`) with all WHO categories
- [ ] Animated semicircular BMI gauge (`CustomPainter`)
- [ ] sqflite database with all 3 tables and full CRUD repository
- [ ] Profile screen collecting age, gender, activity level
- [ ] Gemini 2.5 Flash API integration with structured JSON prompt
- [ ] AI plan screen with 4 animated pillar cards
- [ ] Medical disclaimer on AI plan screen
- [ ] History screen with `fl_chart` line chart and record list
- [ ] Cache-first plan loading (DB before API)
- [ ] Error and empty states for all screens
- [ ] Release APK generated
