import QtQuick

// Iconos vectoriales propios dibujados en Canvas (sin dependencias ni licencias de terceros)
Canvas {
    id: root
    property string name: "home"
    property color iconColor: "#181A1F"
    property color glyphColor: "#FFFFFF"
    property real strokeWidth: 2.0

    implicitWidth: 24
    implicitHeight: 24

    onNameChanged: requestPaint()
    onIconColorChanged: requestPaint()
    onGlyphColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.strokeStyle = iconColor;
        ctx.fillStyle = iconColor;
        ctx.lineWidth = strokeWidth;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        var s = Math.min(width, height) / 24.0;
        ctx.scale(s, s);

        if (name === "greenhouse") {
            ctx.beginPath();
            ctx.moveTo(3, 20);
            ctx.lineTo(3, 12);
            ctx.arc(12, 12, 9, Math.PI, 0, false);
            ctx.lineTo(21, 20);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(12, 3); ctx.lineTo(12, 20);
            ctx.moveTo(3, 14); ctx.lineTo(21, 14);
            ctx.moveTo(7.5, 14); ctx.lineTo(7.5, 20);
            ctx.moveTo(16.5, 14); ctx.lineTo(16.5, 20);
            ctx.stroke();
        } else if (name === "home") {
            ctx.beginPath();
            ctx.moveTo(3, 11); ctx.lineTo(12, 4); ctx.lineTo(21, 11);
            ctx.moveTo(5, 10); ctx.lineTo(5, 20); ctx.lineTo(19, 20); ctx.lineTo(19, 10);
            ctx.stroke();
        } else if (name === "bell") {
            ctx.beginPath();
            ctx.moveTo(6, 16);
            ctx.lineTo(6, 10);
            ctx.arc(12, 10, 6, Math.PI, 0, false);
            ctx.lineTo(18, 16);
            ctx.lineTo(20, 18);
            ctx.lineTo(4, 18);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 20, 1.8, 0, Math.PI * 2);
            ctx.fill();
        } else if (name === "proposal") {
            ctx.beginPath();
            ctx.roundedRect(3, 4, 18, 13, 3, 3);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(7, 17); ctx.lineTo(6, 21); ctx.lineTo(11, 17);
            ctx.stroke();
        } else if (name === "chart") {
            ctx.beginPath();
            ctx.moveTo(3, 4); ctx.lineTo(3, 20); ctx.lineTo(21, 20);
            ctx.moveTo(6, 16); ctx.lineTo(10, 11); ctx.lineTo(14, 14); ctx.lineTo(19, 7);
            ctx.stroke();
        } else if (name === "calendar") {
            ctx.beginPath();
            ctx.roundedRect(3, 5, 18, 16, 2.5, 2.5);
            ctx.moveTo(3, 10); ctx.lineTo(21, 10);
            ctx.moveTo(8, 3); ctx.lineTo(8, 7);
            ctx.moveTo(16, 3); ctx.lineTo(16, 7);
            ctx.stroke();
        } else if (name === "sliders") {
            ctx.beginPath();
            ctx.arc(12, 12, 4, 0, Math.PI * 2);
            ctx.stroke();
            for (var a = 0; a < 8; a++) {
                var rad = a * Math.PI / 4;
                ctx.beginPath();
                ctx.moveTo(12 + Math.cos(rad) * 6.5, 12 + Math.sin(rad) * 6.5);
                ctx.lineTo(12 + Math.cos(rad) * 9.5, 12 + Math.sin(rad) * 9.5);
                ctx.stroke();
            }
        } else if (name === "network") {
            ctx.beginPath();
            ctx.roundedRect(6, 6, 12, 12, 2, 2);
            ctx.moveTo(9, 2); ctx.lineTo(9, 6);
            ctx.moveTo(15, 2); ctx.lineTo(15, 6);
            ctx.moveTo(9, 18); ctx.lineTo(9, 22);
            ctx.moveTo(15, 18); ctx.lineTo(15, 22);
            ctx.moveTo(2, 9); ctx.lineTo(6, 9);
            ctx.moveTo(2, 15); ctx.lineTo(6, 15);
            ctx.moveTo(18, 9); ctx.lineTo(22, 9);
            ctx.moveTo(18, 15); ctx.lineTo(22, 15);
            ctx.stroke();
        } else if (name === "alert-triangle") {
            ctx.beginPath();
            ctx.moveTo(12, 3); ctx.lineTo(22, 20); ctx.lineTo(2, 20);
            ctx.closePath();
            ctx.fill();
            ctx.strokeStyle = glyphColor;
            ctx.fillStyle = glyphColor;
            ctx.beginPath();
            ctx.moveTo(12, 9); ctx.lineTo(12, 14);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 17.2, 1.1, 0, Math.PI * 2);
            ctx.fill();
        } else if (name === "alert-diamond") {
            ctx.beginPath();
            ctx.moveTo(12, 2); ctx.lineTo(22, 12); ctx.lineTo(12, 22); ctx.lineTo(2, 12);
            ctx.closePath();
            ctx.fill();
            ctx.strokeStyle = glyphColor;
            ctx.fillStyle = glyphColor;
            ctx.beginPath();
            ctx.moveTo(12, 7.5); ctx.lineTo(12, 13);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 16.5, 1.1, 0, Math.PI * 2);
            ctx.fill();
        } else if (name === "info-circle") {
            ctx.beginPath();
            ctx.arc(12, 12, 9.5, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = glyphColor;
            ctx.fillStyle = glyphColor;
            ctx.beginPath();
            ctx.arc(12, 8, 1.1, 0, Math.PI * 2);
            ctx.fill();
            ctx.beginPath();
            ctx.moveTo(12, 11.2); ctx.lineTo(12, 16.8);
            ctx.stroke();
        } else if (name === "check-circle") {
            ctx.beginPath();
            ctx.arc(12, 12, 9.5, 0, Math.PI * 2);
            ctx.fill();
            ctx.strokeStyle = glyphColor;
            ctx.beginPath();
            ctx.moveTo(7.5, 12.2); ctx.lineTo(10.8, 15.5); ctx.lineTo(16.8, 8.8);
            ctx.stroke();
        } else if (name === "thermometer") {
            ctx.beginPath();
            ctx.moveTo(10, 4); ctx.lineTo(10, 14.5);
            ctx.arc(12, 17, 3.2, -2.2, 0.9 + Math.PI, true);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 17, 3.2, 0, Math.PI * 2);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(10, 14); ctx.lineTo(10, 5);
            ctx.arc(12, 5, 2, Math.PI, 0, false);
            ctx.lineTo(14, 14);
            ctx.stroke();
        } else if (name === "droplet") {
            ctx.beginPath();
            ctx.moveTo(12, 3);
            ctx.bezierCurveTo(17, 10, 19, 13.5, 19, 15.5);
            ctx.arc(12, 15.5, 7, 0, Math.PI, false);
            ctx.bezierCurveTo(5, 13.5, 7, 10, 12, 3);
            ctx.stroke();
        } else if (name === "sun") {
            ctx.beginPath();
            ctx.arc(12, 12, 4.5, 0, Math.PI * 2);
            ctx.stroke();
            for (var j = 0; j < 8; j++) {
                var r2 = j * Math.PI / 4;
                ctx.beginPath();
                ctx.moveTo(12 + Math.cos(r2) * 7, 12 + Math.sin(r2) * 7);
                ctx.lineTo(12 + Math.cos(r2) * 10, 12 + Math.sin(r2) * 10);
                ctx.stroke();
            }
        } else if (name === "flame") {
            // Llama asimétrica con lengua lateral y núcleo relleno: no se confunde con la gota (Q-08)
            ctx.beginPath();
            ctx.moveTo(12, 21.5);
            ctx.bezierCurveTo(7.5, 21.5, 4.8, 18.4, 4.8, 14.6);
            ctx.bezierCurveTo(4.8, 11.2, 7, 9.2, 8, 6.2);
            ctx.bezierCurveTo(9.6, 7.8, 10.2, 9.4, 10.2, 11);
            ctx.bezierCurveTo(11.8, 8.4, 13.2, 5.6, 13, 2);
            ctx.bezierCurveTo(16.6, 4.8, 19.2, 9.4, 19.2, 14.6);
            ctx.bezierCurveTo(19.2, 18.4, 16.5, 21.5, 12, 21.5);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(12, 19);
            ctx.bezierCurveTo(10, 19, 9.3, 17.2, 10.2, 15.6);
            ctx.bezierCurveTo(10.9, 14.4, 12, 13.4, 12.2, 11.6);
            ctx.bezierCurveTo(13.8, 13, 14.9, 14.8, 14.4, 16.8);
            ctx.bezierCurveTo(14.1, 18.2, 13.2, 19, 12, 19);
            ctx.closePath();
            ctx.fill();
        } else if (name === "auto") {
            // Modo Automático: flecha circular (distinto de la mano de Manual, Q-16 / H4)
            ctx.beginPath();
            ctx.arc(12, 12, 7.5, -0.35 * Math.PI, 1.35 * Math.PI, false);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(14.2, 2.6); ctx.lineTo(16.6, 5.2); ctx.lineTo(13.2, 6.6);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 12, 2, 0, Math.PI * 2);
            ctx.fill();
        } else if (name === "lock") {
            ctx.beginPath();
            ctx.roundedRect(5, 11, 14, 10, 2, 2);
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(8, 11); ctx.lineTo(8, 8);
            ctx.arc(12, 8, 4, Math.PI, 0, false);
            ctx.lineTo(16, 11);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 16, 1.4, 0, Math.PI * 2);
            ctx.fill();
        } else if (name === "window") {
            ctx.beginPath();
            ctx.moveTo(12, 4); ctx.lineTo(21, 19); ctx.lineTo(3, 19);
            ctx.closePath();
            ctx.stroke();
        } else if (name === "grid") {
            ctx.beginPath();
            ctx.roundedRect(3, 5, 18, 14, 2, 2);
            ctx.moveTo(9, 5); ctx.lineTo(9, 19);
            ctx.moveTo(15, 5); ctx.lineTo(15, 19);
            ctx.moveTo(3, 10); ctx.lineTo(21, 10);
            ctx.moveTo(3, 14); ctx.lineTo(21, 14);
            ctx.stroke();
        } else if (name === "pump") {
            ctx.beginPath();
            ctx.arc(11, 14, 5.5, 0, Math.PI * 2);
            ctx.moveTo(11, 8.5); ctx.lineTo(11, 4); ctx.lineTo(16, 4);
            ctx.moveTo(16.5, 14); ctx.lineTo(21, 14);
            ctx.stroke();
        } else if (name === "hand") {
            ctx.beginPath();
            ctx.roundedRect(6, 10, 12, 10, 4, 4);
            ctx.moveTo(8, 10); ctx.lineTo(8, 5);
            ctx.moveTo(11, 10); ctx.lineTo(11, 3.5);
            ctx.moveTo(14, 10); ctx.lineTo(14, 4.5);
            ctx.moveTo(17, 11); ctx.lineTo(17, 7);
            ctx.stroke();
        } else if (name === "user") {
            ctx.beginPath();
            ctx.arc(12, 8, 3.8, 0, Math.PI * 2);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(12, 21, 7, Math.PI, 0, false);
            ctx.stroke();
        } else if (name === "back") {
            ctx.beginPath();
            ctx.moveTo(15, 5); ctx.lineTo(8, 12); ctx.lineTo(15, 19);
            ctx.stroke();
        }
    }
}
