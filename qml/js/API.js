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
                callback(null, xhr.responseText)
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
 * Get detailed active alerts
 * Returns: Array of alert objects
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
                    var data = JSON.parse(xhr.responseText)
                    callback(null, data)
                } catch (e) {
                    callback(new Error("JSON parse error"), null)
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

/**
 * Parse status string into region alerts
 */
function parseStatusString(statusString, selectedRegions) {
    var alerts = []
    
    for (var i = 0; i < statusString.length; i++) {
        var uid = String(i + 1)
        var status = statusString.charAt(i)
        
        // Only include selected regions with active alerts
        if (selectedRegions.indexOf(uid) >= 0 && status !== 'N' && status !== ' ') {
            alerts.push({
                uid: uid,
                status: status,
                level: status === 'R' ? 'red' : (status === 'Y' ? 'yellow' : 'partial')
            })
        }
    }
    
    return alerts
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
 * Get region name in English
 */
function getRegionNameEn(uid) {
    var regions = {
        "3": "Khmelnytskyi",
        "4": "Vinnytsia",
        "5": "Rivne",
        "8": "Volyn",
        "9": "Dnipropetrovsk",
        "10": "Zhytomyr",
        "11": "Zakarpattia",
        "12": "Zaporizhzhia",
        "13": "Ivano-Frankivsk",
        "14": "Kyiv Oblast",
        "15": "Kirovohrad",
        "16": "Luhansk",
        "17": "Mykolaiv",
        "18": "Odesa",
        "19": "Poltava",
        "20": "Sumy",
        "21": "Ternopil",
        "22": "Kharkiv",
        "23": "Kherson",
        "24": "Cherkasy",
        "25": "Chernihiv",
        "26": "Chernivtsi",
        "27": "Lviv",
        "28": "Donetsk",
        "29": "Crimea",
        "30": "Sevastopol",
        "31": "Kyiv"
    }
    return regions[uid] || "Region " + uid
}

/**
 * Map status character to alert level
 */
function statusToLevel(status) {
    switch (status) {
        case 'R': return 'red'
        case 'Y': return 'yellow'
        case 'P': return 'partial'
        case 'N': return 'none'
        default: return 'unknown'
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
