.pragma library

/**
 * API Client for alerts.in.ua
 * Handles all API communication
 */

var BASE_URL = "https://api.alerts.in.ua"

/**
 * Get authentication headers
 */
function getAuthHeaders(token) {
    if (!token || token.length === 0) {
        console.log("API: No token provided")
        return {}
    }
    return {
        "Authorization": "Bearer " + token,
        "Content-Type": "application/json"
    }
}

/**
 * Get active alerts status string (v2 API with levels)
 * Returns: String where each character = region status (N/R/Y/P)
 */
function getActiveAlertsStatus(token, callback) {
    var xhr = new XMLHttpRequest()
    var url = BASE_URL + "/v2/iot/active_air_raid_alerts.json"
    
    xhr.open("GET", url)

    var headers = getAuthHeaders(token)
    for (var header in headers) {
        xhr.setRequestHeader(header, headers[header])
    }

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                callback(null, extractStatusString(xhr.responseText))
            } else if (xhr.status === 401) {
                callback(new Error("Invalid API token (401)"), null)
            } else {
                callback(new Error("API error: " + xhr.status), null)
            }
        }
    }

    xhr.onerror = function() {
        callback(new Error("Network error"), null)
    }

    xhr.send()
}

/**
 * Get detailed active alerts (the reliable, UID-keyed source).
 * The response is a JSON envelope: { alerts: [ {...}, ... ], meta: {...} }.
 * The callback receives the parsed JSON (envelope); parseDetailedAlerts()
 * unwraps the array. Each alert carries location_oblast + alert_level, which
 * is how an alert is tied to its oblast.
 */
function getActiveAlertsDetailed(token, callback) {
    var xhr = new XMLHttpRequest()
    var url = BASE_URL + "/v1/alerts/active.json"

    xhr.open("GET", url)

    var headers = getAuthHeaders(token)
    for (var header in headers) {
        xhr.setRequestHeader(header, headers[header])
    }

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                try {
                    callback(null, JSON.parse(xhr.responseText))
                } catch (e) {
                    callback(new Error("Could not read alert data"), null)
                }
            } else if (xhr.status === 401) {
                callback(new Error("Invalid API token (401)"), null)
            } else {
                callback(new Error("API error: " + xhr.status), null)
            }
        }
    }

    xhr.onerror = function() {
        callback(new Error("Network error"), null)
    }

    xhr.send()
}

/*
 * The status endpoint returns the status string JSON-encoded: the HTTP body
 * is a quoted string, e.g. "   NPN  NNN...". The string is longer than 31
 * characters (it also covers raions/hromadas); the app reads only the oblast
 * positions, where UID = index + 1.
 *
 * We turn the body into a plain string here. To stay robust if the API ever
 * returns a bare string or an object envelope instead, we accept both and
 * fall back to the data / status / result field. Returns "" if nothing could
 * be extracted (e.g. an error body).
 */
function extractStatusString(raw) {
    if (raw === null || raw === undefined)
        return ""
    var text = String(raw).replace(/^\s+|\s+$/g, "")
    // A bare status string is only made up of status characters / whitespace.
    if (text !== "" && /^[\sRYPSNA]*$/.test(text))
        return text
    try {
        var data = JSON.parse(text)
        if (data === null || data === undefined)
            return ""
        if (typeof data === "string")
            return data
        // The documented field is "data"; accept the obvious fallbacks too.
        var candidate = data.data
        if (typeof candidate !== "string")
            candidate = data.status !== undefined ? data.status : data.result
        if (typeof candidate === "string")
            return candidate
        if (candidate !== null && typeof candidate === "object" &&
                typeof candidate.data === "string")
            return candidate.data
        return ""
    } catch (e) {
        return ""
    }
}

/**
 * Map an alerts.in.ua region NAME (Ukrainian) to its alerts.in.ua UID.
 * Detailed-alert records name their parent via location_oblast, so this is
 * what ties an alert to one of the 27 mapped oblasts (returns "" if the name
 * is not one of our oblasts).
 */
