// RD-OS desktop layout: thin, non-floating bottom panel + live HUD wallpaper
var panel = new Panel;
panel.location = "bottom";
panel.height = 30;
panel.floating = false;
panel.addWidget("org.kde.plasma.kickoff");
panel.addWidget("org.kde.plasma.pager");
panel.addWidget("org.kde.plasma.icontasks");
panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");

var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    // falls back to the static image if the HUD plugin isn't installed
    var hud = fileExists(userDataPath("data", "plasma/wallpapers/org.nightcity.hud/metadata.json")) ||
              fileExists("/usr/share/plasma/wallpapers/org.nightcity.hud/metadata.json");
    desktopsArray[j].wallpaperPlugin = hud ? "org.nightcity.hud" : "org.kde.image";
}
