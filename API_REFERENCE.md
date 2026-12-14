# API Quick Reference - alerts.in.ua

## Base URL
```
https://api.alerts.in.ua
```

## Authentication
```
Authorization: Bearer <YOUR_APP_KEY>
```
Or as query parameter: `?token=YOUR_APP_KEY`

**Important**: Contact api@alerts.in.ua to obtain API token.

---

## Key Endpoints

### 1. Get All Active Alerts (with levels)
```
GET /v2/iot/active_air_raid_alerts.json
```

**Response**: String where each character position = region UID
- `N` = No alert
- `R` = Red alert (active, serious)
- `Y` = Yellow alert (active, warning/preliminary)
- `P` = Partial alert
- ` ` (space) = No data for region

**Example**: `NNNPNNNNNPNRNRNNNNNNNNNNYNNNN...`

**Rate Limit**: Standard limits apply

---

### 2. Get All Active Alerts (simple)
```
GET /v1/iot/active_air_raid_alerts.json
```

**Response**: String with `A` for active alerts, `N` for no alert
- `A` = Active alert
- `N` = No alert

**Example**: `NNNPNNNNNPNANANNNNNNNNNNANNN...`

---

### 3. Get Detailed Active Alerts
```
GET /v1/alerts/active.json
```

**Response**: JSON array of active alert objects

**Example Response**:
```json
[
  {
    "id": 10,
    "location_title": "Луганська область",
    "location_title_en": "Luhansk Oblast",
    "location_type": "oblast",
    "started_at": "2022-04-04T16:45:39.000Z",
    "finished_at": null,
    "updated_at": "2022-04-08T08:04:26.316Z",
    "alert_type": "air_raid",
    "location_uid": "16",
    "location_oblast": "Луганська область",
    "location_oblast_uid": "16",
    "location_raion": "Луганський район",
    "notes": "За повідомленям голови ОВА",
    "alert_level": "yellow",
    "threats": [
      {
        "id": 48213,
        "threat_type": "drones",
        "level": "yellow",
        "started_at": "2022-04-04T16:45:39.681Z",
        "source_message": "Дронова загроза (жовтий рівень)"
      }
    ]
  }
]
```

---

### 4. Get Alert History by Region
```
GET /v1/regions/{uid}/alerts/month_ago.json
```

**Parameters**:
- `uid`: Region unique ID (oblast, raion, or hromada)
- `period`: Currently only `month_ago` is supported

**Rate Limit**: 2 requests per minute (separate from standard limits)

**Response**: JSON with `alerts` array containing historical alerts with full threat details and `alert_level_history`.

---

## Location UIDs (Oblasts)

| UID | Name (UA) | Name (EN) |
|-----|-----------|-----------|
| 3 | Хмельницька область | Khmelnytskyi Oblast |
| 4 | Вінницька область | Vinnytsia Oblast |
| 5 | Рівненська область | Rivne Oblast |
| 8 | Волинська область | Volyn Oblast |
| 9 | Дніпропетровська область | Dnipropetrovsk Oblast |
| 10 | Житомирська область | Zhytomyr Oblast |
| 11 | Закарпатська область | Zakarpattia Oblast |
| 12 | Запорізька область | Zaporizhzhia Oblast |
| 13 | Івано-Франківська область | Ivano-Frankivsk Oblast |
| 14 | Київська область | Kyiv Oblast |
| 15 | Кіровоградська область | Kirovohrad Oblast |
| 16 | Луганська область | Luhansk Oblast |
| 17 | Миколаївська область | Mykolaiv Oblast |
| 18 | Одеська область | Odesa Oblast |
| 19 | Полтавська область | Poltava Oblast |
| 20 | Сумська область | Sumy Oblast |
| 21 | Тернопільська область | Ternopil Oblast |
| 22 | Харківська область | Kharkiv Oblast |
| 23 | Херсонська область | Kherson Oblast |
| 24 | Черкаська область | Cherkasy Oblast |
| 25 | Чернігівська область | Chernihiv Oblast |
| 26 | Чернівецька область | Chernivtsi Oblast |
| 27 | Львівська область | Lviv Oblast |
| 28 | Донецька область | Donetsk Oblast |
| 29 | Автономна Республіка Крим | Autonomous Republic of Crimea |
| 30 | м. Севастополь | Sevastopol |
| 31 | м. Київ | Kyiv |

