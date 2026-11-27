// Memory (added 2026-11-27): unload background tabs instead of swapping.
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("zen.tab-unloader.enabled", true);
user_pref("zen.tab-unloader.timeout-minutes", 30);
// Allows chrome/userChrome.css (used for wallpaper colours).
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
