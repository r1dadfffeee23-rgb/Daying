# Daying Scriptable Widget

1. Publish the `web/` folder to an HTTPS static host.
2. In `DayingWidget.js`, replace `openURL` with the published Daying web app URL, including `/#day`.
3. Create a script in Scriptable named `DayingWidget` and paste the file contents.
4. Add a Scriptable widget to the iPad home screen and select `DayingWidget`.
5. Tap **«Твій день • Твій рух»** to open the Daying web app.

The widget works without a backend. To show the AI Worker status, also set `workerURL` at the top of `DayingWidget.js`. Only `/health` is requested; private app data is not read or sent.

The PWA itself can also be added to the iPad home screen through Safari's **Share → Add to Home Screen** menu.
