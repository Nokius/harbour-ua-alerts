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
        "29": "АР Крим",
        "30": "м. Севастополь",
        "31": "м. Київ"
    }
    return regions[uid] || "Region " + uid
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
