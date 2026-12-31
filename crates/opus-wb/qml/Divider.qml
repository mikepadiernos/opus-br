import org.kde.kirigami as Kirigami
import io.github.mikepadiernos.opuswb

// A line between two parts of a window, not drawn with "appearance.hideLines". (It
// keeps its room, so that nothing moves.)
Kirigami.Separator {
    opacity: WindowLook.linesHidden ? 0 : 1
}