function getRegionUidByName(name) {
    if (!name)
        return ""
    var n = String(name).replace(/^\s+|\s+$/g, "")
    var regions = {
        "Хмельницька область": "3",
        "Вінницька область": "4",
        "Рівненська область": "5",
        "Волинська область": "8",
        "Дніпропетровська область": "9",
        "Житомирська область": "10",
        "Закарпатська область": "11",
        "Запорізька область": "12",
        "Івано-Франківська область": "13",
        "Київська область": "14",
        "Кіровоградська область": "15",
        "Луганська область": "16",
        "Миколаївська область": "17",
        "Одеська область": "18",
        "Полтавська область": "19",
        "Сумська область": "20",
        "Тернопільська область": "21",
        "Харківська область": "22",
        "Херсонська область": "23",
        "Черкаська область": "24",
        "Чернігівська область": "25",
        "Чернівецька область": "26",
        "Львівська область": "27",
        "Донецька область": "28",
        "Автономна Республіка Крим": "29",
        "м. Севастополь": "30",
        "м. Київ": "31"
    }
    return regions[n] || ""
}

/**
 * Get region name by UID
 */
function getRegionName(uid) {
    var regions = {
        "3": "Хмельницька область",
        "4": "Вінницька область",
        "5": "Рівненська область",
        "8": "Волинська область",
        "9": "Дніпропетровська область",
        "10": "Житомирська область",
        "11": "Закарпатська область",
        "12": "Запорізька область",
        "13": "Івано-Франківська область",
        "14": "Київська область",
        "15": "Кіровоградська область",
        "16": "Луганська область",
        "17": "Миколаївська область",
        "18": "Одеська область",
        "19": "Полтавська область",
        "20": "Сумська область",
        "21": "Тернопільська область",
        "22": "Харківська область",
        "23": "Херсонська область",
        "24": "Черкаська область",
        "25": "Чернігівська область",
        "26": "Чернівецька область",
        "27": "Львівська область",
        "28": "Донецька область",
        "29": "Автономна Республіка Крим",
        "30": "м. Севастополь",
        "31": "м. Київ"
    }
    return regions[uid] || "Region " + uid
}

/**
 * Turn the detailed active alerts into per-oblast status + representative
 * info.
 *
 * WHY the detailed endpoint (not the v2 status string): the v2 string has one
 * character per location in the API's INTERNAL order (oblasts, raions,
 * hromadas, cities) - NOT position i = UID i - so it cannot be mapped back to
 * the 27 oblasts reliably. The detailed records, however, each name their
 * location AND their parent oblast (location_oblast), so an alert is tied to
 * its oblast by name; the oblast's status is then the HIGHEST level among the
 * alerts that belong to it.
 *
 * Stale alerts (started more than an hour ago) are excluded: the public list
 * can keep entries for days. They are reported separately as `suppressed`
 * so the caller can tell "aged out" from "cleared" and not fire an
 * all-clear for an alert that is still running.
 *
 * Returns { statusMap: {uid: "R"|"Y"|"P"|"N"},
 *           alertIds:  {uid: id of the strongest non-stale alert},
 *           suppressed:{uid: id of the strongest STALE alert, if any},
 *           alertList: [ { uid, status, typeName, startedAt } ] }
 * where alertList holds only the active, non-stale (non-"N") oblasts, red
 * first.
 */
