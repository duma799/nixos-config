import QtQuick
import qs.config
import qs.controls
import qs.services

// The workspaces of one monitor with the apps that are open on them.
Item {
  id: root
  required property string monitor
  required property int activeId

  width: row.width
  height: Metrics.barHeight

  ActiveMark { id: mark }

  Row {
    id: row
    height: parent.height

    Repeater {
      model: Lingering {
        id: list
        current: Workspaces.idsOn(root.monitor)
      }
      WorkspaceItem {
        id: item
        required property int modelData
        workspace: modelData
        here: list.has(modelData)
        active: modelData === root.activeId
        onGone: list.drop(modelData)
        onActiveChanged: if (active) mark.moveTo(item)
        Component.onCompleted: if (active) mark.moveTo(item)
      }
    }

    WheelSteps { onStepped: steps => Workspaces.focus(steps > 0 ? "e-1" : "e+1") }
  }
}
