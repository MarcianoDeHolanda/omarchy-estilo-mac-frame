pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons

Item {
  id: root

  property var shell: null
  property var manifest: null
  property string activeTheme: ""

  readonly property var bar: shell?.bar ?? null
  readonly property int frameWidth: 5
  readonly property string barBackground: shell?.barConfig?.background ?? ""
  readonly property color barColor: Commons.Color.bar.background
  // Use the same tint and alpha limit as the built-in Glassy bar.
  readonly property color frameColor: barBackground === "glassy"
    ? Qt.rgba(barColor.r, barColor.g, barColor.b, Math.min(barColor.a, 0.35))
    : barColor
  readonly property bool enabledForTheme: activeTheme === "estilo-mac" && !!bar
    && bar.position === "top" && !bar.barHidden && !shell.sessionLocked
    && (barBackground === "opaque" || barBackground === "glassy")

  FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.activeTheme = text().trim()
    onLoadFailed: root.activeTheme = ""
  }

  Variants {
    model: Quickshell.screens

    delegate: Component {
      Item {
        id: output
        required property var modelData

        readonly property var monitor: Hyprland.monitorFor(modelData)
        readonly property int barHeight: root.bar?.barSizeFor(modelData.name) ?? 0
        readonly property bool frameShown: root.enabledForTheme && barHeight > 0
          && !(monitor?.activeWorkspace?.hasFullscreen ?? false)

        PanelWindow {
          screen: output.modelData
          visible: output.frameShown
          color: "transparent"
          exclusionMode: ExclusionMode.Ignore
          WlrLayershell.namespace: "estilo-mac-marco"
          WlrLayershell.layer: WlrLayer.Overlay
          WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
          mask: Region {}

          anchors {
            top: true
            bottom: true
            left: true
            right: true
          }

          Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            width: root.frameWidth
            height: output.barHeight
            color: root.frameColor
          }
          Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            width: root.frameWidth
            height: output.barHeight
            color: root.frameColor
          }

          Shape {
            id: frame
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
              fillColor: root.frameColor
              fillRule: ShapePath.OddEvenFill
              strokeWidth: -1

              PathRectangle {
                x: 0
                y: output.barHeight
                width: frame.width
                height: Math.max(0, frame.height - y)
              }
              PathRectangle {
                x: root.frameWidth
                y: output.barHeight
                width: Math.max(0, frame.width - 2 * root.frameWidth)
                height: Math.max(0, frame.height - y - root.frameWidth)
                radius: 22
              }
            }
          }
        }

        EdgeReservation {
          screen: output.modelData
          visible: output.frameShown
          edge: Qt.LeftEdge
        }
        EdgeReservation {
          screen: output.modelData
          visible: output.frameShown
          edge: Qt.RightEdge
        }
        EdgeReservation {
          screen: output.modelData
          visible: output.frameShown
          edge: Qt.BottomEdge
        }
      }
    }
  }

  // Reserve space for the straight edges so maximized windows clear the frame.
  component EdgeReservation: PanelWindow {
    id: reservation
    required property int edge

    color: "transparent"
    implicitWidth: 1
    implicitHeight: 1
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: root.frameWidth
    WlrLayershell.namespace: "estilo-mac-marco-reserva"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    anchors {
      bottom: reservation.edge === Qt.BottomEdge
      left: reservation.edge === Qt.LeftEdge
      right: reservation.edge === Qt.RightEdge
    }
  }
}
