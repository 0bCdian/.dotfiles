import QtQuick
import qs.Commons as Commons
import qs.Ui

// A divider of the cozytile bar, after github.com/darkkal44/Cozytile. Drawn
// rather than shipped as images, so it follows the theme. "open" shapes lead
// into a dark stretch of the bar and "close" shapes lead out of one; "back"
// and "slash" divide two light ones.
BarWidget {
  id: root
  moduleName: "obsy.cozy-separator"

  readonly property string shape: setting("shape", "slash")
  readonly property color light: Commons.Color.bar.raised
  readonly property color dark: Commons.Color.bar.background

  // Each edge runs top to bottom through [x, y] points, in bar thicknesses,
  // measured off the original images. `raised` is the side casting the shadow.
  readonly property var shapes: ({
    "back":    { raised: "left",  left: light, right: light, points: [[0.02, 0], [0.605, 1]] },
    "slash":   { raised: "right", left: light, right: light, points: [[0.975, 0], [0.395, 1]] },
    "open":    { raised: "right", left: light, right: dark,  arc: true },
    "close":   { raised: "left",  left: dark,  right: light, arc: true },
    "s-open":  { raised: "right", left: light, right: dark,  points: [[0.46, 0], [0.42, 0.12], [0.404, 0.25], [0.43, 0.38], [0.486, 0.5], [0.548, 0.62], [0.59, 0.75], [0.588, 0.88], [0.555, 1]] },
    "s-close": { raised: "left",  left: dark,  right: light, points: [[0.54, 0], [0.58, 0.12], [0.596, 0.25], [0.57, 0.38], [0.514, 0.5], [0.452, 0.62], [0.41, 0.75], [0.412, 0.88], [0.445, 1]] }
  })
  readonly property var spec: shapes[shape] || shapes["slash"]
  onSpecChanged: canvas.requestPaint()

  visible: !vertical
  implicitWidth: vertical ? 0 : barSize
  implicitHeight: vertical ? 0 : barSize

  Canvas {
    id: canvas
    anchors.fill: parent

    onPaint: {
      var ctx = getContext("2d")
      var s = root.spec, w = width, h = height
      var left = s.raised === "left"
      ctx.reset()
      ctx.fillStyle = left ? s.right : s.left
      ctx.fillRect(0, 0, w, h)

      // The raised side runs well past the canvas, so only its edge shades.
      var out = left ? -h : w + h
      ctx.shadowColor = "rgba(0, 0, 0, 0.75)"
      ctx.shadowBlur = h * 0.28
      ctx.fillStyle = left ? s.left : s.right
      ctx.beginPath()
      if (s.arc) {
        var base = left ? 0 : w
        ctx.moveTo(out, 0)
        for (var a = 0; a <= 24; a++) {
          var t = Math.PI * a / 24
          ctx.lineTo(base + (left ? 1 : -1) * Math.sin(t) * h / 2, h / 2 - Math.cos(t) * h / 2)
        }
        ctx.lineTo(out, h)
      } else {
        var p = s.points, n = p.length - 1
        ctx.moveTo(out, -h / 2)
        ctx.lineTo(p[0][0] * w, -h / 2)
        ctx.lineTo(p[0][0] * w, 0)
        for (var i = 1; i < n; i++)
          ctx.quadraticCurveTo(p[i][0] * w, p[i][1] * h, (p[i][0] + p[i + 1][0]) / 2 * w, (p[i][1] + p[i + 1][1]) / 2 * h)
        ctx.lineTo(p[n][0] * w, h)
        ctx.lineTo(p[n][0] * w, h * 1.5)
        ctx.lineTo(out, h * 1.5)
      }
      ctx.closePath()
      ctx.fill()
    }
  }
}
