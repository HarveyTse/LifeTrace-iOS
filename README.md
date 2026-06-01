# LifeTrace

LifeTrace is an early-stage, local-first iOS app for private life logging, quick daily records, and personal timelines.

The project is built with SwiftUI and SwiftData. The current direction is simple: keep personal records on device, avoid accounts and backend servers, and make it easy to record small daily events without turning the app into a social product or cloud service.

## Current scope

- Quick check-ins for daily habits and small records
- A Today page with a lightweight personal timeline
- Editable local records with title, time, notes, tags, and privacy state
- SwiftData-based local persistence
- Privacy lock and private-record behavior
- Optional local location capture for future footprint views
- Native-first SwiftUI interface patterns

## Why this project exists

Most personal data tools quickly become either cloud services, social products, or productivity dashboards. LifeTrace explores a smaller and more private direction: a local-first iOS app for personal memory, life records, and daily traces.

The project is also a practical place to maintain reusable SwiftUI patterns around:

- local-first personal data models;
- timeline and record editing workflows;
- privacy-first app behavior;
- native iOS interaction design;
- lightweight project QA and design-system documentation.

## Status

This is an early-stage project and is actively maintained by a solo developer. APIs and UI details may change as the app evolves.

## Tech stack

- Swift
- SwiftUI
- SwiftData
- LocalAuthentication
- CoreLocation

## Development principles

- Local-first by default
- No account requirement
- No backend dependency for the core app
- Native iOS behavior before custom UI
- Clear project standards for UI, QA, and architecture decisions

## Repository structure

```text
LifeTrace/
  Models/          SwiftData models
  Views/           SwiftUI screens and components
  Services/        Local privacy/location/default-data services
  DesignSystem/    Tokens and shared UI styling
ProjectOS/         Project standards, QA checklists, and architecture notes
```

## License

MIT License.
