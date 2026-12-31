const workerURL = "";
const openURL = "https://YOUR-DAYING-SITE.example/#day";

const getStatus = async () => {
  if (!workerURL) {
    return "Local mode";
  }
  try {
    const request = new Request(`${workerURL.replace(/\/$/, "")}/health`);
    const data = await request.loadJSON();
    return data.ok ? "AI worker online" : "Local mode";
  } catch {
    return "Local mode";
  }
};

const createWidget = (dateText, statusText) => {
  const background = new Color("#090D0B");
  const accent = new Color("#8CFF59");
  const widget = new ListWidget();
  widget.url = openURL;
  widget.setPadding(10, 10, 10, 10);

  const container = widget.addStack();
  container.layoutVertically();
  container.backgroundColor = background;
  container.cornerRadius = 18;

  const header = container.addStack();
  header.layoutHorizontally();
  header.spacing = 6;
  header.addText("🟢").font(Font.regularSystemFont(14));
  header.addText("DAYING").font(Font.boldSystemFont(14)).textColor(accent);

  container.addSpacer(8);
  container.addText(dateText).font(Font.regularSystemFont(13)).textColor(Color.white());
  container.addSpacer(4);
  container.addText("Твій день • Твій рух").font(Font.boldSystemFont(20)).textColor(Color.white());
  container.addSpacer(8);
  container.addText(statusText).font(Font.regularSystemFont(12)).textColor(Color.gray());
  container.addSpacer(12);

  const button = container.addStack();
  button.layoutHorizontally();
  button.backgroundColor = accent;
  button.cornerRadius = 12;
  button.addText("  ⚡️ Відкрити Daying  ").font(Font.boldSystemFont(14)).textColor(Color.black());
  container.addSpacer();

  return widget;
};

const main = async () => {
  const formatter = new DateFormatter();
  formatter.useMediumDateStyle();
  const dateText = formatter.string(new Date());
  const statusText = await getStatus();
  const widget = createWidget(dateText, statusText);
  if (config.runsInApp) {
    await widget.presentMedium();
  } else {
    Script.setWidget(widget);
  }
  Script.complete();
};

await main();
