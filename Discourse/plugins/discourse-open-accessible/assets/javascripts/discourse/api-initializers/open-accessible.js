import { apiInitializer } from "discourse/lib/api";
import getURL from "discourse-common/lib/get-url";
import I18n from "discourse-i18n";

const WIDGET_VERSION = "1.0.0";

const WIDGET_FILES = {
  en: "widget.js",
  es: "es-widget.js",
  fr: "fr-widget.js",
  de: "de-widget.js",
  ko: "ko-widget.js",
};

const PANEL_LANGS = [
  "en",
  "es",
  "fr",
  "de",
  "pt",
  "it",
  "zh",
  "ja",
  "ko",
  "ru",
  "ar",
  "tr",
  "nl",
  "pl",
  "cs",
  "uk",
];

const POSITIONS = new Set(["bottom-right", "bottom-left", "top-right", "top-left"]);

function panelLanguage(choice) {
  if (choice && choice !== "auto" && PANEL_LANGS.includes(choice)) {
    return choice;
  }

  const raw =
    (I18n && typeof I18n.currentLocale === "function" && I18n.currentLocale()) ||
    (I18n && I18n.locale) ||
    document.documentElement.lang ||
    "en";
  const base = String(raw).toLowerCase().replace("_", "-").split("-")[0];
  return PANEL_LANGS.includes(base) ? base : "en";
}

function accentColor(value) {
  const color = String(value || "").trim();
  return /^#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(color)
    ? color
    : "#0f6b5c";
}

function forumApiBase() {
  try {
    const url = getURL("/open-accessible");
    if (url) {
      return String(url).replace(/\/$/, "");
    }
  } catch (e) {
    // The widget falls back to the same path below.
  }
  return "/open-accessible";
}

export default apiInitializer((api) => {
  const siteSettings =
    api.container.lookup("service:site-settings") ||
    api.container.lookup("site-settings:main");

  if (!siteSettings || !siteSettings.open_accessible_enabled) {
    return;
  }

  if (window.__oaWidgetLoaded || document.getElementById("oa-widget-script")) {
    return;
  }

  const lang = panelLanguage(siteSettings.open_accessible_language);
  const config = {
    discourse: true,
    apiBase: forumApiBase(),
    position: POSITIONS.has(siteSettings.open_accessible_position)
      ? siteSettings.open_accessible_position
      : "bottom-right",
    accent: accentColor(siteSettings.open_accessible_accent),
    lang,
  };

  if (siteSettings.open_accessible_branding === false) {
    config.branding = false;
  }

  window.__oaWidgetConfig = config;
  document.documentElement.classList.add("oa-discourse");

  const file = WIDGET_FILES[lang] || "widget.js";
  const script = document.createElement("script");
  script.id = "oa-widget-script";
  script.async = true;
  script.src = `${getURL(`/plugins/discourse-open-accessible/${file}`)}?v=${WIDGET_VERSION}`;
  script.addEventListener("error", () => script.remove());
  document.body.appendChild(script);

  api.onPageChange(() => {
    if (typeof window.__oaWidgetApply === "function") {
      window.__oaWidgetApply();
    }
  });
});
