# PairPlan

A two-person iOS app for sharing schedules. One partner invites the other,
both add events (mine / partner / shared), get reminders, optionally export to
iOS Calendar, and a widget shows what your partner is currently up to.

Built with SwiftUI + SwiftData + CloudKit. iOS 17+.

## Repo layout

```
PairPlan/              # iOS app target
  Models/              # SwiftData @Model types (Event, Pair)
  Services/            # ScheduleStore, NotificationScheduler, CalendarExporter, SharingCoordinator
  Views/               # SwiftUI views
  Resources/           # Assets, launch screen
  Info.plist
  PairPlan.entitlements
PairPlanWidget/        # WidgetKit extension (partner status)
PairPlanShared/        # Swift Package shared between app + widget (PartnerStatus, model helpers)
project.yml            # XcodeGen spec — generates PairPlan.xcodeproj
```

## Bootstrapping the Xcode project (on a Mac)

The repo intentionally does not commit an `.xcodeproj`. Generate it with
[XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
brew install xcodegen
cd /path/to/iphone-app
xcodegen generate
open PairPlan.xcodeproj
```

Then in Xcode:

1. Select the `PairPlan` target → Signing & Capabilities → set your team.
2. Update bundle IDs (`com.example.pairplan`, `com.example.pairplan.widget`)
   and the App Group (`group.com.example.pairplan`) and iCloud container
   (`iCloud.com.example.pairplan`) to ones owned by your team.
3. In CloudKit Dashboard, ensure the container exists and the schema deploys
   (it will after the first run that writes data).

## Running

- Two simulators signed into different iCloud accounts is the easiest way to
  test pair sync. (Simulator → Features → Apple ID.)
- Add the widget by long-pressing the home screen in the simulator.

## Submission checklist

- App icon (1024x1024) in `PairPlan/Resources/Assets.xcassets/AppIcon`.
- Screenshots for required device sizes.
- Privacy nutrition labels: collects name (CloudKit), calendar data (only if
  you tap export). No tracking.
- Review notes: explain the pair-invite flow and provide a demo invite link.
