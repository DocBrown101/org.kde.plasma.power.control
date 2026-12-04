import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

T.Button {
    id: btn
    implicitHeight: compact ? 32 : 58
    Layout.minimumHeight: compact ? 28 : 40
    hoverEnabled: true
    opacity: enabled ? 1 : 0.5
    text: face.showingConfirmation ? confirmationLabel : buttonLabel

    property string buttonLabel: "Button"
    property string confirmationLabel
    property string iconName: "system-shutdown"
    property color accentColor: "#5e9eff"
    property bool compact: false
    property bool lightMode: false
    property bool confirmationPending: false
    property bool pressedDuringFlip: false
    readonly property bool confirmationReady: confirmationPending && !flip.running
    readonly property bool emphasized: hovered || visualFocus || face.showingConfirmation

    signal confirmationRequested()
    signal confirmationExpired()
    signal confirmed()

    function confirmPendingAction() {
        if (confirmationPending && enabled && visible) {
            flashAnim.restart()
            confirmed()
        }
    }

    Timer {
        interval: 2000
        running: btn.confirmationReady
        onTriggered: btn.confirmationExpired()
    }

    onConfirmationPendingChanged: {
        flip.stop()
        // Plasma reports 1 ms when animations are disabled.
        if (confirmationPending && Kirigami.Units.longDuration > 1) {
            flip.start()
        } else {
            face.flipAngle = confirmationPending ? 180 : 0
        }
    }

    onPressed: pressedDuringFlip = flip.running
    onCanceled: pressedDuringFlip = false
    onDoubleClicked: {
        pressedDuringFlip = false
        confirmPendingAction()
    }
    onClicked: {
        const wasPressedDuringFlip = pressedDuringFlip
        pressedDuringFlip = false
        if (wasPressedDuringFlip || !enabled || !visible) {
            return
        }
        if (confirmationReady) {
            confirmPendingAction()
        } else if (!confirmationPending) {
            confirmationRequested()
        }
    }

    Keys.onPressed: event => {
        if (event.isAutoRepeat) {
            event.accepted = true
        }
    }
    Keys.onReleased: event => {
        if (event.isAutoRepeat) {
            event.accepted = true
        }
    }

    ColorPalette {
        id: colors
        lightMode: btn.lightMode
    }

    background: Item {
        id: face
        property real flipAngle: 0
        readonly property bool showingConfirmation: flipAngle >= 90
        readonly property real flipLift: Math.sin(Math.min(flipAngle, 180) * Math.PI / 180)
        scale: btn.down ? 0.97 : 1
        Behavior on scale {
            NumberAnimation { duration: Kirigami.Units.veryShortDuration; easing.type: Easing.OutCubic }
        }
        transform: [
            Rotation {
                origin.x: face.width / 2
                origin.y: face.height / 2
                axis.x: 0.15
                axis.y: 1
                axis.z: 0
                // Reuse the same face without mirroring the text after the edge-on point.
                angle: face.showingConfirmation ? face.flipAngle - 180 : face.flipAngle
            },
            Translate { y: -4 * face.flipLift }
        ]

        SequentialAnimation on flipAngle {
            id: flip
            running: false
            NumberAnimation {
                from: 0
                to: 187
                duration: Kirigami.Units.longDuration + Kirigami.Units.shortDuration
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                to: 180
                duration: Kirigami.Units.shortDuration
                easing.type: Easing.OutCubic
            }
        }
    }

    // Glow layer (behind everything)
    Rectangle {
        parent: face
        anchors.fill: bgRect
        anchors.margins: -4
        radius: bgRect.radius + 4
        color: "transparent"
        border.color: btn.accentColor
        border.width: 1
        opacity: btn.emphasized ? 0.35 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // Main button body
    Rectangle {
        id: bgRect
        parent: face
        anchors.fill: parent
        radius: btn.compact ? 8 : 12
        color: face.showingConfirmation
               ? Qt.rgba(btn.accentColor.r, btn.accentColor.g, btn.accentColor.b, 0.16)
               : colors.buttonBody
        border.color: btn.emphasized
                      ? Qt.rgba(btn.accentColor.r, btn.accentColor.g, btn.accentColor.b, 0.45)
                      : colors.buttonBorderIdle
        border.width: 1

        Behavior on color  { ColorAnimation  { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        Rectangle {
            anchors.fill: parent
            radius: bgRect.radius
            opacity: face.flipLift * 0.4
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: btn.accentColor }
            }
        }

        // Subtle left accent stripe
        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: btn.compact ? 16 : 28
            radius: 2
            color: btn.accentColor
            opacity: btn.emphasized ? 0.9 : 0.4
            Behavior on opacity { NumberAnimation { duration: 150 } }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: btn.compact ? 8 : 16
            anchors.rightMargin: btn.compact ? 8 : 14
            spacing: btn.compact ? 6 : 10

            Kirigami.Icon {
                source: btn.iconName
                Layout.preferredWidth: btn.compact ? 18 : 22
                Layout.preferredHeight: Layout.preferredWidth
                color: btn.emphasized ? btn.accentColor : colors.buttonIconIdle
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            Text {
                Layout.fillWidth: true
                text: btn.text
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: btn.compact ? 11 : 13
                font.weight: Font.Normal
                font.letterSpacing: 0.5
                color: btn.emphasized ? colors.buttonTextHover : colors.buttonTextIdle
                Behavior on color { ColorAnimation { duration: 150 } }
            }
        }
    }

    // Press flash overlay
    Rectangle {
        id: pressFlash
        parent: face
        anchors.fill: bgRect
        radius: bgRect.radius
        color: btn.accentColor
        opacity: 0

        SequentialAnimation {
            id: flashAnim
            NumberAnimation { target: pressFlash; property: "opacity"; to: 0.18; duration: 80 }
            NumberAnimation { target: pressFlash; property: "opacity"; to: 0;    duration: 200 }
        }
    }
}
