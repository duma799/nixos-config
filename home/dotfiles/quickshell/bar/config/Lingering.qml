import Quickshell

// A list model for things that take their leave with an animation. What is no
// longer in `current` stays in the model until it is dropped, see Presence.qml.
ScriptModel {
  property var current: []

  onCurrentChanged: {
    const next = Array.from(current)
    values.forEach((value, i) => { if (!next.includes(value)) next.splice(Math.min(i, next.length), 0, value) })
    values = next
  }

  function has(value) { return current.includes(value) }
  function drop(value) { if (!has(value)) values = values.filter(other => other !== value) }
}
