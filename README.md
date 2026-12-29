# Leipick

Open Leipick.xcodeproj in Xcode. Select the Leipick scheme and an iPhone simulator; run or test. For a signed archive, select the owner’s team. No signing identity is bundled.

All functionality stays on-device. Review Privacy policy under Settings. See SPEC.md and QA.md.

In Leipick/PolicyConfiguration.plist, set PublisherPrivacyHTTPS to a verified publisher policy URL when available. It is intentionally empty now. Settings shows the bundled privacy page offline; only a configured HTTPS host is allowed. Release has no demo data. Debug offers an optional example; previews use isolated temporary storage.
