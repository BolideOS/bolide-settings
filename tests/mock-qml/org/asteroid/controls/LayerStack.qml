import QtQuick 2.9

Item {
    property var win
    property var firstPage
    property var layers: []
    property var currentLayer
    function push(component, properties) {}
    function pop(page) {}
}
