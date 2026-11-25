import QtQuick 2.9

Item {
    property string action: ""
    property string cancelText: ""
    property int duration: 0
    signal triggered()

    function start() {}

    function execute(item, text, callback) {
        if (callback) callback()
        triggered()
    }
}
