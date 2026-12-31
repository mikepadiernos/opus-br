import QtQuick
import org.kde.kirigami as Kirigami
import io.github.mikepadiernos.opuswb

// Help → About opus-wb (Main.showAbout): KDE's own About page, as its applications show it,
// in a window of its own. What it shows is told in `aboutData`, in the shape of a
// KAboutData, which opus-wb has none of: the logo, the version, the licence with its text, the
// links, and under "Libraries in use" what opus-wb is built on, after what Kirigami says of Qt
// and KDE Frameworks.
ManagerWindow {
    id: w
    title: "About Plasma Opus Web Browser"
    width: Kirigami.Units.gridUnit * 30
    height: Kirigami.Units.gridUnit * 34
    minimumWidth: Kirigami.Units.gridUnit * 20
    minimumHeight: Kirigami.Units.gridUnit * 16
    pageStack.globalToolBar.style: Kirigami.ApplicationHeaderStyle.ToolBar

    readonly property string version: Qt.application.version
    // (Asked for when the window is made, so it tells which engine shows pages now.)
    readonly property string engine: Browser.engineInfo()

    pageStack.initialPage: Kirigami.AboutPage {
        aboutData: ({
            displayName: "Plasma Opus Web Browser",
            componentName: "opus-wb",
            productName: "opus-wb",
            desktopFileName: "io.github.mikepadiernos.opus-wb",
            programLogo: "qrc:/qt/qml/io/github/mikepadiernos/opuswb/icons/io.github.mikepadiernos.opus-wb.svg",
            version: w.version,
            shortDescription: "KDE web browser with Firefox extension support",
            copyrightStatement: "© 2026 Mike Padiernos\n© 2026 Kite contributors",
            homepage: "https://github.com/mikepadiernos/opus-wb",
            bugAddress: "https://github.com/mikepadiernos/opus-wb/issues",
            otherText: "Plasma Opus Web Browser is based on Kite, the KDE web browser by n4n0GH and the Kite contributors. It is developed independently of Kite: please report its problems here, not there.",
            licenses: [{
                name: "GNU General Public License, version 3 or later",
                spdx: "GPL-3.0-or-later",
                text: Browser.licenseText()
            }],
            // (Each line of it is whole as it is: a name without a version of its own.)
            components: w.engine.split("\n").map(line => ({name: line, version: ""})),
            authors: [],
            credits: [{name: "Kite", task: "The browser opus-wb is based on, by n4n0GH and contributors", emailAddress: "", webAddress: "https://github.com/n4n0GH/Kite", ocsUsername: ""}],
            translators: []
        })
        // (Its links open as tabs: Main.showAbout, cpp/weblinks.h.)

        // For a bug report.
        actions: [
            Kirigami.Action {
                text: copied.running ? "Copied" : "Copy Version Info"
                icon.name: copied.running ? "dialog-ok-apply" : "edit-copy"
                onTriggered: {
                    Browser.copyText("opus-wb " + w.version + "\n" + w.engine)
                    copied.restart()
                }
            }
        ]
    }
    // How long the button says that it copied.
    Timer { id: copied; interval: 2000 }
}
