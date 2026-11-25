import QtQuick 2.9

Item {
    property int min: 0
    property int max: 100
    property int stepSize: 1
    property string unitMarker: ""
    property bool valueLabelVisible: true
    property int value: min

    function select(nextValue) {
        value = nextValue
    }
}
