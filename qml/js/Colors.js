.pragma library

/*
 * Colors.js - application colour palette
 *
 * Sailfish's Theme exposes primaryColor / secondaryColor / highlightColor /
 * errorColor, but has no green/yellow/red "status" colours. Alert status
 * colours are defined here instead.
 */

var red = "#E53935"
var redDark = "#B71C1C"
var yellow = "#FDD835"
var yellowDark = "#F9A825"
var green = "#43A047"
var partial = "#FB8C00"
var noData = "#BDBDBD"
var border = "#37474F"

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
