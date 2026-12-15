// SPDX-License-Identifier: MIT
import QtQuick
import QtTest
import ".."

TestCase {
  id: testCase
  name: "PopupCompatibility"
  property var card: null

  MonitorPluginBarApi {
    id: api
    pluginId: "test.popup"
    moduleName: "test.popup"
    _notePopoutCard: function(value) { testCase.card = value }
    _popoutCardFor: function(owner) { return owner === "owner" ? testCase.card : null }
  }

  // Panels written before Omarchy 4.6 suppress a hover reveal the bar no
  // longer has, and throw if the property is missing.
  function test_legacy_hover_suppression_is_accepted() {
    api.centerHoverRevealSuppressed = true
    compare(api.centerHoverRevealSuppressed, true)
    api.setCenterHoverRevealSuppressed(false)
    compare(api.centerHoverRevealSuppressed, false)
  }

  function test_panels_can_hand_over_their_card() {
    api.notePopoutCard({ width: 10 })
    compare(api.popoutCardFor("owner").width, 10)
    compare(api.popoutCardFor("other"), null)
  }
}
