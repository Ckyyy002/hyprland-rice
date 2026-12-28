import QtQuick
import Quickshell

// Compiles every file without running any, which `ryostore test --check` does not do; see ../compile.sh
ShellRoot {
    Component.onCompleted: {
        for (const file of Quickshell.env("SKY_FILES").split("\n")) {
            const component = Qt.createComponent("file://" + file);
            if (component.status !== Component.Ready)
                console.log("BROKEN", component.errorString());
        }
        console.log("COMPILED");
    }
}
