pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import Quickshell.Io

import qs.config
import qs.data
import qs.widgets.common

// cliphist history with a preview of the selected entry; enter copies it back,
// shift+delete removes it. images show a thumbnail and can be dragged out to
// other apps as files; ctrl+click marks several entries to drag them together
FocusScope {
  id: root

  readonly property string query: search.text.toLowerCase()
  readonly property var results: Clipboard.entries.filter(e => e.text.toLowerCase().includes(query))
  readonly property var current: results[list.currentIndex] ?? null
  // ids of the entries marked with ctrl+click
  property list<string> marked: []

  function activate(): void {
    Clipboard.refresh();
    search.clear();
    root.marked = [];
    list.currentIndex = 0;
    search.focusInput();
  }

  // the first ctrl+click also marks the entry already selected, as file managers do
  function toggleMark(entry: var): void {
    if (root.marked.includes(entry.id))
      root.marked = root.marked.filter(id => id !== entry.id);
    else if (root.marked.length === 0 && root.current && root.current.id !== entry.id)
      root.marked = [root.current.id, entry.id];
    else
      root.marked = [...root.marked, entry.id];
  }

  // dragging a marked entry takes every marked image along, an unmarked one goes alone
  function dragUris(entry: var): string {
    const entries = root.marked.includes(entry.id) ? Clipboard.entries.filter(e => e.isImage && root.marked.includes(e.id)) : [entry];
    return entries.map(e => Clipboard.imageUrl(e) + "\r\n").join("");
  }

  function copy(entry: var): void {
    if (!entry)
      return;
    Clipboard.copy(entry);
    MenuState.close();
  }

  // decode the selected image to the cache, the preview loads it once written
  property string previewSource: ""
  onCurrentChanged: {
    previewSource = "";
    decode.running = false;
    if (current?.isImage) {
      decode.command = Clipboard.decodeCommand(current);
      decode.running = true;
    }
  }

  Process {
    id: decode
    onExited: {
      if (root.current?.isImage)
        root.previewSource = Clipboard.imageUrl(root.current);
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: 12

    RowLayout {
      Layout.fillWidth: true
      spacing: 8

      SearchField {
        id: search
        placeholder: "Search clipboard"
        icon: "content_paste_search"
        onTextChanged: list.currentIndex = 0
        onMoved: step => list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
        onAccepted: root.copy(root.current)
        onRemoveRequested: {
          if (root.current)
            Clipboard.remove(root.current);
        }
      }

      IconButton {
        icon: "delete_sweep"
        color: Colors.error
        onClicked: Clipboard.wipe()
      }
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: 12

      ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        clip: true
        spacing: 2
        model: root.results
        boundsBehavior: Flickable.StopAtBounds
        QQC.ScrollBar.vertical: MenuScrollBar {}
        highlightMoveDuration: 0

        delegate: ListRow {
          id: row

          required property var modelData
          required property int index

          // decoded thumbnail, empty until cliphist has written it to the cache
          property string thumb: ""
          property point pressPos
          property bool dragging: false
          // keeps the grabbed drag image alive while the drag runs
          property var dragImage: null

          width: ListView.view.width - Sizes.menu.scrollGap
          selected: ListView.isCurrentItem
          marked: root.marked.includes(modelData.id)
          title: modelData.isImage ? "Image" : modelData.text
          subtitle: modelData.isImage ? modelData.text.replace(/^\[\[ binary data /, "").replace(/ \]\]$/, "") : ""
          imageSource: thumb
          symbol: modelData.isImage ? "image" : "notes"
          symbolColor: Colors.on_surface_variant
          // the list must not flick while an image is being dragged out
          preventStealing: modelData.isImage

          // a file drag to other apps through the compositor. the menu covers the
          // whole screen, so it closes once the drag starts to uncover the drop
          // targets (the bar's workspace buttons switch workspace when hovered)
          Drag.dragType: Drag.Automatic
          Drag.supportedActions: Qt.CopyAction
          Drag.proposedAction: Qt.CopyAction
          Drag.onDragStarted: MenuState.close()

          Component.onCompleted: {
            if (modelData.isImage) {
              thumbDecode.command = Clipboard.decodeCommand(modelData);
              thumbDecode.running = true;
            }
          }

          Process {
            id: thumbDecode
            onExited: code => {
              if (code === 0)
                row.thumb = Clipboard.imageUrl(row.modelData);
            }
          }

          onPressed: mouse => {
            pressPos = Qt.point(mouse.x, mouse.y);
            dragging = false;
          }

          onPositionChanged: mouse => {
            if (!pressed || dragging || !modelData.isImage || thumb === "")
              return;
            if (Math.hypot(mouse.x - pressPos.x, mouse.y - pressPos.y) < Qt.styleHints.startDragDistance)
              return;
            dragging = true;
            const uris = root.dragUris(modelData);
            // the drag image is the thumbnail, not the full size picture
            leading.grabToImage(result => {
              if (!row.pressed) {
                row.dragging = false;
                return;
              }
              row.dragImage = result;
              row.Drag.imageSource = result.url;
              row.Drag.hotSpot = Qt.point(row.leading.width / 2, row.leading.height / 2);
              row.Drag.mimeData = {
                "text/uri-list": uris
              };
              row.Drag.startDrag(Qt.CopyAction);
              row.dragging = false;
              row.dragImage = null;
            });
          }

          onClicked: mouse => {
            if (dragging)
              return;
            if (mouse.modifiers & Qt.ControlModifier) {
              root.toggleMark(modelData);
            } else {
              root.marked = [];
            }
            list.currentIndex = index;
          }
          onDoubleClicked: root.copy(modelData)
        }

        Text {
          anchors.centerIn: parent
          visible: list.count === 0
          text: "Clipboard is empty"
          color: Colors.outline
          font.family: Fonts.mono
          font.pointSize: Fonts.size.medium
        }
      }

      // preview of the selected entry
      Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        radius: Sizes.radius
        color: Colors.surface_container_lowest
        border.width: Sizes.border
        border.color: Colors.outline_variant
        clip: true

        Text {
          anchors {
            fill: parent
            margins: Sizes.popup.padding
          }
          visible: root.current !== null && !root.current.isImage
          text: root.current?.text ?? ""
          color: Colors.on_surface
          font.family: Fonts.mono
          font.pointSize: Fonts.size.small
          textFormat: Text.PlainText
          wrapMode: Text.WrapAnywhere
          elide: Text.ElideRight
        }

        Image {
          anchors {
            fill: parent
            margins: Sizes.popup.padding
          }
          visible: root.current?.isImage ?? false
          source: root.previewSource
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          cache: false
        }

        Row {
          anchors {
            right: parent.right
            bottom: parent.bottom
            margins: 8
          }
          visible: root.current !== null
          spacing: 4

          IconButton {
            icon: "content_copy"
            onClicked: root.copy(root.current)
          }
          IconButton {
            icon: "delete"
            color: Colors.error
            onClicked: Clipboard.remove(root.current)
          }
        }
      }
    }
  }
}
