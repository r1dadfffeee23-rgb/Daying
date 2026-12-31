# Daying
my day—my way

MVP особистого простору для iPad: нотатки, щоденний рух, фінанси та AI-генерація коду для віджетів.

## Структура

- `Daying/` — SwiftUI та SwiftData-код додатка.
- `Daying.xcodeproj/` — проєкт для Xcode.
- `cloudflare-worker/` — захищений AI endpoint на Cloudflare Workers.
- `scriptable-widget/` — міні-віджет для домашнього екрана iPad.
- `docs/ARCHITECTURE.md` — потоки даних і рішення безпеки.

## iPad-додаток

1. Відкрий `Daying.xcodeproj` у Xcode 15 або новішому.
2. Вибери свою команду розробника й за потреби зміни `PRODUCT_BUNDLE_IDENTIFIER`.
3. Запусти на iPad. Deployment target — iOS/iPadOS 17.0.

Додаток зберігає нотатки, записи здоров'я й витрати локально через SwiftData. Інтерфейс використовує темний фон, неоновий зелений акцент, gradients, shadows і glow для 3D-ілюзії.

У вкладці **AI Studio** вкажи HTTPS-адресу Cloudflare Worker і API key. Ключ зберігається в Keychain, а не в коді чи UserDefaults.

## Cloudflare Worker

Дивись [cloudflare-worker/README.md](cloudflare-worker/README.md).

Коротко:

```bash
cd cloudflare-worker
npm test
npx wrangler@latest login
npx wrangler@latest secret put DAYING_API_KEY
npx wrangler@latest deploy
```

Після деплою скопіюй базову HTTPS-адресу Worker і вкажи її в AI Studio разом із тим самим API key.

## Scriptable-віджет

Дивись [scriptable-widget/README.md](scriptable-widget/README.md).

Скрипт відкриває додаток за адресою `daying://today`, коли ти натискаєш **«Твій день • Твій рух»**. За бажанням можна вказати `workerURL` на початку `DayingWidget.js`, щоб віджет показував статус Worker.

## Приватність

- Нотатки, здоров'я й фінанси не надсилаються до Cloudflare.
- Worker отримує лише текст запиту для генерації SwiftUI-коду.
- Scriptable-віджет не читає приватні дані додатка; optional health check передає лише запит до `/health`.
- Секрети не комітяться: `.dev.vars`, `.wrangler/` і `node_modules/` внесені в `.gitignore`.

## Перевірка

```bash
cd cloudflare-worker
npm test
node --check src/index.js
cd ..
node --input-type=module --check < scriptable-widget/DayingWidget.js
```

Swift-код і Xcode-проєкт не компілювалися в Linux sandbox, бо там немає Xcode. Збірку варто перевірити в Xcode на macOS.