function parseDetailedAlerts(alerts) {
    var rank = { "N": 0, "P": 1, "Y": 2, "R": 3 }
    var inv  = { 0: "N", 1: "P", 2: "Y", 3: "R" }
    // Alerts older than this are considered stale.
    var maxAgeMs = 3600 * 1000

    function chFor(level) {
        if (level === "red")     return "R"
        if (level === "yellow")  return "Y"
        if (level === "partial") return "P"
        // Any other non-empty level the API may introduce still means an
        // alert is active - show it as "partial" rather than dropping it.
        if (level) return "P"
        return "N"
    }

    var best = {}        // uid -> highest rank seen
    var bestStale = {}   // uid -> highest rank among stale alerts
    var info = {}        // uid -> { typeName, startedAt, alertId } of the
                         //   strongest fresh alert
    var suppressed = {}  // uid -> alertId of the strongest stale alert
    var now = Date.now()

    // The endpoint wraps the array as { alerts: [...], meta: {...} }; accept
    // either the array or the envelope.
    var list = []
    if (alerts)
        list = Array.isArray(alerts) ? alerts : (alerts.alerts || [])
    for (var i = 0; i < list.length; ++i) {
        var a = list[i]
        if (!a)
            continue
        var ch = chFor(a.alert_level)
        if (ch === "N")
            continue
        // Tie the alert to an oblast: its parent name, else its own name.
        var uid = getRegionUidByName(a.location_oblast)
        if (!uid)
            uid = getRegionUidByName(a.location_title)
        if (!uid)
            continue
        var aId = (a.id !== undefined && a.id !== null)
                 ? a.id : a.started_at
        // Stale alert: started more than an hour ago (only when the
        // timestamp is parseable). Track it separately so the caller does
        // not treat it as a cleared alert.
        if (a.started_at) {
            var ts = new Date(a.started_at).getTime()
            if (!isNaN(ts) && now - ts > maxAgeMs) {
                if (!(uid in bestStale) || rank[ch] > bestStale[uid]) {
                    bestStale[uid] = rank[ch]
                    suppressed[uid] = aId
                }
                continue
            }
        }
        var r = rank[ch]
        if (!(uid in best) || r > best[uid]) {
            best[uid] = r
            info[uid] = { typeName: alertTypeName(a.alert_type),
                          startedAt: a.started_at ? new Date(a.started_at) : null,
                          alertId: aId }
        }
    }

    var statusMap = {}
    var alertIds = {}
    var out = []
    for (var u in best) {
        statusMap[u] = inv[best[u]]
        alertIds[u] = info[u].alertId
        out.push({ uid: u,
                   name: getRegionName(u),
                   status: statusMap[u],
                   typeName: info[u].typeName,
                   startedAt: info[u].startedAt })
    }
    // Highest level first (red = 3).
    out.sort(function (x, y) { return rank[y.status] - rank[x.status] })
    return { statusMap: statusMap, alertIds: alertIds, alertList: out,
             suppressed: suppressed }
}

/**
 * Human-readable name for an alerts.in.ua alert_type.
 */
function alertTypeName(t) {
    switch (t) {
    case "air_raid":           return "Air raid"
    case "artillery_shelling": return "Artillery shelling"
    case "urban_fights":       return "Urban fighting"
    default:                    return t || ""
    }
}

/**
 * Full region table (uid, Ukrainian name, English name).
 * Used by the region picker and the map legend.
 */
function getAllRegions() {
    var rows = [
        ["3",  "Хмельницька область",      "Khmelnytskyi"],
        ["4",  "Вінницька область",        "Vinnytsia"],
        ["5",  "Рівненська область",       "Rivne"],
        ["8",  "Волинська область",        "Volyn"],
        ["9",  "Дніпропетровська область", "Dnipropetrovsk"],
        ["10", "Житомирська область",      "Zhytomyr"],
        ["11", "Закарпатська область",     "Zakarpattia"],
        ["12", "Запорізька область",       "Zaporizhzhia"],
        ["13", "Івано-Франківська область","Ivano-Frankivsk"],
        ["14", "Київська область",         "Kyiv Oblast"],
        ["15", "Кіровоградська область",   "Kirovohrad"],
        ["16", "Луганська область",        "Luhansk"],
        ["17", "Миколаївська область",     "Mykolaiv"],
        ["18", "Одеська область",          "Odesa"],
        ["19", "Полтавська область",       "Poltava"],
        ["20", "Сумська область",          "Sumy"],
        ["21", "Тернопільська область",    "Ternopil"],
        ["22", "Харківська область",       "Kharkiv"],
        ["23", "Херсонська область",       "Kherson"],
        ["24", "Черкаська область",        "Cherkasy"],
        ["25", "Чернігівська область",     "Chernihiv"],
        ["26", "Чернівецька область",      "Chernivtsi"],
        ["27", "Львівська область",        "Lviv"],
        ["28", "Донецька область",         "Donetsk"],
        ["29", "Автономна Республіка Крим","Crimea"],
        ["30", "м. Севастополь",           "Sevastopol"],
        ["31", "м. Київ",                  "Kyiv"]
    ]
    var out = []
    for (var i = 0; i < rows.length; ++i) {
        out.push({ uid: rows[i][0], name: rows[i][1], nameEn: rows[i][2] })
    }
    return out
}
