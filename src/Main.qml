import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import Cyto

ApplicationWindow {
    id: win
    width: 1320
    height: 820
    minimumWidth: 920
    minimumHeight: 560
    visible: true
    title: (backend.dirty ? "• " : "") + backend.fileName + " — Cyto"
    color: theme.background

    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground
    Material.roundedScale: theme.radius

    property bool statsVisible: false
    property bool quitting: false
    // Runs once the workspace is saved, for a quit or an open that asked first.
    property var afterSave: null
    readonly property bool hasSamples: backend.samples.length > 0
    readonly property bool dialogOpen: unsaved.visible || rename.visible || compensation.visible || help.visible || removeSample.visible

    // Asks before unsaved work would be lost, including gates left after the
    // last sample was removed, then does the thing.
    function guard(action) {
        if (backend.dirty) {
            unsaved.action = action
            unsaved.open()
        } else {
            action()
        }
    }
    function quit() { guard(() => { win.quitting = true; Qt.quit() }) }
    function renameSelected() {
        const id = backend.selectedGate !== 0 ? backend.selectedGate : backend.currentPopulation
        if (id !== 0)
            rename.start(id)
    }
    function setTool(tool) {
        statsVisible = false
        plot.tool = tool
    }

    onClosing: (close) => {
        if (!quitting && backend.dirty) {
            close.accepted = false
            quit()
        }
    }

    Connections {
        target: backend
        function onPickerCancelled() { win.afterSave = null }
        function onSaved() {
            const action = win.afterSave
            win.afterSave = null
            if (action)
                action()
        }
    }

    Shortcut { sequence: "?";  enabled: !unsaved.visible && !rename.visible && !compensation.visible; onActivated: help.visible ? help.close() : help.open() }
    Shortcut { sequence: "Q";  enabled: !win.dialogOpen; onActivated: win.quit() }
    Shortcut { sequence: "Space";  enabled: !win.dialogOpen; onActivated: backend.stepSample(1) }
    Shortcut { sequence: "Shift+Space";  enabled: !win.dialogOpen; onActivated: backend.stepSample(-1) }
    Shortcut { sequence: "Ctrl+O";  enabled: !win.dialogOpen; onActivated: backend.addSamples() }
    Shortcut { sequence: "Ctrl+Shift+O";  enabled: !win.dialogOpen; onActivated: win.guard(() => backend.openWorkspace()) }
    Shortcut { sequence: "Ctrl+S";  enabled: !win.dialogOpen; onActivated: { win.afterSave = null; backend.saveWorkspace() } }
    Shortcut { sequence: "Ctrl+Shift+S";  enabled: !win.dialogOpen; onActivated: { win.afterSave = null; backend.saveWorkspaceAs() } }
    Shortcut { sequence: "Ctrl+E";  enabled: !win.dialogOpen; onActivated: backend.exportStats() }
    Shortcut { sequences: ["Ctrl+Z"];  enabled: !win.dialogOpen; onActivated: backend.undo() }
    Shortcut { sequences: ["Ctrl+Shift+Z", "Ctrl+Y"];  enabled: !win.dialogOpen; onActivated: backend.redo() }
    Shortcut { sequence: "V";  enabled: !win.dialogOpen; onActivated: win.setTool(0) }
    Shortcut { sequence: "R";  enabled: !win.dialogOpen && win.hasSamples; onActivated: win.setTool(1) }
    Shortcut { sequence: "P";  enabled: !win.dialogOpen && win.hasSamples; onActivated: win.setTool(2) }
    Shortcut { sequence: "E";  enabled: !win.dialogOpen && win.hasSamples; onActivated: win.setTool(3) }
    Shortcut { sequence: "H";  enabled: !win.dialogOpen && win.hasSamples; onActivated: backend.histogram = !backend.histogram }
    Shortcut { sequence: "X";  enabled: !win.dialogOpen; onActivated: backend.cycleXChannel(1) }
    Shortcut { sequence: "Shift+X";  enabled: !win.dialogOpen; onActivated: backend.cycleXChannel(-1) }
    Shortcut { sequence: "Y";  enabled: !win.dialogOpen && !backend.histogram; onActivated: backend.cycleYChannel(1) }
    Shortcut { sequence: "Shift+Y";  enabled: !win.dialogOpen && !backend.histogram; onActivated: backend.cycleYChannel(-1) }
    Shortcut { sequence: "S";  enabled: !win.dialogOpen; onActivated: backend.swapAxes() }
    Shortcut { sequence: "L";  enabled: !win.dialogOpen; onActivated: backend.cycleXScale() }
    Shortcut { sequence: "Shift+L";  enabled: !win.dialogOpen && !backend.histogram; onActivated: backend.cycleYScale() }
    Shortcut { sequence: "C";  enabled: !win.dialogOpen && backend.compensationChannels.length > 0; onActivated: backend.compensate = !backend.compensate }
    Shortcut { sequence: "Shift+C";  enabled: !win.dialogOpen && win.hasSamples; onActivated: compensation.open() }
    Shortcut { sequence: "T";  enabled: !win.dialogOpen; onActivated: win.statsVisible = !win.statsVisible }
    Shortcut { sequence: "M";  enabled: !win.dialogOpen && win.statsVisible; onActivated: backend.stats.cycleMeasure() }
    Shortcut { sequence: "F2";  enabled: !win.dialogOpen; onActivated: win.renameSelected() }
    Shortcut { sequences: ["Delete", "Backspace"];  enabled: !win.dialogOpen && backend.selectedGate !== 0; onActivated: backend.deleteGate(backend.selectedGate) }
    Shortcut { sequence: "Shift+Delete";  enabled: !win.dialogOpen && win.hasSamples; onActivated: removeSample.ask(backend.currentSample) }
    Shortcut { sequence: "Up";  enabled: !win.dialogOpen && !win.statsVisible; onActivated: backend.stepPopulation(-1) }
    Shortcut { sequence: "Down";  enabled: !win.dialogOpen && !win.statsVisible; onActivated: backend.stepPopulation(1) }
    Shortcut { sequence: "Left";  enabled: !win.dialogOpen && !win.statsVisible; onActivated: backend.openParent() }
    Shortcut {
        sequences: ["Right", "Return", "Enter"]
        
        enabled: !win.dialogOpen && !win.statsVisible
        onActivated: plot.drawing ? plot.finishPolygon() : backend.openGate(backend.selectedGate)
    }
    Shortcut {
        sequence: "Esc"
        
        enabled: !win.dialogOpen
        onActivated: {
            if (plot.drawing) plot.cancelDrawing()
            else if (plot.tool !== 0) plot.tool = 0
            else if (win.statsVisible) win.statsVisible = false
            else if (backend.selectedGate !== 0) backend.selectedGate = 0
            else if (backend.problem !== "") backend.dismissProblem()
        }
    }

    // Right-to-left languages mirror the window; the Translator sets the
    // application's layout direction.
    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        DropArea {
            id: drop
            anchors.fill: parent
            onDropped: (event) => {
                if (!event.hasUrls)
                    return
                const urls = event.urls
                const workspace = urls.some(url => url.toString().toLowerCase().endsWith(".cyto"))
                if (workspace)
                    win.guard(() => backend.openUrls(urls))
                else
                    backend.openUrls(urls)
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Toolbar {
                Layout.fillWidth: true
                statsVisible: win.statsVisible
                onToggleStats: win.statsVisible = !win.statsVisible
                onEditCompensation: compensation.open()
                onShowHelp: help.open()
            }

            // What went wrong, said plainly, until it's dismissed or fixed.
            Rectangle {
                Layout.fillWidth: true
                visible: backend.problem !== ""
                implicitHeight: problemText.implicitHeight + 20
                color: Qt.alpha(theme.colors.red, theme.light ? 0.16 : 0.28)
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 8
                    Label {
                        id: problemText
                        Layout.fillWidth: true
                        text: backend.problem
                        wrapMode: Text.Wrap
                        color: theme.colors.red
                        font.pixelSize: theme.px(13)
                    }
                    ToolButton {
                        text: "✕"
                        onClicked: backend.dismissProblem()
                        ToolTip.visible: hovered
                        ToolTip.text: qsTr("Dismiss")
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Sidebar {
                    Layout.preferredWidth: 290
                    Layout.fillHeight: true
                    visible: win.hasSamples
                    onRenameRequested: (id) => rename.start(id)
                    onRemoveRequested: (index) => removeSample.ask(index)
                }

                ToolStrip {
                    Layout.fillHeight: true
                    visible: win.hasSamples
                    plot: plot
                    statsVisible: win.statsVisible
                    onPickTool: (tool) => win.setTool(tool)
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Plot {
                        id: plot
                        anchors.fill: parent
                        anchors.margins: 12
                        visible: win.hasSamples && !win.statsVisible
                        model: backend
                        accent: theme.accent
                        surface: theme.background
                        ink: theme.foreground
                    }

                    StatsTable {
                        objectName: "stats"
                        anchors.fill: parent
                        visible: win.hasSamples && win.statsVisible
                    }

                    EmptyState {
                        objectName: "empty"
                        anchors.centerIn: parent
                        visible: !win.hasSamples && !backend.loading
                        onAddFiles: backend.addSamples()
                        onOpenWorkspace: win.guard(() => backend.openWorkspace())
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: drop.containsDrag
                        color: Qt.alpha(theme.foreground, 0.12)
                        border.color: theme.accent
                        border.width: 2
                        radius: theme.radius
                        Label {
                            anchors.centerIn: parent
                            text: qsTr("Drop FCS files to add them")
                            color: theme.foreground
                            font.pixelSize: theme.px(18)
                        }
                    }
                }
            }

            StatusLine {
                Layout.fillWidth: true
                pointer: plot.visible ? plot.pointer : ""
                drawing: plot.drawing
                tool: plot.tool
            }
        }
    }

    UnsavedDialog {
        id: unsaved
        objectName: "unsaved"
        property var action: null
        onSaveChosen: {
            win.afterSave = action
            backend.saveWorkspace()
        }
        onDiscardChosen: if (action) action()
    }

    RenameDialog { id: rename; objectName: "rename" }
    Dialog {
        id: removeSample
        objectName: "removeSample"
        modal: true
        anchors.centerIn: Overlay.overlay
        width: 440
        title: qsTr("Remove this sample?")
        Material.roundedScale: theme.radius
        background: Rectangle {
            color: theme.background
            border.color: theme.colors.selection
            radius: theme.radius
        }
        header: Label {
            text: removeSample.title
            padding: 24
            bottomPadding: 4
            font.pixelSize: theme.px(17)
            font.bold: true
            color: theme.foreground
            elide: Text.ElideRight
        }
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            color: theme.colors.muted
            text: qsTr("It leaves the analysis. The file stays on disk, and this cannot be undone.")
        }
        footer: DialogButtonBox {
            background: Item {}
            ThemeButton { text: qsTr("Cancel"); flat: true; onClicked: removeSample.close() }
            ThemeButton {
                text: qsTr("Remove")
                highlighted: true
                onClicked: { removeSample.close(); backend.removeSample(removeSample.index) }
            }
        }
        property int index: -1
        function ask(sample) {
            index = sample
            if (sample >= 0)
                open()
        }
        onRejected: close()
    }
    CompensationDialog { id: compensation; objectName: "compensation" }
    ShortcutOverlay { id: help; objectName: "help" }
}
