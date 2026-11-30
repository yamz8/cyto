import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

// A Material button whose caption stays readable on the accent, and whose
// corners follow the window radius (Material.roundedScale is not inherited).
Button {
    id: control
    Material.roundedScale: theme.radius
    font.pixelSize: theme.px(13)
    contentItem: Label {
        text: control.text
        font: control.font
        color: control.highlighted ? theme.accentForeground : theme.foreground
        opacity: control.enabled ? 1 : 0.38
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
