pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.UPower
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services
import qs.utils

Item {
    id: root

    property bool compact: false
    property color colour: Colours.palette.m3onSurface

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    Behavior {
        enabled: root.compact

        Anim {
            type: Anim.DefaultEffects
        }
    }

    Column {
        id: layout

        spacing: root.compact ? Tokens.spacing.medium / 2 : Tokens.spacing.small

        Repeater {
            model: PeripheralBatteryModel {
                excluded: root.Config.bar.peripheralBatteryExcluded
            }
            delegate: root.compact ? statusIcon : popoutRow
        }
    }

    Component {
        id: statusIcon

        MaterialIcon {
            required property UPowerDevice modelData

            animate: true
            text: Icons.getDeviceIcon(modelData.type, "settings_remote")
            color: modelData.percentage > 0.2 ? root.colour : Colours.palette.m3error
            fill: 1
        }
    }

    Component {
        id: popoutRow

        Row {
            id: peripheralRow

            required property UPowerDevice modelData

            spacing: Tokens.spacing.small

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                // TRANSLATORS: %1 = Peripheral device type, %2 = peripheral battery level, already formatted as a percentage
                text: Tr.trCtx("%1: %2", "peripheral battery level").arg(peripheralRow.modelData.model || "Device").arg(Strings.percentOne(peripheralRow.modelData.percentage))
            }
        }
    }
}
