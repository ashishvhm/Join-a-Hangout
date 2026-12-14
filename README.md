# PRAiGO — Join a Hangout

A small Flutter MVP for discovering and creating spontaneous campus hangouts. Built for the PRAiGO Senior Product Engineer take-home.

## Run locally

Requirements: Flutter stable (Dart 3.3+), Android Studio/Xcode or a configured desktop/browser target.

```bash
flutter pub get
flutter run
```

Run tests:

```bash
flutter test
```

Optional quality checks:

```bash
dart format lib test
flutter analyze
```

## What is included

* Feed of hangouts starting within the next six hours.
* Hangout cards show title, place, start time, capacity and spots remaining.
* Create flow with required-field validation, future date/time selection and capacity control.
* Join and leave actions update the feed immediately.
* Full hangouts cannot be joined; duplicate joins are rejected in the domain rules.
* Local persistence using Hive (`hive` + `hive\_flutter`); sample hangouts are seeded on first launch.
* Riverpod state management and a Clean Architecture-inspired feature structure.

## Architecture

```text
lib/
├── core/theme/                  # App theme
├── features/hangouts/
│   ├── domain/
│   │   ├── entities/             # Immutable Hangout entity
│   │   ├── repositories/         # Repository contract
│   │   └── usecases/             # Join/leave business rules
│   ├── data/
│   │   └── repositories/         # SharedPreferences implementation
│   └── presentation/
│       ├── providers/            # Riverpod controller/providers
│       ├── screens/
│       └── widgets/
└── main.dart
```

The UI depends on a Riverpod controller. The controller uses the repository contract, while join/leave invariants live in the domain layer. The local Hive repository can be replaced by a Supabase implementation without changing the UI or domain rules. The `HangoutAdapter` is handwritten, so code generation is not required.

## Product note

### First-screen user

A college student who has a little free time soon and wants to find a low-friction activity with other students on the same campus. The first screen prioritizes what is happening soon, where it is, when it starts and whether there is room.

### Deliberately left out

Profiles, direct messaging, payments, maps, recommendations, push notifications, photo uploads, moderation tooling and multi-campus discovery. These would add complexity before validating the core behavior: can a student quickly find and commit to a nearby hangout?

### First-week metric

**Feed-to-join conversion:** the percentage of hangout detail/card impressions that result in a successful join. It measures whether the feed is showing relevant, actionable plans rather than just attracting browsing. In a real deployment, I would instrument impressions and successful joins with event analytics and segment by time-to-start.

### Biggest risk and one mitigation

**No-shows** can make spontaneous plans feel unreliable, especially when a hangout has limited capacity. A lightweight mitigation is a one-tap attendance confirmation shortly before start time, with an automatic release of the spot if the attendee does not confirm. For a campus launch, I would also keep the first version restricted to verified campus email accounts and provide a report/block flow before broad rollout.

## Assumptions and trade-offs

* This is a single-device/local-demo experience, not a multi-user backend. The local user identity is a fixed demo ID (`local-user`).
* Hive is suitable for fast local persistence in this take-home, not concurrent multi-user transactional data. A production implementation should use Supabase/Postgres with an atomic capacity check (transaction/RPC) to prevent race conditions when multiple students join at once.
* The feed shows items from five minutes ago through six hours ahead so a hangout that is just starting remains visible briefly.
* Capacity includes the host in the displayed total, matching the creation form copy. The demo does not separately model host identity.



## Hive storage details

* `main.dart` initializes Hive, registers `HangoutAdapter`, opens the typed `hangouts` box and injects it through Riverpod.
* `HangoutAdapter` serializes the `Hangout` domain entity to Hive fields. It is handwritten, so no `build\_runner` step is needed.
* `LocalHangoutRepository` reads and writes `Hangout` objects in the box.
* The `Hangout` entity remains independent of Hive; storage concerns stay in the data layer.

If you change the adapter's persisted field layout after shipping data, preserve existing field IDs or write a migration. Do not casually reuse `typeId: 1` for another model.

