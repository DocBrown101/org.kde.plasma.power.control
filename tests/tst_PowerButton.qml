import QtQuick
import QtTest
import "../src/contents/ui"

Item {
    width: 220
    height: 100

    PowerButton {
        id: button
        width: 140
        compact: true
        buttonLabel: "Herunterfahren"
        confirmationLabel: "Herunterfahren bestätigen"
        onConfirmationRequested: confirmationPending = true
        onConfirmationExpired: confirmationPending = false
        onConfirmed: confirmationPending = false
    }

    SignalSpy {
        id: confirmations
        target: button
        signalName: "confirmed"
    }

    TestCase {
        name: "PowerButton"
        when: windowShown

        function init() {
            button.confirmationPending = false
            confirmations.clear()
        }

        function test_doubleClickConfirmsOnce() {
            mouseDoubleClickSequence(button)
            compare(confirmations.count, 1)
            verify(!button.confirmationPending)
            compare(button.text, button.buttonLabel)
        }

        function test_doubleClickWithoutPendingDoesNotConfirm() {
            button.doubleClicked()
            compare(confirmations.count, 0)
            verify(!button.confirmationPending)
        }

        function test_twoSeparateClicksConfirm() {
            mouseClick(button)
            compare(confirmations.count, 0)
            verify(button.confirmationPending)
            tryCompare(button, "confirmationReady", true)
            compare(button.text, button.confirmationLabel)

            mouseClick(button)
            compare(confirmations.count, 1)
            compare(button.text, button.buttonLabel)
        }

        function test_pressDuringFlipDoesNotConfirmOnRelease() {
            mouseClick(button)
            if (button.confirmationReady) {
                skip("Animations are disabled")
            }
            compare(button.text, button.buttonLabel)
            mousePress(button)
            tryCompare(button, "confirmationReady", true)
            mouseRelease(button)
            compare(confirmations.count, 0)
        }

        function test_resetRequiresConfirmationAgain() {
            mouseClick(button)
            verify(button.confirmationPending)
            button.confirmationPending = false
            compare(button.text, button.buttonLabel)

            mouseClick(button)
            compare(confirmations.count, 0)
            verify(button.confirmationPending)
        }

        function test_timeoutResetsWithoutConfirming() {
            mouseClick(button)
            tryCompare(button, "confirmationReady", true)
            tryCompare(button, "confirmationPending", false, 3000)
            compare(button.text, button.buttonLabel)
            compare(confirmations.count, 0)

            mouseClick(button)
            verify(button.confirmationPending)
            compare(confirmations.count, 0)
        }

        function test_keyboardConfirmation() {
            button.forceActiveFocus()
            keyClick(Qt.Key_Space)
            verify(button.confirmationPending)
            compare(confirmations.count, 0)
            tryCompare(button, "confirmationReady", true)

            keyClick(Qt.Key_Space)
            compare(confirmations.count, 1)
        }
    }
}
