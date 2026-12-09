pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services

ColumnLayout {
    id: root

    readonly property int digitalWidth: {
        CUtils.dependency(fontMetrics.font);
        let widestDigit = "";
        let widestAdvance = -1;
        for (let digit = 0; digit < 10; ++digit) {
            const localized = digit.toLocaleString(Tr.locale, "f", 0);
            const advance = fontMetrics.advanceWidth(localized);
            if (advance > widestAdvance) {
                widestDigit = localized;
                widestAdvance = advance;
            }
        }

        const pair = widestDigit + widestDigit;
        const time = `${pair}:${pair}:${pair}`;
        if (!Units.twelveHourClock)
            return Math.ceil(fontMetrics.advanceWidth(time));

        return Math.ceil(Math.max(fontMetrics.advanceWidth(`${time} ${Tr.locale.amText.toUpperCase()}`), fontMetrics.advanceWidth(`${time} ${Tr.locale.pmText.toUpperCase()}`)));
    }

    spacing: Tokens.spacing.large

    FontMetrics {
        id: fontMetrics

        font: digital.font
    }

    StyledRect {
        id: face

        // Dial dimensions are specified at a 196 px diameter.
        readonly property real unitScale: width / 196
        readonly property real numeralRadius: 67 * unitScale
        readonly property real tickRadius: radius - 15 * unitScale

        Layout.alignment: Qt.AlignHCenter
        implicitWidth: Math.max(1, Tokens.sizes.bar.clockFaceSize)
        implicitHeight: implicitWidth
        radius: width / 2
        color: Colours.tPalette.m3surfaceContainer
        border.width: 1
        border.color: Colours.palette.m3outlineVariant

        Repeater {
            model: 60

            Rectangle {
                id: tick

                required property int index
                readonly property bool hourMark: index % 5 === 0

                width: (hourMark ? 3 : 1) * face.unitScale
                height: (hourMark ? 10 : 5) * face.unitScale
                radius: width / 2
                color: hourMark ? Colours.palette.m3onSurface : Colours.palette.m3outline
                antialiasing: true
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: face.radius - face.tickRadius - height / 2
                transform: Rotation {
                    origin.x: tick.width / 2
                    origin.y: face.tickRadius + tick.height / 2
                    angle: tick.index * 6
                }
            }
        }

        Repeater {
            model: 12

            StyledText {
                required property int index
                readonly property real angle: index * Math.PI / 6

                text: (index === 0 ? 12 : index).toLocaleString(Tr.locale, "f", 0)
                font: Tokens.font.body.builders.small.scale(face.unitScale).weight(Font.DemiBold).build()
                color: index % 3 === 0 ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                x: face.width / 2 + Math.sin(angle) * face.numeralRadius - implicitWidth / 2
                y: face.height / 2 - Math.cos(angle) * face.numeralRadius - implicitHeight / 2
            }
        }

        Hand {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.verticalCenter
            height: face.radius / 2
            width: 6 * face.unitScale
            color: Colours.palette.m3onSurface
            rotation: (Time.hours % 12 + Time.minutes / 60 + Time.seconds / 3600) * 30
        }

        Hand {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.verticalCenter
            height: face.numeralRadius
            width: 4 * face.unitScale
            color: Colours.palette.m3primary
            rotation: (Time.minutes + Time.seconds / 60) * 6
        }

        Hand {
            id: secondHand

            readonly property bool tick: Config.bar.clock.secondHandTick
            property real sweepAngle: (Date.now() % 60000) * 360 / 60000

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.verticalCenter
            height: (face.numeralRadius + face.tickRadius) / 2
            width: 2 * face.unitScale
            color: Colours.palette.m3tertiary
            animateRotation: tick
            rotation: tick ? Time.seconds * 6 : sweepAngle

            FrameAnimation {
                running: secondHand.visible && !secondHand.tick
                onTriggered: secondHand.sweepAngle = (Date.now() % 60000) * 360 / 60000
            }
        }

        StyledRect {
            anchors.centerIn: parent
            implicitWidth: 14 * face.unitScale
            implicitHeight: implicitWidth
            radius: width / 2
            color: Colours.palette.m3primary

            StyledRect {
                anchors.centerIn: parent
                implicitWidth: 5 * face.unitScale
                implicitHeight: implicitWidth
                radius: width / 2
                color: Colours.palette.m3onPrimary
            }
        }

        Anim on scale {
            from: 0.2
            to: 1
            running: root.visible
        }
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Tokens.spacing.extraSmall

        StyledText {
            id: digital

            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.digitalWidth
            horizontalAlignment: Text.AlignHCenter
            text: Time.format(Units.twelveHourClock ? "hh:mm:ss AP" : "hh:mm:ss")
            font: Tokens.font.clock.size(Tokens.font.headline.medium.pointSize).weight(Font.DemiBold).build()
            color: Colours.palette.m3primary
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Time.format("dddd, d MMMM")
            font: Tokens.font.body.medium
            color: Colours.palette.m3onSurfaceVariant
        }
    }

    component Hand: StyledRect {
        id: hand

        property bool animateRotation: true

        transformOrigin: Item.Bottom
        radius: width / 2
        antialiasing: true

        Behavior on rotation {
            enabled: root.visible && hand.animateRotation

            RotationAnimation {
                duration: Tokens.anim.durations.expressiveDefaultSpatial
                direction: RotationAnimation.Shortest
                easing: Tokens.anim.expressiveDefaultSpatial
            }
        }
    }
}
