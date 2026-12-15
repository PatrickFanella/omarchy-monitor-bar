// SPDX-License-Identifier: MIT
// Run by test_bar_runtime.py on three headless outputs: HEADLESS-1 is the
// primary Full bar, HEADLESS-2 Minimal and HEADLESS-3 Hidden.
import QtQuick
import Quickshell
import qs.Ui as Ui

ShellRoot {
  id: test

  property var checks: []
  function check(what, ok) { checks.push((ok ? "ok " : "FAILED ") + what) }

  QtObject {
    id: hostShell
    property var bar: barLoader.item
    property var summoned: []
    property var barConfig: ({
      position: "top",
      background: "opaque",
      layout: {
        left: ["omarchy.workspaces", "test.a"],
        centerBegin: ["test.b"],
        center: ["test.clock"],
        centerEnd: [],
        // "test.grouped" sits before "test.c", so drawn and saved indexes differ.
        right: ["test.grouped", "test.c", "test.d"],
        tray: []
      },
      "patrickfanella.monitor-bar": {
        version: 1,
        primary: "HEADLESS-1",
        outputs: {
          "HEADLESS-1": { mode: "full" },
          "HEADLESS-2": { mode: "minimal", glyph: "X", workspaces: [{ id: 11, label: "web" }, { id: 12, label: "2" }] },
          "HEADLESS-3": { mode: "hidden" }
        }
      },
      "patrickfanella.monitor-bar.groups": {
        groups: [{ id: "g", name: "G", widgets: ["test.grouped"] }],
        activeGroupId: "g"
      }
    })
    function summon(id) { summoned = summoned.concat([id]); return true }
    function mutateShellConfig(edit) {
      var config = { bar: JSON.parse(JSON.stringify(barConfig)) }
      edit(config)
      barConfig = config.bar
      return true
    }
  }

  Component {
    id: testWidget
    Ui.BarWidget {
      id: widget
      implicitWidth: 40
      implicitHeight: barSize
      property bool opened: false
      function open() { opened = true }
      function close() { opened = false }
      Rectangle { anchors.fill: parent; anchors.margins: 4; color: "orange" }
    }
  }

  QtObject {
    id: registry
    property var widgets: {
      var all = {}
      ;["test.a", "test.b", "test.c", "test.d", "test.clock", "test.grouped"].forEach(function(id) {
        all[id] = { component: testWidget, metadata: { id: id } }
      })
      return all
    }
    function metadataFor(id) { return widgets[id] ? widgets[id].metadata : null }
  }

  // By file URL, with its properties set once loaded, as Omarchy's shell does.
  Loader {
    id: barLoader
    source: "file://" + Quickshell.env("PLUGIN_DIR") + "/Bar.qml"
    onLoaded: {
      item.omarchyPath = "/usr/share/omarchy"
      item.shell = hostShell
      item.barWidgetRegistry = registry
      item.barConfig = Qt.binding(function() { return hostShell.barConfig })
    }
  }
  Loader {
    id: settingsLoader
    source: "file://" + Quickshell.env("PLUGIN_DIR") + "/SettingsPanel.qml"
    onLoaded: { item.shell = hostShell; item.barWidgetRegistry = registry }
  }
  readonly property var integratedBar: barLoader.item
  readonly property var settings: settingsLoader.item

  function slotsOn(screen) {
    return integratedBar.moduleSlots.filter(function(slot) { return integratedBar.slotScreenName(slot) === screen })
  }
  function slotFor(screen, id) { return slotsOn(screen).find(function(slot) { return slot.moduleName === id }) || null }
  function ids(section) { return hostShell.barConfig.layout[section].map(function(entry) { return entry.id || entry }).join(" ") }
  function drop(id, region, index) {
    var slot = slotFor("HEADLESS-1", id)
    integratedBar.beginBarDrag(slot, 1, 1)
    integratedBar.barDragRoom = { region: region, index: index, home: false }
    integratedBar.landBarDrag(integratedBar.dragMove())
  }

  property var steps: [
    function() {
      check("every shown bar is drawn", integratedBar.drawn())
      var full = slotsOn("HEADLESS-1").map(function(slot) { return slot.moduleName })
      ;["omarchy.workspaces", "test.a", "test.b", "test.clock", "test.c", "test.d", "test.grouped",
        "patrickfanella.monitor-bar.settings", "patrickfanella.monitor-bar.groups", "patrickfanella.monitor-bar.groups.group.g"].forEach(function(id) {
        var slot = slotFor("HEADLESS-1", id)
        check("full bar draws " + id, !!slot && slot.widgetWidth > 0)
      })
      check("full bar draws each widget once", full.length === 10)
      var minimal = slotsOn("HEADLESS-2").map(function(slot) { return slot.moduleName }).join(" ")
      check("minimal bar: " + minimal, minimal === "patrickfanella.monitor-glyph patrickfanella.monitor-workspaces")
      check("minimal widgets have size", slotsOn("HEADLESS-2").every(function(slot) { return slot.widgetWidth > 0 }))
      check("minimal workspaces use the configured ids", slotFor("HEADLESS-2", "patrickfanella.monitor-workspaces").activeItem.workspaceIds().join() === "11,12")
      check("hidden bar draws nothing", slotsOn("HEADLESS-3").length === 0)
      check("hidden screen has no mist", integratedBar.mistDepthFor(Quickshell.screens.find(function(s) { return s.name === "HEADLESS-3" })) === 0)
      check("saved widget moves", integratedBar.canMoveSlot(slotFor("HEADLESS-1", "test.c")))
      ;["test.grouped", "patrickfanella.monitor-bar.settings", "patrickfanella.monitor-bar.groups"].forEach(function(id) {
        check("stays put: " + id, !integratedBar.canMoveSlot(slotFor("HEADLESS-1", id)))
      })
      check("minimal widgets stay put", slotsOn("HEADLESS-2").every(function(slot) { return !integratedBar.canMoveSlot(slot) }))
      check("center panels count across its sections", integratedBar.panelWidgetIdAt("center", 2) === "test.clock")
      check("summon opens a widget", integratedBar.summonBarWidget("test.a") && integratedBar.isBarWidgetOpen("test.a"))
      slotFor("HEADLESS-1", "patrickfanella.monitor-bar.settings").activeItem.activate()
      check("gear opens settings", hostShell.summoned.join() === "patrickfanella.monitor-bar")
      check("group widgets are handed the service", ["", ".group.g"].every(function(suffix) {
        return !!slotFor("HEADLESS-1", "patrickfanella.monitor-bar.groups" + suffix).activeItem.groupService
      }))
      test.kept = slotFor("HEADLESS-1", "test.c").activeItem
      test.keptMinimal = slotFor("HEADLESS-2", "patrickfanella.monitor-glyph").activeItem
      // Drawn right section: c d gear manager group grouped.
      drop("test.c", "right", 2)
    },
    function() {
      check("drop maps past a grouped widget: " + ids("right"), ids("right") === "test.grouped test.d test.c")
      check("moved widget keeps its instance", !!test.kept && slotFor("HEADLESS-1", "test.c").activeItem === test.kept)
      check("other bars keep theirs", !!test.keptMinimal && slotFor("HEADLESS-2", "patrickfanella.monitor-glyph").activeItem === test.keptMinimal)
      drop("test.d", "left", 1)
    },
    function() {
      check("drop between sections: " + ids("left"), ids("left") === "omarchy.workspaces test.d test.a" && ids("right") === "test.grouped test.c")
      check("drawn there too", slotFor("HEADLESS-1", "test.d").region === "left")
      drop("test.a", "tray", 0)
      check("drop in the tray section", ids("tray") === "test.a")
      drop("test.clock", "right", 6)
    },
    function() {
      check("drop past the added widgets: " + ids("right"), ids("right") === "test.grouped test.c test.clock")
      var slot = slotFor("HEADLESS-1", "test.c")
      integratedBar.barRemoval = { key: slot.widgetKey, region: slot.region, id: "test.c", window: slot.window }
      integratedBar.commitBarRemoval()
    },
    function() {
      check("removal: " + ids("right"), ids("right") === "test.grouped test.clock")
      settings.open("{}")
      check("settings read the background", settings.barBackground === "opaque" && !settings.transparent)
      settings.barBackground = "none"
      settings.selectMonitor("HEADLESS-3")
      settings.setMode("full")
      settings.save()
      check("settings save the background", hostShell.barConfig.background === "none" && hostShell.barConfig.transparent === undefined)
    },
    function() {
      check("a second Full bar draws", !!slotFor("HEADLESS-3", "test.clock") && slotFor("HEADLESS-3", "test.clock").widgetWidth > 0)
      check("no gear on it", !slotFor("HEADLESS-3", "patrickfanella.monitor-bar.settings"))
      check("keys differ between screens", slotFor("HEADLESS-3", "test.clock").widgetKey !== slotFor("HEADLESS-1", "test.clock").widgetKey)
      settings.close()
      hostShell.mutateShellConfig(function(config) { config.bar.position = "left" })
    },
    function() {
      check("vertical bar draws", integratedBar.vertical && slotFor("HEADLESS-1", "test.clock").widgetHeight > 0)
      slotFor("HEADLESS-1", "patrickfanella.monitor-bar.groups").activeItem.openManager()
    },
    function() {
      check("group manager opens", slotFor("HEADLESS-1", "patrickfanella.monitor-bar.groups").activeItem.opened)
      console.log("BAR_RUNTIME " + JSON.stringify(checks))
      Qt.quit()
    }
  ]
  property var kept: null
  property var keptMinimal: null
  property int step: 0

  Timer {
    interval: Number(Quickshell.env("STEP_MS")) || 700
    running: true
    repeat: true
    onTriggered: if (test.step < test.steps.length) test.steps[test.step++]()
  }
}
