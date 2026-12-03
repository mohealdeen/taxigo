# TaxiGo Passenger

## تشغيل تطبيق الراكب على Windows

ثبّت Flutter 3.41.9 وGit وChrome، ثم افتح PowerShell في VS Code وشغّل الأوامر التالية في مجلد عمل فارغ.

```powershell
git clone --branch feat/phase-1-foundation --single-branch https://github.com/mohealdeen/taxigo.git
Set-Location .\taxigo\taxigo
flutter pub get --enforce-lockfile
flutter run -d chrome --web-port 7350
```

إذا كان المستودع مفتوحاً بالفعل في VS Code، ابدأ من جذر المستودع باستخدام الأوامر التالية.

```powershell
git switch feat/phase-1-foundation
git pull --ff-only
Set-Location .\taxigo
flutter pub get --enforce-lockfile
flutter run -d chrome --web-port 7350
```

يتيح الحساب التجريبي `passenger@example.com` وكلمة المرور `TaxiGoDemo1` الدخول من تبويب الحساب. تستطيع أيضاً حجز رحلة كزائر. تحتفظ نسخة المتصفح بالسجل والعناوين المحفوظة وطريقة الدفع على نفس عنوان الموقع والمنفذ. الحسابات التي تُنشئها في المحاكاة تبقى في ذاكرة الجلسة.

## Maps and data

The default build works offline after its local assets load. Flutter Map handles pan, zoom, map taps, markers and polylines. The bundled light and dark atlases, bilingual address gazetteer, routable street graph, vehicle illustrations and driver portrait are original demo assets. Search accepts a free-form name paired with a manually placed pin. Streets outside the sample district have no offline basemap. Paths outside its road graph are schematic estimates.

Geoapify was chosen as the optional OSM-compatible service because it supplies raster tiles, autocomplete, reverse geocoding and driving routes under a single provider. The app does not send autocomplete to public Nominatim or download public OSM tiles for offline use. To enable the adapter, supply your own origin-restricted browser key to `flutter run` with `--dart-define=GEOAPIFY_KEY=YOUR_KEY`. Browser keys are visible to clients. Observe the provider's plan and rate limits. Queries are debounced and a provider failure switches the session to the bundled simulator. Live tiles display linked attribution. [Geoapify documentation](https://apidocs.geoapify.com/) · [OpenStreetMap copyright](https://www.openstreetmap.org/copyright)

Device location uses Geolocator and needs user permission and either HTTPS or localhost on web. Nearby cars, matching, tracking, fares, payments, driver identity, authentication, messages and receipts are simulated. Sharing copies a trip summary to the actual system clipboard. Phone and safety screens explain the limits of the demo.

## Local verification

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub --no-web-resources-cdn
```
