import QtQuick 2.9

Item {
    property string action: ""
    property string cancelText: ""
    property int duration: 0
    property int gaugeSegmentAmount: 0
    property int gaugeStartDegree: 0
    property int gaugeEndFromStartDegree: 0
    signal triggered()
    signal cancelled()

    function start() {}

    function execute(item, text, callback) {
        if (callback) callback()
        triggered()
    }
}
