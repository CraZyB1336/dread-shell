import QtQuick

ShaderEffect {
    id: root

    anchors.fill: parent

    property real cellSize: 8
    property real speed: 0.5
    property bool running: true
    property color backgroundColor: "#0d0510"
    property color lowColor:  '#680070'
    property color midColor:  '#be39fc'
    property color highColor: '#ffffff'

    property real time: 0
    property size resolution: Qt.size(width, height)

    fragmentShader: Qt.resolvedUrl("shaders/main.frag.qsb")

    FrameAnimation {
        running: root.running && root.visible
        onTriggered: root.time += frameTime * root.speed
    }
}
