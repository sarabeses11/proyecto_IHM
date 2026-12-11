pragma Singleton
import QtQuick

// Estado de demostración del prototipo navegable (sin conexión a simulador ni lógica de backend)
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
    property string cropFilter: "Todos" // Todos, Tomate, Pimiento

    // Usuario y rol activo (RF-15, RF-20)
    // Roles: "agricultor" (Antonio), "operaria" (Lucía), "instalador" (Raúl)
    property string currentUserRole: "operaria"
    property string currentUserName: "Lucía"
    property string currentUserRoleLabel: "Operaria de planta"

    // Estado del enlace con el controlador (RF-17)
    property bool controllerConnected: true
    property string lastDataTime: "03:41:12"

    // Condiciones exteriores (RF-02)
    property real exteriorTemp: 1.5
    property int exteriorHumidity: 93
    property int exteriorRadiation: 0

    // Estado simulado de los 3 invernaderos (datos de maqueta para navegación)
    property var greenhouses: [
        {
            id: 1,
            name: "Invernadero 1",
            crop: "Tomate",
            status: "ALARMA", // NORMAL, AVISO, ALARMA
            mode: "Automático", // Automático, Manual
            temp: 7.8,
            humidity: 91,
            radiation: 15,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 44, irrigating: false, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: 41, irrigating: false, sensorOk: true }
            ],
            actuators: {
                heatingOn: false,
                windowsPct: 10,
                shadesDeployed: false,
                irrigationA: false,
                pumpStatus: "OK"
            }
        },
        {
            id: 2,
            name: "Invernadero 2",
            crop: "Tomate",
            status: "AVISO",
            mode: "Automático",
            temp: 11.2,
            humidity: 86,
            radiation: 20,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 38, irrigating: false, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: 36, irrigating: false, sensorOk: true }
            ],
            actuators: {
                heatingOn: false,
                windowsPct: 0,
                shadesDeployed: false,
                irrigationA: false,
                pumpStatus: "OK"
            }
        },
        {
            id: 3,
            name: "Invernadero 3",
            crop: "Pimiento",
            status: "NORMAL",
            mode: "Automático",
            temp: 18.4,
            humidity: 72,
            radiation: 320,
            sectors: [
                { id: "A", name: "Sector A", soilMoisture: 31, irrigating: true, sensorOk: true },
                { id: "B", name: "Sector B", soilMoisture: -1, irrigating: false, sensorOk: false }
            ],
            actuators: {
                heatingOn: false,
                windowsPct: 30,
                shadesDeployed: false,
                irrigationA: true,
                pumpStatus: "Avería"
            }
        }
    ]

    // Alarmas activas de demostración (C5 / C6)
    property var alarms: [
        {
            id: "AL-01",
            priority: "CRÍTICA",
            title: "Riesgo de helada",
            greenhouseId: 1,
            greenhouseLabel: "Invernadero 1 · Tomate",
            sectorOrDevice: "Ambiente interior",
            currentValue: "7,8 °C",
            threshold: "umbral 8 °C",
            trend: "↓ bajando (-0,6 °C / 30 min)",
            since: "03:40",
            recommendedAction: "Encender la calefacción y cerrar las ventanas cenitales.",
            acknowledged: false,
            acknowledgedBy: "",
            acknowledgedAt: "",
            escalationText: "Protección antihelada automática en 08:40 si no se reconoce",
            suppressed: false,
            inhibited: false,
            componentId: "T1"
        },
        {
            id: "AL-03",
            priority: "ALTA",
            title: "Bomba 2 averiada",
            greenhouseId: 3,
            greenhouseLabel: "Invernadero 3 · Pimiento",
            sectorOrDevice: "Bomba 2 · Riego",
            currentValue: "Sin caudal",
            threshold: "Orden marcha activa",
            trend: "Fallo eléctrico (ERR-B02)",
            since: "10:15",
            recommendedAction: "Conmutar a la bomba auxiliar y revisar alimentación y motor.",
            acknowledged: false,
            acknowledgedBy: "",
            acknowledgedAt: "",
            escalationText: "Atender en < 30 min",
            suppressed: false,
            inhibited: false,
            componentId: "B2"
        },
        {
            id: "AL-05",
            priority: "ALTA",
            title: "Sensor de humedad sin datos",
            greenhouseId: 3,
            greenhouseLabel: "Invernadero 3 · Pimiento",
            sectorOrDevice: "Sector B · Nodo S-3B",
            currentValue: "Sin datos",
            threshold: "> 10 s sin lectura",
            trend: "Última lectura 03:12 (ERR-S14)",
            since: "03:12",
            recommendedAction: "Comprobar conexión y estado del nodo del sensor.",
            acknowledged: false,
            acknowledgedBy: "",
            acknowledgedAt: "",
            escalationText: "El resto de sensores siguen operativos (RNF-05)",
            suppressed: false,
            inhibited: false,
            componentId: "S3B"
        },
        {
            id: "AL-02",
            priority: "AVISO",
            title: "Prealerta de frío",
            greenhouseId: 2,
            greenhouseLabel: "Invernadero 2 · Tomate",
            sectorOrDevice: "Exterior / Interior",
            currentValue: "11,2 °C (ext. 1,5 °C)",
            threshold: "ext. < 3 °C o int. < 10 °C",
            trend: "↓ descenso moderado",
            since: "02:55",
            recommendedAction: "Comprobar calefacción y cerrar ventanas antes de la noche.",
            acknowledged: true,
            acknowledgedBy: "Lucía",
            acknowledgedAt: "03:02",
            escalationText: "Revisar durante el turno",
            suppressed: false,
            inhibited: false,
            componentId: "T2"
        }
    ]

    // Propuestas de demostración (C4)
    property var proposals: [
        {
            id: "PR-104",
            author: "Antonio",
            greenhouseId: 2,
            greenhouseLabel: "Invernadero 2",
            action: "Abrir ventanas y ajustar consigna a 22 °C",
            note: "Se nota mucha condensación en las hojas de tomate.",
            status: "Pendiente",
            time: "07:32",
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
            time: "07:35",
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
            time: "07:10",
            reviewer: "Lucía",
            resolutionNote: "Hoy está nublado y radiación baja"
        }
    ]

    // Histórico de eventos de demostración (C8)
    property var historyEvents: [
        { time: "05:10", date: "Hoy", type: "Alarma", greenhouse: "Inv. 1", description: "Alarma cerrada (T.ª ≥ 9 °C durante 5 min)", user: "Sistema" },
        { time: "05:10", date: "Hoy", type: "Acción manual", greenhouse: "Inv. 1", description: "Vuelta a modo Automático", user: "Lucía" },
        { time: "03:42", date: "Hoy", type: "Acción manual", greenhouse: "Inv. 1", description: "Calefacción encendida y ventanas cerradas (Manual)", user: "Lucía" },
        { time: "03:41", date: "Hoy", type: "Alarma", greenhouse: "Inv. 1", description: "Alarma AL-01 reconocida", user: "Lucía" },
        { time: "03:40", date: "Hoy", type: "Alarma", greenhouse: "Inv. 1", description: "Riesgo de helada · T.ª int. 7,8 °C (umbral 8 °C)", user: "Sistema" },
        { time: "03:12", date: "Hoy", type: "Avería", greenhouse: "Inv. 3", description: "Sensor de humedad Sector B sin datos (ERR-S14)", user: "Sistema" },
        { time: "02:55", date: "Hoy", type: "Alarma", greenhouse: "Inv. 2", description: "Prealerta de frío · T.ª ext. 1,5 °C", user: "Sistema" },
        { time: "Ayer 19:20", date: "Ayer", type: "Configuración", greenhouse: "Inv. 3", description: "Programación de riego Sector A actualizada (13:00)", user: "Lucía" }
    ]

    // Nodos de infraestructura de demostración (C11 / C12)
    property var infraNodes: [
        { id: "T1", name: "Sensor T.ª / HR Interior", greenhouse: "Invernadero 1", sector: "General", kind: "Sensor", status: "OK", lastValue: "7,8 °C / 91 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false },
        { id: "C1", name: "Calefacción Inv. 1", greenhouse: "Invernadero 1", sector: "General", kind: "Actuador", status: "OK", lastValue: "Apagada (Auto)", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false },
        { id: "T2", name: "Sensor T.ª / HR Interior", greenhouse: "Invernadero 2", sector: "General", kind: "Sensor", status: "OK", lastValue: "11,2 °C / 86 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false },
        { id: "S3A", name: "Sensor Humedad Suelo A", greenhouse: "Invernadero 3", sector: "Sector A", kind: "Sensor", status: "OK", lastValue: "31 %", lastTime: "03:41:12", errorCode: "—", hasAux: false, auxActive: false, inhibited: false },
        { id: "S3B", name: "Sensor Humedad Suelo B", greenhouse: "Invernadero 3", sector: "Sector B", kind: "Sensor", status: "Sin datos", lastValue: "Sin datos (últ. 34 %)", lastTime: "03:12:04", errorCode: "ERR-S14 · Timeout nodo", hasAux: false, auxActive: false, inhibited: false },
        { id: "B2", name: "Bomba de riego 2", greenhouse: "Invernadero 3", sector: "Riego", kind: "Actuador", status: "Avería", lastValue: "Sin caudal", lastTime: "10:15:08", errorCode: "ERR-B02 · Sobrecarga motor", hasAux: true, auxActive: false, inhibited: false }
    ]

    // Umbrales de alarma de demostración (C10)
    property int frostTempThreshold: 8
    property int preAlertExtTemp: 3
    property int preAlertIntTemp: 10
    property int highTempThreshold: 32
    property int hysteresisDeg: 1
    property int escalationNotifyMin: 5
    property int escalationAutoHeatMin: 10

    // Toast visual de realimentación inmediata (RNF-04)
    property string toastMessage: ""
    property bool toastVisible: false

    // Estado del diálogo modal único CM (RF-09)
    property bool confirmOpen: false
    property string confirmTitle: ""
    property string confirmBody: ""
    property string confirmWarning: ""
    property string confirmButtonText: "Confirmar"
    property bool confirmIsDanger: false
    property var confirmCallback: null

    // Contadores derivados
    readonly property int criticalAlarmCount: countAlarmsByPriority("CRÍTICA")
    readonly property int highAlarmCount: countAlarmsByPriority("ALTA")
    readonly property int warningAlarmCount: countAlarmsByPriority("AVISO")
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

    function getMostSevereAlarm() {
        var order = ["CRÍTICA", "ALTA", "AVISO"];
        for (var p = 0; p < order.length; p++) {
            for (var i = 0; i < alarms.length; i++) {
                if (alarms[i].priority === order[p] && !alarms[i].inhibited) {
                    return alarms[i];
                }
            }
        }
        return null;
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
        for (var i = 0; i < alarms.length; i++) {
            if (alarms[i].greenhouseId === ghId && !alarms[i].inhibited) return true;
        }
        return false;
    }

    // Permisos por rol (matriz Tarea 3 apartado 4.c + RF-15 + RF-20)
    function canControlManually(ghId) {
        if (currentUserRole === "operaria" || currentUserRole === "instalador") return true;
        return false;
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

    function canEditThresholds() {
        return (currentUserRole === "operaria" || currentUserRole === "instalador") && !isPanel;
    }

    function canAccessInfrastructure() {
        return currentUserRole === "operaria" || currentUserRole === "instalador";
    }

    function canDiagnoseAndInhibit() {
        return currentUserRole === "instalador";
    }

    function loginAs(role, platform) {
        if (platform) platformMode = platform;
        currentUserRole = role;
        if (role === "agricultor") {
            currentUserName = "Antonio";
            currentUserRoleLabel = "Agricultor";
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

    function triggerSimulatedFrost() {
        selectedAlarmId = "AL-01";
        var copy = alarms.slice();
        for (var i = 0; i < copy.length; i++) {
            if (copy[i].id === "AL-01") {
                var item = Object.assign({}, copy[i]);
                item.acknowledged = false;
                item.acknowledgedBy = "";
                item.acknowledgedAt = "";
                copy[i] = item;
            }
        }
        alarms = copy;
        currentRoute = "alarmDetail";
        showToast("Simulación prototipo: alarma crítica AL-01 abierta automáticamente (C6)");
    }

    function requestConfirm(title, body, warning, btnText, isDanger, callback) {
        confirmTitle = title;
        confirmBody = body;
        confirmWarning = warning || "";
        confirmButtonText = btnText || "Confirmar";
        confirmIsDanger = !!isDanger;
        confirmCallback = callback;
        confirmOpen = true;
    }

    function acceptConfirm() {
        var cb = confirmCallback;
        confirmOpen = false;
        confirmCallback = null;
        if (cb) cb();
    }

    function cancelConfirm() {
        confirmOpen = false;
        confirmCallback = null;
    }

    function showToast(msg) {
        toastMessage = msg;
        toastVisible = true;
    }

    function appendEvent(type, ghLabel, desc) {
        var evs = historyEvents.slice();
        evs.unshift({
            time: "03:42",
            date: "Hoy",
            type: type,
            greenhouse: ghLabel,
            description: desc,
            user: currentUserName
        });
        historyEvents = evs;
    }

    function acknowledgeAlarm(alId) {
        var copy = alarms.slice();
        for (var i = 0; i < copy.length; i++) {
            if (copy[i].id === alId) {
                var item = Object.assign({}, copy[i]);
                item.acknowledged = true;
                item.acknowledgedBy = currentUserName;
                item.acknowledgedAt = "03:42";
                copy[i] = item;
                appendEvent("Alarma", "Inv. " + item.greenhouseId, "Alarma " + alId + " reconocida y silenciada");
                showToast("Alarma " + alId + " reconocida por " + currentUserName + " (sonido silenciado, sigue visible)");
            }
        }
        alarms = copy;
    }

    function executeRecommendedForAlarm(alId) {
        var al = getAlarm(alId);
        if (!al) return;
        if (al.id === "AL-01") {
            var ghs = greenhouses.slice();
            for (var i = 0; i < ghs.length; i++) {
                if (ghs[i].id === 1) {
                    var g = Object.assign({}, ghs[i]);
                    g.mode = "Manual";
                    g.actuators = Object.assign({}, g.actuators, { heatingOn: true, windowsPct: 0 });
                    ghs[i] = g;
                }
            }
            greenhouses = ghs;
            acknowledgeAlarm("AL-01");
            appendEvent("Acción manual", "Inv. 1", "Acción recomendada ejecutada: calefacción ON y ventanas cerradas");
            selectedGreenhouseId = 1;
            currentRoute = "detail";
            showToast("Calefacción encendida y ventanas cerradas en Invernadero 1 (Modo Manual)");
        } else {
            acknowledgeAlarm(al.id);
            selectedComponentId = al.componentId;
            if (canAccessInfrastructure()) {
                currentRoute = "infrastructure";
            }
            showToast("Acción recomendada registrada para " + al.id);
        }
    }

    function toggleGreenhouseActuator(ghId, field) {
        var ghs = greenhouses.slice();
        for (var i = 0; i < ghs.length; i++) {
            if (ghs[i].id === ghId) {
                var g = Object.assign({}, ghs[i]);
                var acts = Object.assign({}, g.actuators);
                var label = "";
                if (field === "heatingOn") {
                    acts.heatingOn = !acts.heatingOn;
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
                }
                g.actuators = acts;
                g.mode = "Manual";
                ghs[i] = g;
                appendEvent("Acción manual", "Inv. " + ghId, label + " (cambio a Manual)");
                showToast(label + " en Invernadero " + ghId + " · Modo Manual");
            }
        }
        greenhouses = ghs;
    }

    function setGreenhouseMode(ghId, newMode) {
        var ghs = greenhouses.slice();
        for (var i = 0; i < ghs.length; i++) {
            if (ghs[i].id === ghId) {
                var g = Object.assign({}, ghs[i]);
                g.mode = newMode;
                ghs[i] = g;
                appendEvent("Acción manual", "Inv. " + ghId, "Modo cambiado a " + newMode);
                showToast("Invernadero " + ghId + " en modo " + newMode);
            }
        }
        greenhouses = ghs;
    }

    function addProposal(ghId, actionText, noteText) {
        var list = proposals.slice();
        list.unshift({
            id: "PR-" + (105 + list.length),
            author: currentUserName,
            greenhouseId: ghId,
            greenhouseLabel: "Invernadero " + ghId,
            action: actionText,
            note: noteText,
            status: "Pendiente",
            time: "07:45",
            reviewer: "",
            resolutionNote: ""
        });
        proposals = list;
        appendEvent("Propuesta", "Inv. " + ghId, "Propuesta creada: " + actionText);
        showToast("Propuesta enviada a Operaria de planta (Pendiente de aprobación)");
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
                appendEvent("Propuesta", "Inv. " + p.greenhouseId, "Propuesta " + propId + " " + p.status.toLowerCase());
                showToast("Propuesta " + propId + " " + p.status.toLowerCase() + " por " + currentUserName);
            }
        }
        proposals = list;
    }

    function switchToAuxPump(nodeId) {
        var list = infraNodes.slice();
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === nodeId) {
                var n = Object.assign({}, list[i]);
                n.auxActive = true;
                n.status = "OK";
                n.lastValue = "Bomba auxiliar activa";
                n.errorCode = "Conmutada a auxiliar";
                list[i] = n;
                appendEvent("Intervención", n.greenhouse, "Conmutación a bomba auxiliar en " + n.name);
                showToast("Conmutación a bomba auxiliar registrada");
            }
        }
        infraNodes = list;
    }

    function toggleInhibitNode(nodeId) {
        var list = infraNodes.slice();
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === nodeId) {
                var n = Object.assign({}, list[i]);
                n.inhibited = !n.inhibited;
                list[i] = n;
                appendEvent("Intervención", n.greenhouse, n.inhibited ? "Alarmas inhibidas temporalmente (máx. 8 h) en " + n.name : "Inhibición retirada en " + n.name);
                showToast(n.inhibited ? "Alarmas de mantenimiento inhibidas (máx. 8 h)" : "Inhibición retirada");
            }
        }
        infraNodes = list;
    }
}
