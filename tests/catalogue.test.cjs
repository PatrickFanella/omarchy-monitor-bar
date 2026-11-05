const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")
const Model = require("../groups/Model.js")
const source = fs.readFileSync(path.join(__dirname, "../groups/ManagePanel.qml"), "utf8")
function binding(name, context) {
  const match = source.match(new RegExp("^  readonly property var " + name + ": \{([^]*?)^  }", "m"))
  assert.ok(match, name)
  return vm.runInNewContext("(function() {" + match[1] + "})()", context)
}
const standalone = false
const moduleId = standalone ? "io.github.patrickfanella.shelfish" : "patrickfanella.monitor-bar.groups"
let slots = [{moduleName: "active"}, {moduleName: "disabled"}]
const configRoot = {bar: {layout: {left: ["active"], right: [{id: "collapsed"}, {id: moduleId}, "omarchy.tray"]}}}
const config = {groups: [{id: "one", widgets: ["collapsed", "shelfish.settings"]}], widgetConfigs: {cached: {id: "cached"}}}
// The embedded bar can retain membership and mount a synthetic slot for a
// disabled widget. Neither makes it an enabled base-layout entry.
if (!standalone) config.groups[0].widgets.push("disabled")
else configRoot.bar.layout.right = [moduleId, "omarchy.tray"]
const registry = {active: {metadata: {displayName: "Active"}}, collapsed: {metadata: {name: "Collapsed"}},
  disabled: {}, cached: {}, inactive: {}, [moduleId]: {}, [moduleId + ".group.one"]: {}, "omarchy.tray": {}}
const context = {Model, tr: () => "Settings", shell: {}, service: {
  revision: 1, config, slots: () => slots, getEffectiveConfig: () => configRoot,
  barWidgetRegistry: {widgets: registry}}}
function catalogue() {return binding("widgetCatalogue", context)}
function ids() {return Array.from(catalogue(), row => row.id).sort()}
assert.deepEqual(ids(), ["active", "collapsed", "shelfish.settings"], "only enabled and collapsed-group widgets are available")
context.selectedGroup = {widgets: ["active", "disabled", "cached", "shelfish.settings"]}
context.widgetCatalogue = catalogue()
assert.deepEqual(Array.from(binding("selectedWidgets", context), row => row.id), ["active", "shelfish.settings"], "disabled selected members stay out of the list")
// Disabling a widget changes the source layout before its old slot is destroyed.
configRoot.bar.layout.left = []
assert.deepEqual(ids(), ["collapsed", "shelfish.settings"], "disabling removes the widget despite a stale slot")
configRoot.bar.layout.left = ["active"]
context.service.barWidgetRegistry = null
context.shell.pluginRegistry = {installedPlugins: Object.fromEntries(Object.keys(registry).map(id => [id, {name: id, kinds: ["bar-widget"]}]))}
assert.deepEqual(ids(), ["active", "collapsed", "shelfish.settings"], "legacy registry uses the same active filter")
// Reordering skips hidden members and writes the reordered group once.
const moveSource = source.match(/^  function moveSelectedWidget\([^]*?^  }/m)
assert.ok(moveSource)
let writes = 0
context.service.config = Model.normalizeConfig({groups: [{id: "one", widgets: ["active", "disabled", "collapsed"]}]})
context.selectedGroup = context.service.config.groups[0]
context.selectedWidgets = [{id: "active"}, {id: "collapsed"}]
context.service.persist = next => {writes++; context.service.config = next}
vm.runInNewContext(moveSource[0] + '; moveSelectedWidget("active", 1)', context)
assert.equal(writes, 1)
assert.deepEqual(context.service.config.groups[0].widgets, ["disabled", "collapsed", "active"], "one click crosses hidden members")
console.log("catalogue tests passed")
