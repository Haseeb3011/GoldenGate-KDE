import QtQuick 2.5


Image {
    id: root
    source: "images/background.jpeg"

    property int stage

    onStageChanged: {
        if (stage == 1) {
            introAnimation.running = true
        }
    }


    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        TextMetrics {
            id: units
            text: "M"
            property int gridUnit: boundingRect.height
            property int largeSpacing: units.gridUnit
            property int smallSpacing: Math.max(2, gridUnit/4)
        }

        Image {
            id: logo
            //match SDDM/lockscreen avatar positioning
            property real size: units.gridUnit * 8

            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - height) / 2 - units.gridUnit * 2

            source: "images/logo.svg"
            width: units.gridUnit * 16
            height: width
            sourceSize.width: width
            sourceSize.height: height

           // sourceSize.width: 503
           // sourceSize.height: 99
        }

        Image {
            id: busyIndicator
            //just below the logo
            y: logo.y + logo.height + units.gridUnit * 2
            anchors.horizontalCenter: parent.horizontalCenter
            source: "images/loading-00.svg"
            property real size: units.gridUnit * 1.5
            sourceSize.height: units.gridUnit * 1.5
            sourceSize.width: units.gridUnit * 1.5
            // the eight spokes step round once a second
            Timer {
                interval: 125
                running: true
                repeat: true
                onTriggered: busyIndicator.rotation = (busyIndicator.rotation + 45) % 360
            }
        }

    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: 1000
        easing.type: Easing.InOutQuad
    }
}
