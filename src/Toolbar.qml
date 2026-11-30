import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// Axes, gate tools, and the switches for compensation and statistics.
Rectangle {
    id: root
    property bool statsVisible: false
    signal toggleStats()
    signal editCompensation()
    signal showHelp()

    implicitHeight: 52
    color: theme.background
    Material.roundedScale: theme.radius

    readonly property var scaleNames: [qsTr("Linear"), qsTr("Log"), qsTr("Arcsinh")]
    readonly property bool enabledAxes: backend.samples.length > 0

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: theme.colors.selection
    }

    component AxisLabel: Label {
        color: theme.colors.muted
        font.pixelSize: theme.px(12)
        font.bold: true
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 8
        spacing: 6

        AxisLabel { text: "X" }
        ComboBox {
            Material.roundedScale: theme.radius
            id: xBox
            Layout.fillWidth: true
            Layout.preferredWidth: 190
            Layout.maximumWidth: 190
            Layout.minimumWidth: 104
            enabled: root.enabledAxes
            model: backend.channelNames
            currentIndex: backend.channels.indexOf(backend.xChannel)
            onActivated: (index) => backend.xChannel = backend.channels[index]
            ToolTip.visible: hovered && !popup.visible
            ToolTip.delay: 600
            ToolTip.text: qsTr("X axis channel (X, Shift + X)")
        }
        ComboBox {
            Material.roundedScale: theme.radius
            Layout.fillWidth: true
            Layout.preferredWidth: 112
            Layout.maximumWidth: 112
            Layout.minimumWidth: 88
            enabled: root.enabledAxes
            model: root.scaleNames
            currentIndex: backend.xScale
            onActivated: (index) => backend.xScale = index
            ToolTip.visible: hovered && !popup.visible
            ToolTip.delay: 600
            ToolTip.text: qsTr("X axis scale (L)")
        }

        Item { Layout.preferredWidth: 6 }
        AxisLabel { text: "Y"; opacity: backend.histogram ? 0.35 : 1 }
        ComboBox {
            Material.roundedScale: theme.radius
            Layout.fillWidth: true
            Layout.preferredWidth: 190
            Layout.maximumWidth: 190
            Layout.minimumWidth: 104
            enabled: root.enabledAxes && !backend.histogram
            model: backend.channelNames
            currentIndex: backend.channels.indexOf(backend.yChannel)
            onActivated: (index) => backend.yChannel = backend.channels[index]
            ToolTip.visible: hovered && !popup.visible
            ToolTip.delay: 600
            ToolTip.text: qsTr("Y axis channel (Y, Shift + Y)")
        }
        ComboBox {
            Material.roundedScale: theme.radius
            Layout.fillWidth: true
            Layout.preferredWidth: 112
            Layout.maximumWidth: 112
            Layout.minimumWidth: 88
            enabled: root.enabledAxes && !backend.histogram
            model: root.scaleNames
            currentIndex: backend.yScale
            onActivated: (index) => backend.yScale = index
            ToolTip.visible: hovered && !popup.visible
            ToolTip.delay: 600
            ToolTip.text: qsTr("Y axis scale (Shift + L)")
        }
        IconButton {
            kind: "swap"
            checkable: false
            enabled: root.enabledAxes && !backend.histogram
            tip: qsTr("Swap the axes (S)")
            onClicked: backend.swapAxes()
        }

        Item { Layout.fillWidth: true }

        Switch {
            Material.roundedScale: theme.radius
            text: qsTr("Compensate")
            enabled: backend.compensationChannels.length > 0
            checked: backend.compensate
            onToggled: backend.compensate = checked
            ToolTip.visible: hovered
            ToolTip.delay: 600
            ToolTip.text: backend.compensationChannels.length > 0
                          ? qsTr("Apply the spillover matrix (C)")
                          : qsTr("None of the files carries a spillover matrix; add one with Matrix…")
        }
        ThemeButton {
            text: qsTr("Matrix…")
            flat: true
            enabled: root.enabledAxes
            onClicked: root.editCompensation()
            ToolTip.visible: hovered
            ToolTip.delay: 600
            ToolTip.text: qsTr("Edit the compensation matrix (Shift + C)")
        }
        ThemeButton {
            text: qsTr("Statistics")
            flat: true
            Material.foreground: root.statsVisible ? theme.accent : theme.foreground
            Material.roundedScale: theme.radius
            enabled: root.enabledAxes
            onClicked: root.toggleStats()
            ToolTip.visible: hovered
            ToolTip.delay: 600
            ToolTip.text: qsTr("Every population in every sample (T)")
        }
        ToolButton {
            text: "?"
            font.pixelSize: theme.px(15)
            Material.roundedScale: theme.radius
            onClicked: root.showHelp()
            ToolTip.visible: hovered
            ToolTip.text: qsTr("Keyboard shortcuts (?)")
        }
    }
}
