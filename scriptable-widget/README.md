# Daying Scriptable Widget

1. Create a new script in Scriptable named `DayingWidget`.
2. Replace its contents with `DayingWidget.js` from this folder.
3. Add a Scriptable widget to the iPad home screen and select `DayingWidget`.
4. Tap **«Твій день • Твій рух»** to open Daying at `daying://today`.

The widget works in local mode without a backend. To show the Worker status, set `workerURL` at the top of `DayingWidget.js` to the Worker's HTTPS base URL. Only `/health` is requested; private app data is not read or sent.
