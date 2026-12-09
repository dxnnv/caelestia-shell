pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    property bool tokenInputEdited: false

    property Process readTokenProc: Process {
        id: readTokenProc

        command: ["secret-tool", "lookup", "service", "caelestia-shell", "account", "github"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.tokenInputEdited)
                    tokenInput.text = text.trim();
            }
        }
    }

    function saveToken(token) {
        if (!token)
            Quickshell.execDetached(["secret-tool", "clear", "service", "caelestia-shell", "account", "github"]);
        else
            Quickshell.execDetached(["bash", "-c", "secret-tool store --label=\"Caelestia GitHub Token\" service caelestia-shell account github <<< \"$1\"", "--", token]);
    }

    title: Tr.tr("GitHub")
    isSubPage: true

    Component.onCompleted: readTokenProc.running = true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Authentication
        SectionHeader {
            first: true
            text: Tr.tr("Authentication")
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: contentRow.implicitHeight + Tokens.padding.medium * 2

            ConnectedRect {
                id: bg

                anchors.fill: parent
                last: true
            }

            RowLayout {
                id: contentRow

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Tokens.padding.largeIncreased
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        text: Tr.tr("Personal Access Token")
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: Tr.tr("Used to fetch your contribution graph (read:user)")
                        font: Tokens.font.label.small
                        color: Colours.palette.m3outline
                        elide: Text.ElideRight
                    }
                }

                StyledTextField {
                    id: tokenInput

                    Layout.preferredWidth: 200
                    Layout.alignment: Qt.AlignVCenter
                    placeholderText: "ghp_..."
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    onTextEdited: root.tokenInputEdited = true
                    onAccepted: root.saveToken(text)
                }

                IconButton {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    icon: "save"
                    onClicked: root.saveToken(tokenInput.text)
                }

                IconButton {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    icon: "close"
                    onClicked: {
                        tokenInput.text = "";
                        root.saveToken("");
                    }
                }
            }
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Component background")
            subtext: Tr.tr("Render a solid background behind the GitHub component")
            checked: Config.bar.github.background
            onToggled: GlobalConfig.bar.github.background = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Popout on hover")
            subtext: Tr.tr("Show a details popout when hovering the GitHub component")
            checked: Config.bar.popouts.github
            onToggled: GlobalConfig.bar.popouts.github = checked
        }
    }
}
