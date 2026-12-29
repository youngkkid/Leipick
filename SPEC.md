# Leipick · product specification

Independent, offline iPhone workshop for structured secondhand inspections. A user creates, names, edits and removes their own domain records. Detail routes: Checklist, Comparison, Offer. Settings includes the published HTTPS privacy policy with a bundled offline copy and persistent action milestones. No login, third-party SDK, remote routing or shipped sample data.

English. SwiftUI + MVVM. iOS 18 minimum with iPhone as target family. Data is encoded to an atomic JSON file in Application Support.

## Domain rules

**Condition checks:** Structure (30), Function (30), Completeness (15), Surface (10), Repairability (15) total 100. Only confirmed categories count.

**Comparison:** compare two user-entered finds side by side; if there is only one item, show its own clean benchmark explicitly. All price fields must use the same currency.

**Offer worksheet:** the suggested ceiling is max(0, clean comparable × verified score / 100 − repair estimate). This is a user-defined planning tool, not a market valuation.
