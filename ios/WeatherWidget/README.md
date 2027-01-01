# iOS home-screen widget

The widget's code is in `WeatherWidget.swift`, but iOS widgets live in their
own app extension target, which has to be added in Xcode once. The Flutter
side (`lib/features/home_widget/`) already saves the data and asks the widget
to reload.

1. Open `ios/Runner.xcworkspace` in Xcode.
2. **File › New › Target… › Widget Extension.** Name it `WeatherWidget`.
   Untick "Include Live Activity" and "Include Configuration App Intent".
   Choose **Activate** when asked about the scheme.
3. Xcode creates a `WeatherWidget` folder with sample files. Delete its
   generated Swift files and add `ios/WeatherWidget/WeatherWidget.swift`
   (this file's neighbour) to the `WeatherWidget` target instead.
4. Set the extension's **Minimum Deployments** to iOS 17 or later (it uses
   `containerBackground`).
5. Add the **App Groups** capability to *both* the `Runner` and the
   `WeatherWidget` targets, with the group `group.com.example.weatherApp`.
   If you change the bundle ID, change the group in
   `HomeWidgetDataSource.iOSAppGroup` and `WeatherWidget.swift` to match.
6. Build and run the app once, then add the widget from the home screen.

Without these steps the app still builds and runs; there is just no widget
on iPhone.
