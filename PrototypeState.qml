pragma Singleton
import QtQuick

// Estado de demostración del prototipo navegable (sin conexión a simulador ni lógica de backend)
// El escenario arranca a las 03:41:12 (Escenario 2, helada) y el reloj de demostración avanza en tiempo real.
// Solo existen los eventos anteriores a esa hora; reconocimientos, acciones y cierres se crean al recorrer el flujo (Q-06).
QtObject {
    id: state

    // Plataforma activa: "panel" (1024x600 caseta) o "pc" (1920x1080 oficina)
    property string platformMode: "panel"
    readonly property bool isPanel: platformMode === "panel"

    // Navegación (contenedores C0..C12)
    property bool loggedIn: false
    property string currentRoute: "overview" // overview, detail, proposals, alarms, alarmDetail, trends, schedule, infrastructure
    property int selectedGreenhouseId: 1
    property string selectedAlarmId: "AL-01"
    property string selectedComponentId: "B2"
    property string cropFilter: "Todos" // Todos o cualquiera de los cultivos activos
    readonly property var availableCrops: ["Tomate", "Pimiento", "Pepino", "Berenjena", "Lechuga"]

    // Usuario y rol activo (RF-15, RF-20)
    // Roles: "agricultor" (Antonio), "operaria" (Lucía), "instalador" (Raúl)
    property string currentUserRole: "operaria"
    property string currentUserName: "Lucía"
    property string currentUserRoleLabel: "Operaria de planta"

    // Invernadero del que es responsable el agricultor (Antonio): limita tendencias (matriz Tarea 3, Q-07)
    readonly property int agricultorGreenhouseId: 1

    // ---------------- Reloj de demostración ----------------
    // Segundos desde las 00:00 de hoy. Empieza a las 03:41:12 y avanza 1 s por segundo mientras hay sesión.
    property int nowSec: 3 * 3600 + 41 * 60 + 12
    property Timer clockTimer: Timer {
        interval: 1000
        repeat: true
        running: state.loggedIn
        onTriggered: state.tick()
    }

    function pad2(n) { return (n < 10 ? "0" : "") + n }
    function fmtHM(sec) {
        var s = ((sec % 86400) + 86400) % 86400
        return pad2(Math.floor(s / 3600)) + ":" + pad2(Math.floor((s % 3600) / 60))
    }
    function fmtHMS(sec) {
        var s = ((sec % 86400) + 86400) % 86400
        return fmtHM(s) + ":" + pad2(s % 60)
    }
    readonly property string nowHM: fmtHM(nowSec)

    // Estado del enlace con el controlador (RF-17)
    property bool controllerConnected: true
    readonly property string lastDataTime: fmtHMS(nowSec)

    // Condiciones exteriores (RF-02). De madrugada no hay radiación solar.
    property real exteriorTemp: 1.5
    property int exteriorHumidity: 93
    property int exteriorRadiation: 0

    // Estado simulado de los 3 invernaderos (datos de maqueta para navegación)
    // El estado global (Normal/Aviso/Alta/Alarma) NO se guarda aquí: se calcula a partir de sus alarmas (Q-04)
    property var greenhouses: [
        {
            id: 1,
            name: "Invernadero 1",
            crop: "Tomate",
            mode: "Automático", // Automático, Manual
            temp: 7.8,
            humidity: 91,
            radiation: 0,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 44, irrigating: false, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: 41, irrigating: false, sensorOk: true }
            ],
            actuators: {
                heatingOn: false,
                heatingSince: -1,
                windowsPct: 10,
                shadesDeployed: false,
                irrigationA: false,
                irrigationB: false,
                pumpStatus: "OK"
            }
        },
        {
            id: 2,
            name: "Invernadero 2",
            crop: "Tomate",
            mode: "Automático",
            temp: 11.2,
            humidity: 86,
            radiation: 0,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 38, irrigating: false, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: 36, irrigating: false, sensorOk: true }
            ],
            actuators: {
                heatingOn: false,
                heatingSince: -1,
                windowsPct: 0,
                shadesDeployed: false,
                irrigationA: false,
                irrigationB: false,
                pumpStatus: "OK"
            }
        },
        {
            id: 3,
            name: "Invernadero 3",
            crop: "Pimiento",
            mode: "Automático",
            temp: 12.9,
            humidity: 80,
            radiation: 0,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 31, irrigating: false, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: -1, irrigating: false, sensorOk: false }
            ],
            actuators: {
                heatingOn: false,
                heatingSince: -1,
                windowsPct: 0,
                shadesDeployed: false,
                irrigationA: false,
                irrigationB: false,
                pumpStatus: "Avería"
            }
        }
    ]

    // Alarmas activas de demostración (C5 / C6) según el catálogo AL-01..AL-08 de la Tarea 3
    // Cada alarma lleva su icono, su aviso de consecuencia y su destino propios (Q-08)
    property var alarms: [
        {
            id: "AL-01",
            escalationNote: "Si nadie reconoce en 5 min se avisa a más usuarios; a los 10 min se activa la protección automática",
            priority: "CRÍTICA",
            title: "Riesgo de helada",
            shortLabel: "Riesgo de helada",
            greenhouseId: 1,
            greenhouseLabel: "Invernadero 1 · Tomate",
            sectorOrDevice: "Ambiente interior",
            valueIcon: "thermometer",
            currentValue: "7,8 °C",
            threshold: "umbral 8 °C",
            trend: "↓ bajando (-0,6 °C / 30 min)",
            hasTrend: true,
            since: "03:40",
            recommendedAction: "Encender la calefacción y cerrar las ventanas cenitales.",
            actionIcon: "flame",
            actionTarget: "heating",
            actionWarning: "El Invernadero 1 pasará a modo Manual y la alarma quedará reconocida. Solo la operaria o el instalador podrán devolverlo a Automático.",
            ackSubtitle: "Detiene el sonido · NO activa la calefacción",
            escalateAtSec: 3 * 3600 + 50 * 60, // 03:40 + 10 min (RF-19)
            autoProtectionDone: false,
            acknowledged: false,
            acknowledgedBy: "",
            acknowledgedAt: "",
            suppressed: false,
            inhibited: false,
            inhibitReason: "",
            componentId: "T1"
        },
        {
            id: "AL-03",
            escalationNote: "Prioridad Alta: atender en menos de 30 min",
            priority: "ALTA",
            title: "Bomba 2 averiada",
            shortLabel: "Bomba 2 averiada",
            greenhouseId: 3,
            greenhouseLabel: "Invernadero 3 · Pimiento",
            sectorOrDevice: "Bomba 2 · Riego",
            valueIcon: "pump",
            currentValue: "Sin caudal",
            threshold: "orden de marcha activa",
            trend: "Fallo eléctrico (ERR-B02)",
            hasTrend: false,
            since: "Ayer 22:15",
            recommendedAction: "Conmutar a la bomba auxiliar y revisar alimentación y motor.",
            actionIcon: "pump",
            actionTarget: "infra",
            actionWarning: "La alarma quedará reconocida y se abrirá el diagnóstico de la Bomba 2 (C12). La conmutación a la bomba auxiliar la realiza el instalador. No cambia el modo del invernadero.",
            ackSubtitle: "Detiene el sonido · NO conmuta la bomba",
            escalateAtSec: -1,
            autoProtectionDone: false,
            acknowledged: true,
            acknowledgedBy: "Lucía",
            acknowledgedAt: "Ayer 22:21",
            suppressed: false,
            inhibited: false,
            inhibitReason: "",
            componentId: "B2"
        },
        {
            id: "AL-05",
            escalationNote: "El resto de sensores siguen operativos (RNF-05); revisar en el turno",
            priority: "AVISO", // Catálogo Tarea 3: Aviso; solo sería Alta si fuese el sensor de T.ª interior (Q-05)
            title: "Sensor de humedad sin datos",
            shortLabel: "Sector B sin datos",
            greenhouseId: 3,
            greenhouseLabel: "Invernadero 3 · Pimiento",
            sectorOrDevice: "Sector B · Nodo S-3B",
            valueIcon: "droplet",
            currentValue: "Sin datos",
            threshold: "> 10 s sin lectura",
            trend: "Última lectura 03:12 (ERR-S14)",
            hasTrend: false,
            since: "03:12",
            recommendedAction: "Comprobar la conexión y el estado del nodo del sensor.",
            actionIcon: "network",
            actionTarget: "infra",
            actionWarning: "La alarma quedará reconocida y se abrirá el diagnóstico del nodo S-3B (C12). No cambia el modo del invernadero; el resto de sensores siguen operativos (RNF-05).",
            ackSubtitle: "Detiene el sonido · NO repara el sensor",
            escalateAtSec: -1,
            autoProtectionDone: false,
            acknowledged: false,
            acknowledgedBy: "",
            acknowledgedAt: "",
            suppressed: false,
            inhibited: false,
            inhibitReason: "",
            componentId: "S3B"
        },
        {
            id: "AL-02",
            escalationNote: "Revisar durante el turno; pasa a crítica si la T.ª interior baja del umbral de helada",
            priority: "AVISO",
            title: "Prealerta de frío",
            shortLabel: "Prealerta de frío",
            greenhouseId: 2,
            greenhouseLabel: "Invernadero 2 · Tomate",
            sectorOrDevice: "Exterior / Interior",
            valueIcon: "thermometer",
            currentValue: "11,2 °C (ext. 1,5 °C)",
            threshold: "ext. < 3 °C o int. < 10 °C",
            trend: "↓ descenso moderado",
            hasTrend: true,
            since: "02:55",
            recommendedAction: "Comprobar la calefacción y cerrar las ventanas antes de que siga bajando.",
            actionIcon: "thermometer",
            actionTarget: "detail",
            actionWarning: "La alarma quedará reconocida y se abrirá el detalle del Invernadero 2 (C2/C3). No cambia el modo del invernadero.",
            ackSubtitle: "Detiene el sonido · NO actúa sobre el invernadero",
            escalateAtSec: -1,
            autoProtectionDone: false,
            acknowledged: true,
            acknowledgedBy: "Lucía",
            acknowledgedAt: "03:02",
            suppressed: false,
            inhibited: false,
            inhibitReason: "",
            componentId: "T2"
        }
    ]

    // Propuestas de demostración (C4): todas anteriores al inicio del escenario (Q-06)
    property var proposals: [
        {
            id: "PR-104",
            author: "Antonio",
            greenhouseId: 2,
            greenhouseLabel: "Invernadero 2",
            action: "Abrir ventanas y ajustar consigna a 22 °C",
            note: "Se nota mucha condensación en las hojas de tomate.",
            status: "Pendiente",
            time: "Ayer 19:05",
            reviewer: "",
            resolutionNote: ""
        },
        {
            id: "PR-103",
            author: "Antonio",
            greenhouseId: 1,
            greenhouseLabel: "Invernadero 1",
            action: "Regar sector A durante 15 min",
            note: "Sustrato algo seco en la zona sur.",
            status: "Aprobada",
            time: "Ayer 07:35",
            reviewer: "Lucía",
            resolutionNote: "Aprobada y ejecutada"
        },
        {
            id: "PR-102",
            author: "Antonio",
            greenhouseId: 3,
            greenhouseLabel: "Invernadero 3",
            action: "Desplegar mallas de sombreo",
            note: "",
            status: "Rechazada",
            time: "Ayer 07:10",
            reviewer: "Lucía",
            resolutionNote: "Hoy está nublado y la radiación es baja"
        }
    ]

    // Histórico de eventos de demostración (C8): solo lo ocurrido antes de las 03:41 (Q-06)
    property var historyEvents: [
        { time: "03:40", date: "Hoy", type: "Alarma", greenhouse: "Inv. 1", description: "Riesgo de helada · T.ª int. 7,8 °C (umbral 8 °C)", user: "Sistema" },
        { time: "03:12", date: "Hoy", type: "Avería", greenhouse: "Inv. 3", description: "Sensor de humedad Sector B sin datos (ERR-S14)", user: "Sistema" },
        { time: "03:02", date: "Hoy", type: "Alarma", greenhouse: "Inv. 2", description: "Alarma AL-02 reconocida", user: "Lucía" },
        { time: "02:55", date: "Hoy", type: "Alarma", greenhouse: "Inv. 2", description: "Prealerta de frío · T.ª ext. 1,5 °C", user: "Sistema" },
        { time: "22:21", date: "Ayer", type: "Alarma", greenhouse: "Inv. 3", description: "Alarma AL-03 reconocida", user: "Lucía" },
        { time: "22:15", date: "Ayer", type: "Avería", greenhouse: "Inv. 3", description: "Bomba 2 sin caudal con orden de marcha (ERR-B02)", user: "Sistema" },
        { time: "19:20", date: "Ayer", type: "Configuración", greenhouse: "Inv. 3", description: "Programación de riego Sector A actualizada (13:00)", user: "Lucía" },
        { time: "19:05", date: "Ayer", type: "Propuesta", greenhouse: "Inv. 2", description: "Propuesta PR-104 creada: abrir ventanas y consigna 22 °C", user: "Antonio" }
    ]

    // Nodos de infraestructura de demostración (C11 / C12)
    property var infraNodes: [
        { id: "T1", name: "Sensor T.ª / HR Interior", greenhouse: "Invernadero 1", sector: "General", kind: "Sensor", status: "OK", lastValue: "7,8 °C / 91 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false, inhibitReason: "" },
        { id: "C1", name: "Calefacción Inv. 1", greenhouse: "Invernadero 1", sector: "General", kind: "Actuador", status: "OK", lastValue: "Apagada (Auto)", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false, inhibitReason: "" },
        { id: "T2", name: "Sensor T.ª / HR Interior", greenhouse: "Invernadero 2", sector: "General", kind: "Sensor", status: "OK", lastValue: "11,2 °C / 86 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false, inhibitReason: "" },
        { id: "S3A", name: "Sensor Humedad Suelo A", greenhouse: "Invernadero 3", sector: "Sector A", kind: "Sensor", status: "OK", lastValue: "31 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false, inhibitReason: "" },
        { id: "S3B", name: "Sensor Humedad Suelo B", greenhouse: "Invernadero 3", sector: "Sector B", kind: "Sensor", status: "Sin datos", lastValue: "Sin datos (últ. 34 %)", lastTime: "03:12:04", errorCode: "ERR-S14 · Timeout nodo", hasAux: false, auxActive: false, inhibited: false, inhibitReason: "" },
        { id: "B2", name: "Bomba de riego 2", greenhouse: "Invernadero 3", sector: "Riego", kind: "Actuador", status: "Avería", lastValue: "Sin caudal", lastTime: "Ayer 22:15:08", errorCode: "ERR-B02 · Sobrecarga motor", hasAux: true, auxActive: false, inhibited: false, inhibitReason: "" }
    ]

    // Umbrales de alarma APLICADOS (C10). La vista edita una copia y solo se copian aquí al confirmar (Q-12)
    property int frostTempThreshold: 8
    property int preAlertExtTemp: 3
    property int preAlertIntTemp: 10
    property int highTempThreshold: 32
    property real hysteresisDeg: 1.0
    property int hysteresisMin: 5
    property int escalationNotifyMin: 5
    property int escalationAutoHeatMin: 10

    // Valores de fábrica (restaurables solo por el instalador)
    readonly property var thresholdDefaults: ({
        frostTempThreshold: 8, preAlertExtTemp: 3, preAlertIntTemp: 10, highTempThreshold: 32,
        hysteresisDeg: 1.0, hysteresisMin: 5, escalationNotifyMin: 5, escalationAutoHeatMin: 10
    })

    // Rangos válidos (Q-12): se muestran junto a cada control y se impide salir de ellos
    readonly property var thresholdRanges: ({
        frostTempThreshold: { min: 2, max: 10, step: 1, unit: "°C" },
        preAlertExtTemp: { min: -2, max: 8, step: 1, unit: "°C" },
        preAlertIntTemp: { min: 4, max: 14, step: 1, unit: "°C" },
        highTempThreshold: { min: 26, max: 40, step: 1, unit: "°C" },
        hysteresisDeg: { min: 0.5, max: 3.0, step: 0.5, unit: "°C" },
        hysteresisMin: { min: 1, max: 15, step: 1, unit: "min" },
        escalationNotifyMin: { min: 1, max: 15, step: 1, unit: "min" },
        escalationAutoHeatMin: { min: 2, max: 30, step: 1, unit: "min" }
    })

    // Toast visual de realimentación inmediata (RNF-04)
    property string toastMessage: ""
    property bool toastVisible: false

    // Estado del diálogo modal único CM (RF-09)
    // confirmGroups: [{ label: "Motivo", options: ["A", "B", "Otro"] }, ...]; el callback recibe un array con lo elegido
    property bool confirmOpen: false
    property string confirmTitle: ""
    property string confirmBody: ""
    property string confirmWarning: ""
    property string confirmButtonText: "Confirmar"
    property bool confirmIsDanger: false
    property var confirmGroups: []
    property var confirmCallback: null

    // Contadores derivados (las alarmas inhibidas no cuentan)
    readonly property int criticalAlarmCount: countAlarmsByPriority("CRÍTICA")
    readonly property int highAlarmCount: countAlarmsByPriority("ALTA")
    readonly property int warningAlarmCount: countAlarmsByPriority("AVISO")
    readonly property int activeAlarmCount: criticalAlarmCount + highAlarmCount + warningAlarmCount
    readonly property int pendingProposalsCount: {
        var c = 0;
        for (var i = 0; i < proposals.length; i++) {
            if (proposals[i].status === "Pendiente") c++;
        }
        return c;
    }

    function countAlarmsByPriority(prio) {
        var c = 0;
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].priority === prio && !alarms[i].inhibited) c++;
        }
        return c;
    }

    function priorityRank(prio) {
        if (prio === "CRÍTICA") return 0
        if (prio === "ALTA") return 1
        if (prio === "AVISO") return 2
        return 3
    }

    function getMostSevereAlarm() {
        var best = null;
        for (var i = 0; i < alarms.length; i++) {
            var a = alarms[i];
            if (a.inhibited) continue;
            // A igual prioridad, primero la que está sin reconocer
            if (!best || priorityRank(a.priority) < priorityRank(best.priority)
                    || (priorityRank(a.priority) === priorityRank(best.priority) && best.acknowledged && !a.acknowledged))
                best = a;
        }
        return best;
    }

    // Alarmas activas (no inhibidas) de un invernadero, ordenadas por prioridad
    function alarmsForGreenhouse(ghId) {
        var list = [];
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].greenhouseId === ghId && !alarms[i].inhibited) list.push(alarms[i]);
        }
        list.sort(function(a, b) { return priorityRank(a.priority) - priorityRank(b.priority) });
        return list;
    }

    // Estado global del invernadero = su alarma activa más grave (Q-04)
    // Devuelve "ALARMA" (crítica), "ALTA", "AVISO" o "NORMAL"
    function greenhouseStatus(ghId) {
        var list = alarmsForGreenhouse(ghId);
        if (list.length === 0) return "NORMAL";
        if (list[0].priority === "CRÍTICA") return "ALARMA";
        return list[0].priority;
    }

    function greenhouseStatusLabel(ghId) {
        var s = greenhouseStatus(ghId);
        if (s === "ALARMA") return "Alarma crítica";
        if (s === "ALTA") return "Alarma alta";
        if (s === "AVISO") return "Aviso";
        return "Normal";
    }

    // Resumen de una línea para la tarjeta de C1: «Bomba 2 averiada · Sector B sin datos»
    function greenhouseAlarmSummary(ghId) {
        var list = alarmsForGreenhouse(ghId);
        var parts = [];
        for (var i = 0; i < list.length; i++) parts.push(list[i].shortLabel);
        return parts.join(" · ");
    }

    function getGreenhouse(ghId) {
        for (var i = 0; i < greenhouses.length; i++) {
            if (greenhouses[i].id === ghId) return greenhouses[i];
        }
        return greenhouses[0];
    }

    function getAlarm(alId) {
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].id === alId) return alarms[i];
        }
        return alarms.length > 0 ? alarms[0] : null;
    }

    function getInfraNode(nodeId) {
        for (var i = 0; i < infraNodes.length; i++) {
            if (infraNodes[i].id === nodeId) return infraNodes[i];
        }
        return infraNodes[0];
    }

    function hasActiveAlarmForGreenhouse(ghId) {
        return alarmsForGreenhouse(ghId).length > 0;
    }

    // Cultivos presentes actualmente en los invernaderos (para el filtro dinámico de C1)
    function activeCropFilters() {
        var list = ["Todos"];
        for (var i = 0; i < greenhouses.length; i++) {
            var c = greenhouses[i].crop;
            if (list.indexOf(c) === -1) list.push(c);
        }
        return list;
    }

    function canChangeCrop() {
        return currentUserRole === "operaria" || currentUserRole === "instalador";
    }

    function changeGreenhouseCrop(ghId, newCrop) {
        var g = getGreenhouse(ghId);
        if (!g || !newCrop || g.crop === newCrop) return;
        var oldCrop = g.crop;
        updateGreenhouse(ghId, { crop: newCrop }, null);
        // Mantener coherente la etiqueta de las alarmas asociadas a este invernadero
        var alCopy = alarms.slice();
        for (var i = 0; i < alCopy.length; i++) {
            if (alCopy[i].greenhouseId === ghId) {
                alCopy[i] = Object.assign({}, alCopy[i], { greenhouseLabel: g.name + " · " + newCrop });
            }
        }
        alarms = alCopy;
        // Si el filtro activo ya no coincide con ningún invernadero, volver a "Todos"
        if (cropFilter !== "Todos" && activeCropFilters().indexOf(cropFilter) === -1) {
            cropFilter = "Todos";
        }
        appendEvent("Configuración", "Inv. " + ghId, "Cultivo cambiado de " + oldCrop + " a " + newCrop);
        showToast("Cultivo de " + g.name + " cambiado a " + newCrop);
    }

    function requestChangeCrop(gh) {
        if (!gh || !canChangeCrop()) return;
        requestConfirm(
            "Cambiar cultivo · " + gh.name,
            "Cultivo actual: " + gh.crop + ". Selecciona el nuevo cultivo asignado a " + gh.name + ".",
            "Se actualizará el cultivo en la vista general, las alarmas y la programación.",
            "Guardar cultivo",
            false,
            function(sel) {
                var chosen = sel[0];
                if (chosen && chosen !== gh.crop) changeGreenhouseCrop(gh.id, chosen);
            },
            [ { label: "Nuevo cultivo", options: availableCrops } ]
        );
    }

    // ---------------- Permisos por rol (matriz Tarea 3 apartado 4.c + RF-15 + RF-20) ----------------
    function canControlManually(ghId) {
        return currentUserRole === "operaria" || currentUserRole === "instalador";
    }

    function canExecuteEmergencyAction(alarmObj) {
        if (!alarmObj) return false;
        if (currentUserRole === "operaria" || currentUserRole === "instalador") return true;
        // RF-20: el agricultor solo puede ejecutar la acción recomendada de una alarma crítica activa
        return currentUserRole === "agricultor" && alarmObj.priority === "CRÍTICA";
    }

    function canApproveProposals() {
        return currentUserRole === "operaria";
    }

    function canCreateProposal() {
        return currentUserRole === "agricultor";
    }

    function canEditSchedule() {
        return currentUserRole === "operaria" && !isPanel;
    }

    // C10: el agricultor no tiene acceso a los umbrales (ni en PC ni en panel)
    function canViewThresholds() {
        return currentUserRole !== "agricultor";
    }

    function canEditThresholds() {
        return (currentUserRole === "operaria" || currentUserRole === "instalador") && !isPanel;
    }

    function canAccessInfrastructure() {
        return currentUserRole === "operaria" || currentUserRole === "instalador";
    }

    function canDiagnoseAndInhibit() {
        return currentUserRole === "instalador";
    }

    // C12: conmutar a la bomba auxiliar es una intervención técnica del instalador (la operaria solo consulta)
    function canSwitchAuxPump() {
        return currentUserRole === "instalador";
    }

    // C7/C8: el agricultor solo ve las últimas 24 h de su invernadero
    function canViewAllTrends() {
        return currentUserRole !== "agricultor";
    }

    // Inhibir: solo alarmas de prioridad Aviso o Alta (nunca críticas)
    function canInhibitNode(nodeId) {
        if (!canDiagnoseAndInhibit()) return false;
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].componentId === nodeId && alarms[i].priority === "CRÍTICA") return false;
        }
        return true;
    }

    // ---------------- Sesión y navegación ----------------
    function loginAs(role, platform) {
        if (platform) platformMode = platform;
        currentUserRole = role;
        if (role === "agricultor") {
            currentUserName = "Antonio";
            currentUserRoleLabel = "Agricultor";
            selectedGreenhouseId = agricultorGreenhouseId;
        } else if (role === "instalador") {
            currentUserName = "Raúl";
            currentUserRoleLabel = "Instalador";
        } else {
            currentUserName = "Lucía";
            currentUserRoleLabel = "Operaria de planta";
        }
        loggedIn = true;
        currentRoute = "overview";
        showToast("Sesión iniciada como " + currentUserName + " (" + currentUserRoleLabel + ")");
    }

    function logout() {
        loggedIn = false;
        currentRoute = "overview";
    }

    function openGreenhouse(ghId) {
        selectedGreenhouseId = ghId;
        currentRoute = "detail";
    }

    function openAlarmDetail(alId) {
        selectedAlarmId = alId;
        currentRoute = "alarmDetail";
    }

    function updateAlarm(alId, changes) {
        var copy = alarms.slice();
        for (var i = 0; i < copy.length; i++) {
            if (copy[i].id === alId) copy[i] = Object.assign({}, copy[i], changes);
        }
        alarms = copy;
    }

    function updateGreenhouse(ghId, changes, actuatorChanges) {
        var ghs = greenhouses.slice();
        for (var i = 0; i < ghs.length; i++) {
            if (ghs[i].id === ghId) {
                var g = Object.assign({}, ghs[i], changes || {});
                if (actuatorChanges) g.actuators = Object.assign({}, ghs[i].actuators, actuatorChanges);
                ghs[i] = g;
            }
        }
        greenhouses = ghs;
    }

    // Demo: vuelve a lanzar la helada de AL-01 con la hora actual del reloj de demostración
    function triggerSimulatedFrost() {
        selectedAlarmId = "AL-01";
        updateAlarm("AL-01", {
            acknowledged: false, acknowledgedBy: "", acknowledgedAt: "",
            since: nowHM, escalateAtSec: nowSec + escalationAutoHeatMin * 60, autoProtectionDone: false,
            inhibited: false
        });
        updateGreenhouse(1, { mode: "Automático", temp: 7.8 }, { heatingOn: false, heatingSince: -1, windowsPct: 10 });
        appendSystemEvent("Alarma", "Inv. 1", "Riesgo de helada · T.ª int. 7,8 °C (umbral " + frostTempThreshold + " °C)");
        currentRoute = "alarmDetail";
        showToast("Demo: alarma crítica AL-01 abierta automáticamente (C6)");
    }

    // Avance del reloj y escalado automático de RF-19 si nadie reconoce la alarma crítica
    function tick() {
        nowSec = nowSec + 1;
        for (var i = 0; i < alarms.length; i++) {
            var a = alarms[i];
            if (a.escalateAtSec >= 0 && !a.acknowledged && !a.autoProtectionDone && !a.inhibited && nowSec >= a.escalateAtSec) {
                updateAlarm(a.id, { autoProtectionDone: true });
                if (a.actionTarget === "heating") {
                    updateGreenhouse(a.greenhouseId, null, { heatingOn: true, heatingSince: nowSec, windowsPct: 0 });
                    appendSystemEvent("Alarma", "Inv. " + a.greenhouseId, "Protección antihelada automática activada (RF-19): calefacción ON y ventanas cerradas");
                    showToast("Protección antihelada automática activada en Invernadero " + a.greenhouseId);
                }
            }
        }
    }

    // ---------------- Diálogo de confirmación CM ----------------
    function requestConfirm(title, body, warning, btnText, isDanger, callback, groups) {
        confirmTitle = title;
        confirmBody = body;
        confirmWarning = warning || "";
        confirmButtonText = btnText || "Confirmar";
        confirmIsDanger = !!isDanger;
        confirmGroups = groups || [];
        confirmCallback = callback;
        confirmOpen = true;
    }

    function acceptConfirm(selections) {
        var cb = confirmCallback;
        confirmOpen = false;
        confirmCallback = null;
        confirmGroups = [];
        if (cb) cb(selections || []);
    }

    function cancelConfirm() {
        confirmOpen = false;
        confirmCallback = null;
        confirmGroups = [];
    }

    function showToast(msg) {
        toastMessage = msg;
        toastVisible = false;
        toastVisible = true;
    }

    // ---------------- Histórico (C8) ----------------
    function appendEventAs(type, ghLabel, desc, user) {
        var evs = historyEvents.slice();
        evs.unshift({
            time: nowHM,
            date: "Hoy",
            type: type,
            greenhouse: ghLabel,
            description: desc,
            user: user
        });
        historyEvents = evs;
    }

    function appendEvent(type, ghLabel, desc) {
        appendEventAs(type, ghLabel, desc, currentUserName);
    }

    function appendSystemEvent(type, ghLabel, desc) {
        appendEventAs(type, ghLabel, desc, "Sistema");
    }

    // ---------------- Alarmas ----------------
    function acknowledgeAlarm(alId) {
        var al = getAlarm(alId);
        if (!al || al.acknowledged) return;
        updateAlarm(alId, { acknowledged: true, acknowledgedBy: currentUserName, acknowledgedAt: nowHM });
        appendEvent("Alarma", "Inv. " + al.greenhouseId, "Alarma " + alId + " reconocida y silenciada");
        showToast("Alarma " + alId + " reconocida por " + currentUserName + " (sonido silenciado, sigue visible)");
    }

    function executeRecommendedForAlarm(alId) {
        var al = getAlarm(alId);
        if (!al) return;
        if (al.actionTarget === "heating") {
            updateGreenhouse(al.greenhouseId, { mode: "Manual" }, { heatingOn: true, heatingSince: nowSec, windowsPct: 0 });
            acknowledgeAlarm(al.id);
            appendEvent("Acción manual", "Inv. " + al.greenhouseId, "Acción recomendada ejecutada: calefacción ON y ventanas cerradas (Manual)");
            if (currentUserRole === "agricultor") {
                // RF-20: Antonio no puede volver a Automático; se avisa a la operaria para que lo haga (Q-07, T8 d13)
                appendSystemEvent("Acción manual", "Inv. " + al.greenhouseId, "Aviso a la operaria: Invernadero " + al.greenhouseId + " en Manual tras acción de emergencia de " + currentUserName);
            }
            selectedGreenhouseId = al.greenhouseId;
            currentRoute = "detail";
            showToast("Calefacción encendida y ventanas cerradas en Invernadero " + al.greenhouseId + " (modo Manual)");
        } else if (al.actionTarget === "infra") {
            acknowledgeAlarm(al.id);
            selectedComponentId = al.componentId;
            if (canAccessInfrastructure()) {
                currentRoute = "infrastructure";
            } else {
                openGreenhouse(al.greenhouseId);
            }
            showToast("Alarma " + al.id + " reconocida · diagnóstico de " + al.sectorOrDevice + " abierto");
        } else {
            acknowledgeAlarm(al.id);
            openGreenhouse(al.greenhouseId);
            showToast("Alarma " + al.id + " reconocida · revisa el Invernadero " + al.greenhouseId);
        }
    }

    // ---------------- Actuadores y modo (C3) ----------------
    function toggleGreenhouseActuator(ghId, field) {
        var g = getGreenhouse(ghId);
        var acts = Object.assign({}, g.actuators);
        var label = "";
        if (field === "heatingOn") {
            acts.heatingOn = !acts.heatingOn;
            acts.heatingSince = acts.heatingOn ? nowSec : -1;
            label = acts.heatingOn ? "Calefacción encendida" : "Calefacción apagada";
        } else if (field === "windowsPct") {
            acts.windowsPct = acts.windowsPct > 0 ? 0 : 30;
            label = acts.windowsPct > 0 ? "Ventanas abiertas al 30 %" : "Ventanas cerradas";
        } else if (field === "shadesDeployed") {
            acts.shadesDeployed = !acts.shadesDeployed;
            label = acts.shadesDeployed ? "Mallas desplegadas" : "Mallas recogidas";
        } else if (field === "irrigationA") {
            acts.irrigationA = !acts.irrigationA;
            label = acts.irrigationA ? "Riego Sector A iniciado" : "Riego Sector A detenido";
        } else if (field === "irrigationB") {
            acts.irrigationB = !acts.irrigationB;
            label = acts.irrigationB ? "Riego Sector B iniciado" : "Riego Sector B detenido";
        }
        updateGreenhouse(ghId, { mode: "Manual" }, acts);
        appendEvent("Acción manual", "Inv. " + ghId, label + " (cambio a Manual)");
        showToast(label + " en Invernadero " + ghId + " · Modo Manual");
    }

    function setGreenhouseMode(ghId, newMode) {
        updateGreenhouse(ghId, { mode: newMode }, null);
        appendEvent("Acción manual", "Inv. " + ghId, "Modo cambiado a " + newMode);
        showToast("Invernadero " + ghId + " en modo " + newMode);
    }

    // ---------------- Propuestas (C4) ----------------
    function nextProposalId() {
        var maxN = 0;
        for (var i = 0; i < proposals.length; i++) {
            var n = parseInt(proposals[i].id.replace("PR-", ""), 10);
            if (n > maxN) maxN = n;
        }
        return "PR-" + (maxN + 1);
    }

    function addProposal(ghId, actionText, noteText) {
        var list = proposals.slice();
        var newId = nextProposalId();
        list.unshift({
            id: newId,
            author: currentUserName,
            greenhouseId: ghId,
            greenhouseLabel: "Invernadero " + ghId,
            action: actionText,
            note: noteText,
            status: "Pendiente",
            time: nowHM,
            reviewer: "",
            resolutionNote: ""
        });
        proposals = list;
        appendEvent("Propuesta", "Inv. " + ghId, "Propuesta " + newId + " creada: " + actionText);
        showToast("Propuesta " + newId + " enviada a la operaria de planta (pendiente de aprobación)");
    }

    function resolveProposal(propId, approve, reason) {
        var list = proposals.slice();
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === propId) {
                var p = Object.assign({}, list[i]);
                p.status = approve ? "Aprobada" : "Rechazada";
                p.reviewer = currentUserName;
                p.resolutionNote = approve ? "Aprobada y aplicada" : (reason || "Rechazada por criterio técnico");
                list[i] = p;
                appendEvent("Propuesta", "Inv. " + p.greenhouseId, "Propuesta " + propId + " " + p.status.toLowerCase() + (approve ? "" : (" · motivo: " + p.resolutionNote)));
                showToast("Propuesta " + propId + " " + p.status.toLowerCase() + " por " + currentUserName);
            }
        }
        proposals = list;
    }

    // Motivos predefinidos de rechazo (botones de opción en CM; «Otro» permite escribir en el PC) (Q-11)
    readonly property var rejectReasons: [
        "Condiciones meteorológicas no recomendables",
        "Ya se ha actuado sobre el invernadero",
        "Contradice la programación vigente",
        "Otro"
    ]

    function requestRejectProposal(p) {
        requestConfirm(
            "Rechazar propuesta " + p.id,
            "Propuesta de " + p.author + " para " + p.greenhouseLabel + ": «" + p.action + "».\nSe notificará el motivo a " + p.author + ".",
            "",
            "Rechazar con motivo",
            false,
            function(sel) { resolveProposal(p.id, false, sel[0]); },
            [ { label: "Motivo del rechazo", options: rejectReasons } ]
        )
    }

    function requestApproveProposal(p) {
        requestConfirm(
            "Aprobar y ejecutar propuesta " + p.id,
            "Se aplicará en " + p.greenhouseLabel + ": " + p.action + ".",
            "",
            "Aprobar y ejecutar",
            false,
            function() { resolveProposal(p.id, true, ""); }
        )
    }

    function requestCancelProposal(p) {
        requestConfirm(
            "Cancelar tu propuesta " + p.id,
            "Se retirará la propuesta «" + p.action + "» para " + p.greenhouseLabel + ". La operaria ya no la verá como pendiente.",
            "",
            "Cancelar propuesta",
            false,
            function() { cancelProposal(p.id); }
        )
    }

    // El autor puede cancelar su propia propuesta mientras esté pendiente (C4 Tarea 3, H3)
    function cancelProposal(propId) {
        var list = proposals.slice();
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === propId && list[i].status === "Pendiente" && list[i].author === currentUserName) {
                var p = Object.assign({}, list[i]);
                p.status = "Cancelada";
                p.reviewer = currentUserName;
                p.resolutionNote = "Cancelada por su autor";
                list[i] = p;
                appendEvent("Propuesta", "Inv. " + p.greenhouseId, "Propuesta " + propId + " cancelada por su autor");
                showToast("Propuesta " + propId + " cancelada");
            }
        }
        proposals = list;
    }

    // ---------------- Infraestructura (C11 / C12) ----------------
    function updateInfraNode(nodeId, changes) {
        var list = infraNodes.slice();
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === nodeId) list[i] = Object.assign({}, list[i], changes);
        }
        infraNodes = list;
    }

    function switchToAuxPump(nodeId) {
        var n = getInfraNode(nodeId);
        updateInfraNode(nodeId, { auxActive: true, status: "OK", lastValue: "Bomba auxiliar activa", errorCode: "Conmutada a auxiliar" });
        appendEvent("Intervención", n.greenhouse, "Conmutación a bomba auxiliar en " + n.name);
        showToast("Conmutación a bomba auxiliar registrada");
    }

    // Inhibición con motivo y duración (máx. 8 h); marca como inhibidas las alarmas no críticas del componente
    function inhibitNode(nodeId, reason, hours) {
        var n = getInfraNode(nodeId);
        var untilTxt = fmtHM(nowSec + hours * 3600);
        updateInfraNode(nodeId, { inhibited: true, inhibitReason: reason + " · hasta las " + untilTxt });
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].componentId === nodeId && alarms[i].priority !== "CRÍTICA")
                updateAlarm(alarms[i].id, { inhibited: true, inhibitReason: reason + " · hasta las " + untilTxt + " (" + currentUserName + ")" });
        }
        appendEvent("Intervención", n.greenhouse, "Alarmas de " + n.name + " inhibidas " + hours + " h · motivo: " + reason);
        showToast("Alarmas de " + n.id + " inhibidas hasta las " + untilTxt);
    }

    function removeInhibition(nodeId) {
        var n = getInfraNode(nodeId);
        updateInfraNode(nodeId, { inhibited: false, inhibitReason: "" });
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].componentId === nodeId) updateAlarm(alarms[i].id, { inhibited: false, inhibitReason: "" });
        }
        appendEvent("Intervención", n.greenhouse, "Inhibición retirada en " + n.name);
        showToast("Inhibición retirada");
    }

    // ---------------- Umbrales (C10) ----------------
    function applyThresholds(values) {
        frostTempThreshold = values.frostTempThreshold;
        preAlertExtTemp = values.preAlertExtTemp;
        preAlertIntTemp = values.preAlertIntTemp;
        highTempThreshold = values.highTempThreshold;
        hysteresisDeg = values.hysteresisDeg;
        hysteresisMin = values.hysteresisMin;
        escalationNotifyMin = values.escalationNotifyMin;
        escalationAutoHeatMin = values.escalationAutoHeatMin;
    }
}