**Note**: Full list of raions and hromadas available at:
https://docs.google.com/spreadsheets/d/1XnTOzcPHd1LZUrarR1Fk43FUyl8Ae6a6M7pcwDRjNdA/edit

---

## Alert Types

- `air_raid` - Повітряна тривога
- `artillery_shelling` - Артилерійський обстріл
- `urban_fights` - Міські бої
- `chemical` - Хімічна небезпека
- `nuclear` - Ядерна небезпека

---

## Threat Types

- `tactic_aircraft_activity` - Тактична авіація
- `strategic_aircraft_activity` - Стратегічна авіація
- `mig31k_departure` - Виліт МіГ-31К
- `ballistic_missiles` - Балістичні ракети
- `cruise_missiles` - Крилаті ракети
- `unspecified_missiles` - Невизначені ракети
- `drones` - Дрони
- `guided_aerial_bombs` - Керовані авіабомби
- `air_defense` - Робота ППО
- `unknown` - Невизначена загроза

---

## Alert Levels

- `red` - Червоний рівень (серйозна загроза)
- `yellow` - Жовтий рівень (попередження/часткова загроза)

---

## Error Response

```json
{
  "message": "API error. Please contact api@alerts.in.ua for details."
}
```

**HTTP Status Codes**:
- 200: Success
- 401: Unauthorized (invalid/missing token)
- 429: Rate limit exceeded
- 500: Server error

---

## Code Examples

### Python (Requests)
```python
import requests

token = "YOUR_APP_KEY"
headers = {"Authorization": f"Bearer {token}"}

# Get active alerts status
response = requests.get(
    "https://api.alerts.in.ua/v2/iot/active_air_raid_alerts.json",
    headers=headers
)

status_string = response.text
# Position 31 = Kyiv (UID 31)
kyiv_status = status_string[31]  # 'N', 'R', 'Y', or 'P'
```

### JavaScript (Fetch)
```javascript
const token = "YOUR_APP_KEY";

async function getAlerts() {
  const response = await fetch(
    "https://api.alerts.in.ua/v1/alerts/active.json",
    {
      headers: {
        "Authorization": `Bearer ${token}`
      }
    }
  );
  
  const alerts = await response.json();
  return alerts;
}
```

### cURL
```bash
curl "https://api.alerts.in.ua/v1/iot/active_air_raid_alerts.json?token=YOUR_APP_KEY"
```

---

## Rate Limits

- **Standard endpoints**: Limited requests per minute (exact limit from API provider)
- **History endpoint** (`/v1/regions/{uid}/alerts/{period}.json`): 2 requests per minute

**Recommendation**: Implement caching and exponential backoff on errors.

---

## Important Notes

1. **Character Position = UID**: In the status string responses, position 1 = UID 1, position 31 = UID 31 (Kyiv), etc.

2. **Timezone**: All timestamps are in UTC (ISO 8601 format with Z suffix)

3. **Null Values**: `finished_at: null` means alert is still active

4. **Threats Array**: Only present when there are specific threats; may be absent

5. **alert_level_history**: Only available in history endpoint, shows timeline of level changes

---

## Contact & Support

- **API Issues**: api@alerts.in.ua
- **Documentation**: https://devs.alerts.in.ua/
- **Project Support**: Check alerts.in.ua for donation/support options

---

## Disclaimer

This API provides critical safety information. Always verify with official sources. The API may have delays or inaccuracies. Do not rely solely on this API for life-safety decisions.
