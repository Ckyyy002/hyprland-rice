import QtQuick
import "../center"

ProfilePic {
    property real s: 1
    property var opts: ({})
    property var lock: null

    // ProfilePic takes 70% of the width it is given
    centerWidth: 110 * s / 0.7
}
