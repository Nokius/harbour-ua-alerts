#!/usr/bin/env python3
"""
UA-Alert API Client
Python client for alerts.in.ua API
"""

import requests
import json
from typing import List, Dict, Optional
from datetime import datetime

# Location UIDs for Ukrainian oblasts
OBLAST_UIDS = {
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

# Alert status characters
ALERT_STATUS = {
    'N': 'no_alert',
    'R': 'red_alert',
    'Y': 'yellow_alert',
    'P': 'partial_alert',
    ' ': 'no_data',
    'A': 'active_alert'  # v1 API
}


class AlertsClient:
    """Client for alerts.in.ua API"""
    
    BASE_URL = "https://api.alerts.in.ua"
    
    def __init__(self, token: str):
        """
        Initialize API client
        
        Args:
            token: API token from alerts.in.ua
        """
        self.token = token
        self.session = requests.Session()
        self.session.headers.update({
            'Authorization': f'Bearer {token}',
            'Content-Type': 'application/json'
        })
    
    def _request(self, endpoint: str, params: Optional[Dict] = None) -> Dict:
        """Make API request with error handling"""
        url = f"{self.BASE_URL}{endpoint}"
        
        try:
            response = self.session.get(url, params=params, timeout=10)
            response.raise_for_status()
            return response.json() if endpoint.endswith('.json') else {'data': response.text}
        except requests.exceptions.RequestException as e:
            raise Exception(f"API request failed: {str(e)}")
    
    def get_active_alerts_status(self, include_level: bool = True) -> Dict[str, str]:
        """
        Get active alerts status for all regions
        
        Args:
            include_level: If True, use v2 API with levels (R/Y/N/P), 
                          if False, use v1 API (A/N only)
        
        Returns:
            Dictionary mapping region UID to status
        """
        version = "v2" if include_level else "v1"
        endpoint = f"/{version}/iot/active_air_raid_alerts.json"
        
        response = self._request(endpoint)
        status_string = response.get('data', '')
        
        # Map each character position to region UID
        # Position 1 = UID 1, Position 31 = UID 31 (Kyiv), etc.
        result = {}
        for i, char in enumerate(status_string):
            uid = str(i + 1)  # Convert position to UID (1-indexed)
            if uid in OBLAST_UIDS or char != ' ':  # Include if known oblast or has data
                result[uid] = ALERT_STATUS.get(char, 'unknown')
        
        return result
    
    def get_active_alerts_detailed(self) -> List[Dict]:
        """
        Get detailed information about all active alerts
        
        Returns:
            List of alert objects with full details
        """
        response = self._request("/v1/alerts/active.json")
        return response if isinstance(response, list) else []
    
    def get_alerts_by_region(self, uid: str, period: str = "month_ago") -> Dict:
        """
        Get alert history for a specific region
        
        Args:
            uid: Region UID
            period: Time period (currently only "month_ago" supported)
        
        Returns:
            Alert history data
        """
        endpoint = f"/v1/regions/{uid}/alerts/{period}.json"
        return self._request(endpoint)
    
    def get_region_name(self, uid: str) -> str:
        """Get region name by UID"""
        return OBLAST_UIDS.get(uid, f"Unknown Region ({uid})")
    
    def get_regions_with_alerts(self, status_type: str = 'red') -> List[Dict]:
        """
        Get list of regions with active alerts
        
        Args:
            status_type: Filter by status ('red', 'yellow', 'active', etc.)
        
        Returns:
            List of regions with matching alert status
        """
        statuses = self.get_active_alerts_status()
        alerts_detailed = self.get_active_alerts_detailed()
        
        result = []
        for uid, status in statuses.items():
            if status == status_type or (status_type == 'active' and status in ['red', 'yellow', 'partial_alert']):
                region_info = {
                    'uid': uid,
                    'name': self.get_region_name(uid),
                    'status': status
                }
                
                # Add detailed info if available
                for alert in alerts_detailed:
                    if alert.get('location_uid') == uid:
                        region_info['alert_details'] = alert
                        break
                
                result.append(region_info)
        
        return result


# Example usage
if __name__ == "__main__":
    # Replace with your actual API token
    API_TOKEN = "YOUR_API_TOKEN_HERE"
    
    try:
        client = AlertsClient(API_TOKEN)
        
        # Get all active alerts status
        print("=== Active Alerts Status ===")
        statuses = client.get_active_alerts_status()
        for uid, status in statuses.items():
            if status != 'no_alert':
                print(f"{client.get_region_name(uid)}: {status}")
        
        # Get regions with red alerts
        print("\n=== Red Alert Regions ===")
        red_regions = client.get_regions_with_alerts('red')
        for region in red_regions:
            print(f"{region['name']} (UID: {region['uid']})")
        
        # Get detailed alerts
        print("\n=== Detailed Active Alerts ===")
        alerts = client.get_active_alerts_detailed()
        for alert in alerts[:5]:  # Show first 5
            print(f"{alert.get('location_title', 'Unknown')}: "
                  f"{alert.get('alert_type', 'Unknown')} - "
                  f"{alert.get('alert_level', 'Unknown')}")
        
    except Exception as e:
        print(f"Error: {e}")
        print("\nNote: Replace YOUR_API_TOKEN_HERE with your actual API token")
        print("Get one from https://devs.alerts.in.ua/")
