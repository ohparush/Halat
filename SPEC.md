# Halat App - Product Specification

> **Halat** (חל"ת) — A mobile activity tracker for unpaid time off.
> Track exercise, learning, job hunting, travel, and personal growth in one place.

---

## 1. Overview

### 1.1 Purpose
Halat helps users track and stay accountable to their goals during unpaid time off. It provides a unified dashboard across seven life sections, with daily logging, weekly goals, streak tracking, and a shared calendar view.

### 1.2 Target Platform
- **Primary development**: Android (emulator on Windows)
- **Future deployment**: iOS via cloud Mac / CI pipeline (`flutter build ipa`)

### 1.3 Tech Stack
| Component | Choice |
|---|---|
| Framework | Flutter |
| State Management | Riverpod |
| Local Database | sqflite |
| Calendar | table_calendar |
| Charts | fl_chart (Phase 2+) |
| Preferences | shared_preferences |

### 1.4 Language & Theme
- **Language**: English only (MVP). Hebrew/RTL support deferred to a future phase.
- **Theme**: Material 3 with a color seed. Light mode only for MVP.
- **Section Identity**: Each of the 7 sections has a distinct color and icon.

---

## 2. Information Architecture

### 2.1 Navigation Structure
**Bottom Navigation Bar — 4 tabs:**

```
[ Dashboard ]  [ Sections ]  [ Calendar ]  [ Settings ]
```

- **Dashboard**: Home screen with combined-view activity cards
- **Sections**: List of all 7 sections for direct access
- **Calendar**: Filterable cross-section calendar view
- **Settings**: Goals management, notification config, preferences

### 2.2 The Seven Sections

| # | Section | Color | Icon | Phase |
|---|---|---|---|---|
| 1 | Exercise | Green | Dumbbell / Fitness | Phase 1 |
| 2 | AI Education | Purple | Brain / Chip | Phase 1 |
| 3 | Job Hunting | Blue | Briefcase | Phase 2 |
| 4 | Travel | Orange | Airplane | Phase 2 |
| 5 | Reading | Amber | Book | Phase 2 |
| 6 | Languages | Teal | Translate / Globe | Phase 2 |
| 7 | Learning | Indigo | Lightbulb | Phase 2 |

---

## 3. User Flows

### 3.1 Usage Patterns
The app supports three modes of use throughout the day:
- **Morning**: Open dashboard to see the day's goals and plan
- **During the day**: Quick-log activities right after completing them
- **Evening**: Review daily summary — what was accomplished, what was missed

### 3.2 Dashboard Flow
```
App Open
  └─> Dashboard (home tab)
        ├─> See 7 section cards, each showing:
        │     - Today's logged activity status
        │     - Weekly progress ring (e.g. "2/3 swims")
        │     - 7-day streak dots
        │
        ├─> Tap a section card
        │     └─> Navigate to full section screen (log form + history)
        │
        ├─> Tap FAB (+)
        │     └─> Bottom sheet: smart defaults
        │           - Shows most common activities (e.g. "Swim 45min")
        │           - One-tap to log with defaults
        │           - Option to customize before saving
        │
        └─> Evening: Daily Summary popup
              - List of accomplished activities
              - List of missed/unlogged sections
              - Quick-log links for each missed item
```

### 3.3 Logging Flow (via FAB)
```
Tap FAB (+)
  └─> Bottom sheet appears
        ├─> Smart defaults shown (most frequent activities)
        │     └─> One tap → activity logged → confirmation → sheet closes
        │
        └─> "Customize" option
              └─> Section picker → section-specific mini form → Save
```

### 3.4 Logging Flow (via Section Screen)
```
Tap section card on Dashboard (or select from Sections tab)
  └─> Section screen opens
        ├─> Current goals displayed at top
        ├─> "Log Activity" form (section-specific fields)
        ├─> This week's history list
        └─> Save → return to section screen with updated data
```

### 3.5 Weekly Goal Review Flow
```
Weekly prompt (e.g. Sunday evening notification)
  └─> Open app → Settings or dedicated review screen
        ├─> See last week's goal completion per section
        ├─> Adjust goals for coming week
        └─> Save → goals updated
```

### 3.6 Calendar Flow
```
Calendar tab
  └─> Monthly calendar grid with color-coded dots per section
        ├─> Filter chips at top (toggle sections on/off)
        ├─> Tap a day
        │     └─> Day detail view: list of all activities logged that day
        └─> Navigate months with arrows
```

---

## 4. Screen Specifications

### 4.1 Dashboard Screen
- **AppBar**: "Halat" title
- **Body**: Scrollable list of 7 section cards
  - Each card displays:
    - Section icon + name (with section color)
    - Progress ring showing weekly goal progress (e.g. "2/3")
    - 7-day streak dots (filled = logged, empty = missed)
    - Today's status indicator (logged / not yet)
  - Tap → navigates to section screen
- **FAB**: Floating action button (+) for quick-add
- **Daily Summary**: Triggered in the evening (popup/dialog)
  - Shows accomplished activities grouped by section
  - Shows missed sections with quick-log buttons

### 4.2 Sections Screen
- **Body**: List/grid of all 7 sections
  - Each item: icon, name, color, brief status (e.g. "2/3 this week")
  - Tap → navigates to section screen

### 4.3 Calendar Screen
- **Filter bar**: Horizontal scroll of section chips (toggleable)
- **Calendar**: Monthly grid (table_calendar)
  - Days show color-coded dots for sections with logged activities
  - Selected day highlights
- **Day detail panel**: Below calendar, shows activities for selected day

### 4.4 Settings Screen
- **Goals Management**: Edit weekly goals per section
- **Notifications**: Configure daily summary notification time
- **About**: App version, future: language toggle, theme toggle, export

---

## 5. Section Specifications

### 5.1 Exercise (Phase 1)

**Data Model: `ExerciseActivity`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| date | DateTime | Date/time of activity |
| exerciseType | String | Type of exercise |
| duration | int | Duration in minutes |
| notes | String? | Optional notes |

**Exercise Types (predefined):**
- Swimming, Cycling, Running, Gym, Walking, Yoga
- User can add custom types

**Goal Model:**
- Target: count per week per type (e.g. "3 swims/week") or total duration (e.g. "150 min/week")

**Section Screen:**
- Goals summary at top
- Log form: type dropdown + duration slider/input + optional notes
- This week's activity list (grouped by day)
- Weekly progress indicators

---

### 5.2 AI Education (Phase 1)

**Data Model: `AIEducationActivity`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| date | DateTime | Date/time of session |
| topic | String | AI topic (LLMs, CV, NLP, etc.) |
| duration | int | Duration in minutes |
| notes | String? | Session notes |

**Data Model: `AIArticle`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| url | String | Article URL |
| title | String | Article title |
| summary | String | Summary (auto-fetched or manual) |
| personalNotes | String? | User's thoughts and references |
| dateAdded | DateTime | When the article was saved |
| topic | String | Related AI topic |

**Topics (predefined):**
- LLMs, Computer Vision, NLP, Reinforcement Learning, MLOps, General AI
- User can add custom topics

**Goal Model:**
- Target: hours per week (e.g. "5 hours/week")

**Section Screen:**
- Goals summary at top
- Log form: topic dropdown + duration + notes
- Article library: list of saved articles with URL, summary, notes
  - Add article: paste URL → auto-fetch title/summary → edit → save
  - View/edit article: summary + personal notes + references
- This week's session list

---

### 5.3 Job Hunting (Phase 2)

**Data Model: `JobApplication`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| company | String | Company name |
| role | String | Job title/role |
| status | Enum | Pipeline stage |
| dateAdded | DateTime | When first tracked |
| lastUpdated | DateTime | Last status change |
| notes | String? | General notes |

**Pipeline Stages:**
```
Interested → Applied → Interview → Offer → Accepted / Rejected
```

**Data Model: `JobMeeting`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| applicationId | String | Linked job application |
| date | DateTime | Meeting date |
| type | String | Call, interview, networking, etc. |
| notes | String? | Meeting notes and outcomes |

**Section Screen:**
- Pipeline kanban or grouped list view
- Company detail view with meetings timeline
- Log meeting form
- Weekly activity summary

---

### 5.4 Travel (Phase 2)

**Data Model: `Trip`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| destination | String | Destination name |
| startDate | DateTime | Trip start date |
| endDate | DateTime | Trip end date |
| itinerary | String | High-level plan/notes |

**Section Screen (MVP):**
- List of trips (upcoming + past)
- Add trip form: destination, dates, itinerary text
- Trips visible on Calendar screen as date ranges

**Future Enhancements:**
- Detailed day-by-day planning
- Photo gallery per trip
- Accommodation tracking
- Travel journal

---

### 5.5 Reading (Phase 2)

**Data Model: `Book`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| title | String | Book title |
| author | String | Author name |
| summary | String | Book summary (fetched from web) |
| dateStarted | DateTime? | When reading started |
| dateCompleted | DateTime? | When finished |
| rating | int? | 1-5 star rating |
| review | String? | Personal review/thoughts |
| status | Enum | to_read, reading, completed |

**Section Screen:**
- Book list with status tabs (Reading / Completed / To Read)
- Add book: title + author → auto-fetch summary
- Book detail: summary, dates, rating, review
- Goal: books per month or reading sessions per week

---

### 5.6 Languages (Phase 2)

**Data Model: `LanguageActivity`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| date | DateTime | Date/time of session |
| language | String | Language being studied |
| skill | String | speaking, reading, writing, listening |
| duration | int | Duration in minutes |
| notes | String? | Session notes |

**Section Screen:**
- Log form: language, skill area, duration, notes
- Progress by language and skill area
- Goal: hours per week per language

---

### 5.7 Learning (Phase 2)

**Data Model: `LearningActivity`**
| Field | Type | Description |
|---|---|---|
| id | String (UUID) | Unique identifier |
| date | DateTime | Date/time of session |
| duration | int | Duration in minutes |
| description | String | Free-text description of what was learned |

**Section Screen:**
- Simple daily log list
- Log form: duration + free-text description
- Goal: hours per week

---

## 6. Shared Data Interface

All section activities implement a shared interface for cross-section features (dashboard, calendar, notifications):

```dart
abstract class TrackableActivity {
  String get id;
  DateTime get date;
  String get sectionKey;     // "exercise", "ai_education", etc.
  String get displayTitle;   // Human-readable summary for calendar/dashboard
  int? get durationMinutes;  // Nullable for non-time-based activities
}
```

---

## 7. Notifications

### Daily Summary Notification
- **Trigger**: Configurable time (default: 8:00 PM)
- **Content**: Summary of the day's activities
  - What was accomplished (with section icons)
  - What sections had no activity logged
- **Actions**: Deep links to log missed activities
- **Implementation**: `flutter_local_notifications` package

---

## 8. Phasing Plan

### Phase 1 — MVP
- [ ] Flutter project setup + folder structure
- [ ] Riverpod setup
- [ ] sqflite database service
- [ ] Shared `TrackableActivity` interface
- [ ] Dashboard screen with 7 section cards
- [ ] FAB quick-add with smart defaults
- [ ] Exercise section (full: log, goals, history)
- [ ] AI Education section (full: log, article library, goals)
- [ ] Sections list screen
- [ ] Calendar screen (filterable, cross-section)
- [ ] Settings screen (goals, notification time)
- [ ] Daily summary notification
- [ ] Bottom navigation (4 tabs)

### Phase 2 — Remaining Sections
- [ ] Job Hunting (pipeline, meetings)
- [ ] Travel (trips, calendar integration)
- [ ] Reading (book tracker, ratings)
- [ ] Languages (time-based logging)
- [ ] Learning (free-form log)
- [ ] Weekly goal review flow

### Phase 3 — Enhancements
- [ ] Hebrew/RTL support + language toggle
- [ ] Dark mode + theme toggle
- [ ] Data export (JSON/CSV)
- [ ] Trend charts and analytics (fl_chart)
- [ ] Cloud backup (Google Drive / iCloud)
- [ ] Travel: planning, photos, journal
- [ ] Smart defaults learning from usage patterns
- [ ] iOS build and App Store deployment

---

## 9. Folder Structure

```
lib/
├── main.dart
├── app.dart
├── theme/
│   └── app_theme.dart
├── core/
│   ├── constants/
│   │   └── section_config.dart        # Section colors, icons, keys
│   ├── models/
│   │   └── trackable_activity.dart    # Shared interface
│   └── services/
│       ├── database_service.dart
│       └── notification_service.dart
├── features/
│   ├── dashboard/
│   │   ├── screens/
│   │   │   └── dashboard_screen.dart
│   │   └── widgets/
│   │       ├── activity_card.dart
│   │       ├── progress_ring.dart
│   │       ├── streak_dots.dart
│   │       └── daily_summary_dialog.dart
│   ├── sections/
│   │   └── screens/
│   │       └── sections_list_screen.dart
│   ├── exercise/
│   │   ├── models/
│   │   │   ├── exercise_activity.dart
│   │   │   └── exercise_goal.dart
│   │   ├── providers/
│   │   │   └── exercise_provider.dart
│   │   ├── screens/
│   │   │   └── exercise_screen.dart
│   │   └── widgets/
│   │       └── exercise_log_form.dart
│   ├── ai_education/
│   │   ├── models/
│   │   │   ├── ai_education_activity.dart
│   │   │   ├── ai_article.dart
│   │   │   └── ai_education_goal.dart
│   │   ├── providers/
│   │   │   └── ai_education_provider.dart
│   │   ├── screens/
│   │   │   ├── ai_education_screen.dart
│   │   │   └── article_detail_screen.dart
│   │   └── widgets/
│   │       ├── ai_log_form.dart
│   │       └── article_list.dart
│   ├── calendar/
│   │   ├── screens/
│   │   │   └── calendar_screen.dart
│   │   └── widgets/
│   │       └── day_detail_panel.dart
│   ├── settings/
│   │   ├── screens/
│   │   │   └── settings_screen.dart
│   │   └── providers/
│   │       └── settings_provider.dart
│   └── quick_add/
│       └── widgets/
│           └── quick_add_sheet.dart
└── shared/
    └── widgets/
        └── section_icon.dart
```

---

## 10. Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  sqflite: ^2.3.0
  path: ^1.9.0
  table_calendar: ^3.0.9
  fl_chart: ^0.68.0
  shared_preferences: ^2.2.2
  uuid: ^4.2.1
  flutter_local_notifications: ^17.0.0
  intl: ^0.19.0
```
