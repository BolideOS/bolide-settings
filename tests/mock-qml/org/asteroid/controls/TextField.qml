import QtQuick 2.9

TextInput {
    property real fontPixelSize: 12
    property string fontFamily: ""
    property int enterKeyAction: 0
    signal enterKeyClicked()
    color: "#FFFFFF"
    font.pixelSize: fontPixelSize
    font.family: fontFamily
}
