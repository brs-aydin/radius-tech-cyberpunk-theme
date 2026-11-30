// Settings page shown in "Configure Desktop and Wallpaper"
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page
    property alias cfg_Title: titleField.text
    property alias cfg_Tag: tagField.text
    property alias cfg_ShowLog: showLog.checked

    QQC2.TextField {
        id: titleField
        Kirigami.FormData.label: "Title:"
        placeholderText: "RADIUS TECH"
        maximumLength: 24
    }
    QQC2.TextField {
        id: tagField
        Kirigami.FormData.label: "Tag:"
        placeholderText: "RD-OS"
        maximumLength: 12
    }
    QQC2.Label {
        text: "Shown as  " + (tagField.text || "RD-OS").toUpperCase() + " // user@host"
        opacity: 0.7
    }
    QQC2.CheckBox {
        id: showLog
        Kirigami.FormData.label: "Privacy:"
        text: "Show the live system log panel"
    }
}
