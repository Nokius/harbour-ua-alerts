/*
 * UkraineMap.qml - schematic map of Ukraine coloured by alert status
 *
 * Renders the oblast polygons from js/UkraineRegions.js on a Canvas.
 * (QtQuick does not allow manipulating an SVG's DOM, so the polygon
 *  data is shipped as plain data and drawn directly.)
 */

import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/UkraineRegions.js" as Regions
import "../js/Colors.js" as Colors

Item {
    id: mapItem

    implicitWidth: Regions.VIEW_WIDTH
    implicitHeight: Regions.VIEW_HEIGHT

    // uid -> "R" | "Y" | "P" | "N"
    property var alertStatus: ({})
    // uids the user monitors; others are dimmed
    property var selectedRegions: []
    property bool dimUnselected: true
    property bool interactive: true

    signal regionClicked(string uid)

    // ------------------------------------------------------------ bounds
    // Per-region bounding boxes, used for tap hit testing.
    readonly property var _bounds: {
        var b = {}
        for (var uid in Regions.REGIONS) {
            var minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9
            var rings = Regions.REGIONS[uid]
            for (var r = 0; r < rings.length; ++r) {
                var ring = rings[r]
                for (var i = 0; i < ring.length; i += 2) {
                    var x = ring[i], y = ring[i + 1]
                    if (x < minX) minX = x
                    if (x > maxX) maxX = x
                    if (y < minY) minY = y
                    if (y > maxY) maxY = y
                }
            }
            b[uid] = { x: minX, y: minY, w: maxX - minX, h: maxY - minY,
                       area: (maxX - minX) * (maxY - minY) }
        }
        return b
    }

    // ------------------------------------------------------------ drawing
    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        renderTarget: Canvas.Image

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            var s = Math.min(width / Regions.VIEW_WIDTH,
                             height / Regions.VIEW_HEIGHT)
            var ox = (width - Regions.VIEW_WIDTH * s) * 0.5
            var oy = (height - Regions.VIEW_HEIGHT * s) * 0.5

            ctx.save()
            ctx.translate(ox, oy)
            ctx.scale(s, s)

            var uids = Object.keys(Regions.REGIONS)
            for (var n = 0; n < uids.length; ++n) {
                var uid = uids[n]
                var rings = Regions.REGIONS[uid]

                ctx.beginPath()
                for (var r = 0; r < rings.length; ++r) {
                    var ring = rings[r]
                    if (ring.length < 6)
                        continue
                    ctx.moveTo(ring[0], ring[1])
                    for (var i = 2; i < ring.length; i += 2)
                        ctx.lineTo(ring[i], ring[i + 1])
                    ctx.closePath()
                }

                var followed = mapItem.selectedRegions.indexOf(uid) >= 0
                var st = mapItem.alertStatus[uid] || "N"

                ctx.globalAlpha = (mapItem.dimUnselected && !followed) ? 0.30 : 1.0
                ctx.fillStyle = Colors.forStatus(st)
                ctx.fill()

                ctx.lineWidth = 1.4 / s
                ctx.strokeStyle = Colors.border
                ctx.stroke()
            }

            ctx.globalAlpha = 1.0
            ctx.restore()
        }
    }

    // ------------------------------------------------------------ status
    onAlertStatusChanged: canvas.requestPaint()
    onSelectedRegionsChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()

    function setStatus(uid, status) {
        var s = {}
        for (var k in alertStatus)
            s[k] = alertStatus[k]
        s[uid] = status
        alertStatus = s
    }

    function setStatusMap(map) {
        alertStatus = map || ({})
    }

    // ------------------------------------------------------------ input
    // Silica BackgroundItem is a MouseArea subclass, so onClicked receives
    // the click with mouse.x / mouse.y in local coordinates - exactly what
    // the bounding-box hit test below needs, without a bare MouseArea.
    BackgroundItem {
        anchors.fill: parent
        enabled: mapItem.interactive
        onClicked: {
            var uid = mapItem.regionAt(mouse.x, mouse.y)
            if (uid)
                mapItem.regionClicked(uid)
        }
    }

    // Convert widget coords -> view coords, then pick the smallest
    // bounding box that contains the point.
    function regionAt(px, py) {
        var s = Math.min(width / Regions.VIEW_WIDTH, height / Regions.VIEW_HEIGHT)
        if (s <= 0)
            return ""
        var ox = (width - Regions.VIEW_WIDTH * s) * 0.5
        var oy = (height - Regions.VIEW_HEIGHT * s) * 0.5
        var vx = (px - ox) / s
        var vy = (py - oy) / s

        var best = ""
        var bestArea = 1e18
        for (var uid in _bounds) {
            var b = _bounds[uid]
            if (vx >= b.x && vx <= b.x + b.w && vy >= b.y && vy <= b.y + b.h) {
                if (b.area < bestArea) {
                    bestArea = b.area
                    best = uid
                }
            }
        }
        return best
    }
}
