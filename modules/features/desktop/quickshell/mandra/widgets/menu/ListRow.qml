import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.config
import qs.widgets.common

// one selectable entry of a menu list: an image thumbnail, an app icon or a
// material symbol, a title with an optional subtitle, and room for trailing items
MouseArea {
  id: root

  property bool selected: false
  // picked as part of a multi selection, independent of the keyboard selection
  property bool marked: false
  property string title
  property string subtitle: ""
  // an image shown as a rounded thumbnail, wins over `iconSource` and `symbol`
  property string imageSource: ""
  // a freedesktop icon path, wins over `symbol` when set
  property string iconSource: ""
  property string symbol: ""
  property color symbolColor: Colors.on_surface
  default property alias trailing: trailingRow.data
  // the leading thumbnail, icon or badge, e.g. to grab it as a drag image
  readonly property alias leading: leadingBox

  // the leading icon shrinks with rows made shorter than the default
  readonly property int iconSize: Math.min(Sizes.menu.rowIcon, height - 12)

  implicitHeight: Sizes.menu.rowHeight
  hoverEnabled: true
  cursorShape: Qt.PointingHandCursor

  Rectangle {
    anchors.fill: parent
    radius: Sizes.radius
    color: root.marked ? Colors.secondary_container : root.selected ? Colors.surface_container_highest : root.containsMouse ? Colors.surface_container_high : "transparent"
    border.width: root.selected ? Sizes.border : 0
    border.color: root.marked ? Colors.primary : Colors.outline_variant
  }

  RowLayout {
    anchors {
      fill: parent
      leftMargin: 10
      rightMargin: 10
    }
    spacing: 14

    Item {
      id: leadingBox
      visible: root.imageSource !== "" || root.iconSource !== "" || root.symbol !== ""
      Layout.preferredWidth: root.iconSize
      Layout.preferredHeight: root.iconSize

      ClippingRectangle {
        anchors.fill: parent
        visible: root.imageSource !== ""
        radius: Sizes.radius
        color: Colors.surface_container_high

        Image {
          anchors.fill: parent
          source: root.imageSource
          // decode at thumbnail size, clipboard screenshots can be huge
          sourceSize.width: root.iconSize * 2
          sourceSize.height: root.iconSize * 2
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          cache: false
        }
      }

      IconImage {
        anchors.fill: parent
        visible: root.imageSource === "" && root.iconSource !== ""
        source: root.iconSource
      }

      // symbols sit in a round badge so they weigh the same as app icons
      Rectangle {
        anchors.fill: parent
        visible: root.imageSource === "" && root.iconSource === "" && root.symbol !== ""
        radius: width / 2
        color: root.selected ? Colors.surface_bright : Colors.surface_container_high

        MaterialSymbol {
          anchors.centerIn: parent
          color: root.symbolColor
          font.pixelSize: Math.round(root.iconSize * 0.55)
          icon: root.symbol
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0

      Text {
        Layout.fillWidth: true
        text: root.title
        color: root.marked ? Colors.on_secondary_container : Colors.on_surface
        font.family: Fonts.mono
        font.pointSize: Fonts.size.medium
        font.weight: root.selected ? 700 : 400
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
      }

      Text {
        Layout.fillWidth: true
        visible: text !== ""
        text: root.subtitle
        color: root.marked ? Colors.on_secondary_container : Colors.on_surface_variant
        font.family: Fonts.mono
        font.pointSize: Fonts.size.small
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
      }
    }

    RowLayout {
      id: trailingRow
      spacing: 8
    }
  }
}
