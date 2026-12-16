.pragma library

/*
 * Colors.js - application colour palette
 *
 * Sailfish's Theme exposes primaryColor / secondaryColor / highlightColor /
 * errorColor, but has no green/yellow/red "status" colours. Alert status
 * colours are defined here instead.
 */

var red = "#E53935"
var yellow = "#FDD835"
var green = "#43A047"
var partial = "#FB8C00"
var noData = "#BDBDBD"
var border = "#37474F"

// Translucent version of a status colour, used for the banner, the cover
// tile and the about-page disclaimer. The alpha is passed in because the
// cover is denser than the in-app banner; the RGB values come from the
// palette above, so there is exactly one source of truth for the colours.
// Accepts the short ("R") or the word ("red") form of the level.
function fillForStatus(level, alpha) {
    var c = (level === "red" || level === "R") ? red
          : (level === "yellow" || level === "Y") ? yellow
          : (level === "partial" || level === "P") ? partial
          : green
    var h = c.replace("#", "")
    var r = parseInt(h.substring(0, 2), 16)
    var g = parseInt(h.substring(2, 4), 16)
    var b = parseInt(h.substring(4, 6), 16)
    return "rgba(" + r + ", " + g + ", " + b + ", " + alpha + ")"
}

function forStatus(status) {
    switch (status) {
    case "R": return red
    case "Y": return yellow
    case "P": return partial
    case "N": return green
    default:  return noData
    }
}

function labelForStatus(status) {
    switch (status) {
    case "R": return qsTr("Red alert")
    case "Y": return qsTr("Yellow alert")
    case "P": return qsTr("Partial alert")
    case "N": return qsTr("No alert")
    default:  return qsTr("No data")
    }
}
