pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Mini player")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        ToggleRow {
            first: true
            text: Tr.tr("Background")
            subtext: Tr.tr("Render a solid background behind the mini player")
            checked: Config.bar.miniPlayer.background
            onToggled: GlobalConfig.bar.miniPlayer.background = checked
        }

        ToggleRow {
            text: Tr.tr("Show visualiser")
            subtext: Tr.tr("Display animated frequency visualiser bars")
            checked: Config.bar.miniPlayer.showVisualiser
            onToggled: GlobalConfig.bar.miniPlayer.showVisualiser = checked
        }

        StepperRow {
            label: Tr.tr("Max title length")
            subtext: Tr.tr("Cut off character count for track title")
            value: Config.bar.miniPlayer.maxTitleLength
            from: 5
            to: 100
            stepSize: 1
            onMoved: v => GlobalConfig.bar.miniPlayer.maxTitleLength = v
        }

        ToggleRow {
            text: Tr.tr("Auto-hide")
            subtext: Tr.tr("Hide the component when there is no media source available")
            checked: Config.bar.miniPlayer.autoHide
            onToggled: GlobalConfig.bar.miniPlayer.autoHide = checked
        }

        ToggleRow {
            text: Tr.tr("Horizontal volume slider")
            subtext: Tr.tr("Place a horizontal volume slider below the playback controls in the popout")
            checked: Config.bar.miniPlayer.horizontalVolume
            onToggled: GlobalConfig.bar.miniPlayer.horizontalVolume = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Popout on hover")
            subtext: Tr.tr("Show a controls popout when hovering the mini player")
            checked: Config.bar.popouts.miniPlayer
            onToggled: GlobalConfig.bar.popouts.miniPlayer = checked
        }
    }
}
