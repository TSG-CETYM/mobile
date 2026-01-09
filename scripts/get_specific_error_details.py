#!/usr/bin/env python3
"""
Script para obtener detalles específicos de errores de Sentry
"""

import requests
import json
import datetime
from typing import Dict, Optional

class SentryErrorAnalyzer:
    def __init__(self, auth_token: str):
        self.auth_token = auth_token
        self.base_url = "https://sentry.io/api/0"
        self.org_slug = "roble-sistemas"
        self.project_slug = "flutter_yerba_app"
        
        self.headers = {
            "Authorization": f"Bearer {auth_token}",
            "Content-Type": "application/json"
        }
    
    def get_issue_by_short_id(self, short_id: str) -> Optional[Dict]:
        """Obtiene detalles de un issue por su ID corto"""
        url = f"{self.base_url}/organizations/{self.org_slug}/shortids/{short_id}/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            data = response.json()
            if data.get('group'):
                return self.get_issue_details(data['group']['id'])
        
        print(f"Error obteniendo issue {short_id}: {response.status_code}")
        print(response.text)
        return None
    
    def get_issue_details(self, issue_id: str) -> Optional[Dict]:
        """Obtiene detalles completos de un issue"""
        url = f"{self.base_url}/issues/{issue_id}/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo detalles del issue {issue_id}: {response.status_code}")
            return None
    
    def get_issue_events(self, issue_id: str, limit: int = 10) -> list:
        """Obtiene eventos recientes de un issue"""
        url = f"{self.base_url}/issues/{issue_id}/events/"
        params = {"limit": limit}
        response = requests.get(url, headers=self.headers, params=params)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo eventos del issue {issue_id}: {response.status_code}")
            return []
    
    def get_event_details(self, project_id: str, event_id: str) -> Optional[Dict]:
        """Obtiene detalles completos de un evento específico"""
        url = f"{self.base_url}/projects/{self.org_slug}/{self.project_slug}/events/{event_id}/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo evento {event_id}: {response.status_code}")
            return None
    
    def analyze_error(self, short_id: str, save_to_file: bool = True) -> Dict:
        """Analiza un error específico y retorna información detallada"""
        print(f"Analizando error {short_id}...")
        
        # Obtener datos básicos del issue
        issue = self.get_issue_by_short_id(short_id)
        if not issue:
            return {"error": f"No se pudo obtener el issue {short_id}"}
        
        # Obtener eventos recientes
        events = self.get_issue_events(issue['id'], 5)
        
        # Obtener detalles del evento más reciente
        latest_event_details = None
        if events:
            latest_event = events[0]
            latest_event_details = self.get_event_details(
                issue['project']['id'], 
                latest_event['id']
            )
        
        # Compilar análisis
        analysis = {
            "issue_info": {
                "id": issue['id'],
                "short_id": short_id,
                "title": issue.get('title'),
                "message": issue.get('culprit'),
                "level": issue.get('level'),
                "platform": issue.get('platform'),
                "count": issue.get('count'),
                "user_count": issue.get('userCount'),
                "first_seen": issue.get('firstSeen'),
                "last_seen": issue.get('lastSeen'),
                "status": issue.get('status'),
                "permalink": issue.get('permalink')
            },
            "stack_trace": None,
            "breadcrumbs": None,
            "tags": issue.get('tags', []),
            "recent_events": [],
            "context": None
        }
        
        # Extraer información del evento más reciente
        if latest_event_details:
            # Stack trace
            if 'exception' in latest_event_details and latest_event_details['exception']:
                exceptions = latest_event_details['exception']['values']
                if exceptions:
                    analysis["stack_trace"] = {
                        "type": exceptions[0].get('type'),
                        "value": exceptions[0].get('value'),
                        "frames": exceptions[0].get('stacktrace', {}).get('frames', [])
                    }
            
            # Breadcrumbs
            if 'breadcrumbs' in latest_event_details:
                analysis["breadcrumbs"] = latest_event_details['breadcrumbs']['values'][-10:]  # Últimos 10
            
            # Contextos
            if 'contexts' in latest_event_details:
                analysis["context"] = latest_event_details['contexts']
            
            # Tags del evento
            if 'tags' in latest_event_details:
                analysis["event_tags"] = latest_event_details['tags']
        
        # Información de eventos recientes
        for event in events[:3]:  # Solo los 3 más recientes
            analysis["recent_events"].append({
                "id": event['id'],
                "timestamp": event.get('dateCreated'),
                "message": event.get('message'),
                "tags": event.get('tags', [])
            })
        
        # Guardar en archivo si se solicita
        if save_to_file:
            filename = f"error_analysis_{short_id}_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
            with open(filename, 'w', encoding='utf-8') as f:
                json.dump(analysis, f, indent=2, ensure_ascii=False)
            print(f"Análisis guardado en: {filename}")
        
        return analysis
    
    def print_error_summary(self, analysis: Dict):
        """Imprime un resumen legible del análisis"""
        info = analysis["issue_info"]
        
        print(f"\n{'='*80}")
        print(f"ANÁLISIS DETALLADO - ERROR {info['short_id']}")
        print(f"{'='*80}")
        
        print(f"Título: {info['title']}")
        print(f"Mensaje: {info['message']}")
        print(f"Nivel: {info['level']} | Plataforma: {info['platform']}")
        print(f"Ocurrencias: {info['count']} | Usuarios afectados: {info['user_count']}")
        print(f"Primera vez: {info['first_seen']}")
        print(f"Última vez: {info['last_seen']}")
        print(f"Estado: {info['status']}")
        
        # Stack trace
        if analysis["stack_trace"]:
            st = analysis["stack_trace"]
            print(f"\nTIPO DE ERROR: {st['type']}")
            print(f"MENSAJE: {st['value']}")
            
            if st['frames']:
                print(f"\nSTACK TRACE (últimos frames):")
                for frame in st['frames'][-5:]:  # Últimos 5 frames
                    filename = frame.get('filename', 'unknown')
                    function = frame.get('function', 'unknown')
                    lineno = frame.get('lineno', '?')
                    print(f"  {filename}:{lineno} en {function}")
                    if frame.get('contextLine'):
                        print(f"    > {frame['contextLine'].strip()}")
        
        # Breadcrumbs más relevantes
        if analysis["breadcrumbs"]:
            print(f"\nBREADCRUMBS RECIENTES:")
            for bc in analysis["breadcrumbs"][-5:]:
                timestamp = bc.get('timestamp', '')
                category = bc.get('category', '')
                message = bc.get('message', '')
                print(f"  [{timestamp}] {category}: {message}")
        
        # Tags importantes
        if analysis.get("event_tags"):
            print(f"\nTAGS DEL EVENTO:")
            for tag in analysis["event_tags"]:
                print(f"  {tag['key']}: {tag['value']}")
        
        print(f"\nURL: {info['permalink']}")
        print(f"{'='*80}\n")

def main():
    token = ""
    analyzer = SentryErrorAnalyzer(token)
    
    def get_issue_details_by_id(self, issue_id: str) -> Optional[Dict]:
        """Obtiene detalles de un issue por su ID numérico"""
        url = f"{self.base_url}/issues/{issue_id}/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo issue {issue_id}: {response.status_code}")
            print(response.text)
            return None
    
    def analyze_error_by_id(self, issue_id: str, save_to_file: bool = True) -> Dict:
        """Analiza un error específico por ID numérico"""
        print(f"Analizando error ID {issue_id}...")
        
        # Obtener datos básicos del issue
        issue = self.get_issue_details_by_id(issue_id)
        if not issue:
            return {"error": f"No se pudo obtener el issue {issue_id}"}
        
        # Obtener eventos recientes
        events = self.get_issue_events(issue_id, 5)
        
        # Obtener detalles del evento más reciente
        latest_event_details = None
        if events:
            latest_event = events[0]
            latest_event_details = self.get_event_details(
                issue['project']['id'], 
                latest_event['id']
            )
        
        # Compilar análisis (mismo código que analyze_error)
        analysis = {
            "issue_info": {
                "id": issue['id'],
                "short_id": issue.get('shortId'),
                "title": issue.get('title'),
                "message": issue.get('culprit'),
                "level": issue.get('level'),
                "platform": issue.get('platform'),
                "count": issue.get('count'),
                "user_count": issue.get('userCount'),
                "first_seen": issue.get('firstSeen'),
                "last_seen": issue.get('lastSeen'),
                "status": issue.get('status'),
                "permalink": issue.get('permalink')
            },
            "stack_trace": None,
            "breadcrumbs": None,
            "tags": issue.get('tags', []),
            "recent_events": [],
            "context": None
        }
        
        # Extraer información del evento más reciente
        if latest_event_details:
            # Stack trace
            if 'exception' in latest_event_details and latest_event_details['exception']:
                exceptions = latest_event_details['exception']['values']
                if exceptions:
                    analysis["stack_trace"] = {
                        "type": exceptions[0].get('type'),
                        "value": exceptions[0].get('value'),
                        "frames": exceptions[0].get('stacktrace', {}).get('frames', [])
                    }
            
            # Breadcrumbs
            if 'breadcrumbs' in latest_event_details:
                analysis["breadcrumbs"] = latest_event_details['breadcrumbs']['values'][-10:]
            
            # Contextos
            if 'contexts' in latest_event_details:
                analysis["context"] = latest_event_details['contexts']
            
            # Tags del evento
            if 'tags' in latest_event_details:
                analysis["event_tags"] = latest_event_details['tags']
        
        # Información de eventos recientes
        for event in events[:3]:
            analysis["recent_events"].append({
                "id": event['id'],
                "timestamp": event.get('dateCreated'),
                "message": event.get('message'),
                "tags": event.get('tags', [])
            })
        
        # Guardar en archivo si se solicita
        if save_to_file:
            filename = f"error_analysis_ID_{issue_id}_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
            with open(filename, 'w', encoding='utf-8') as f:
                json.dump(analysis, f, indent=2, ensure_ascii=False)
            print(f"Análisis guardado en: {filename}")
        
        return analysis

def main():
    token = ""
    analyzer = SentryErrorAnalyzer(token)
    
    # Analizar el error específico por ID numérico
    issue_id = "6807795751"  # Del URL proporcionado
    analysis = analyzer.analyze_error_by_id(issue_id)
    
    for error_id in errors_to_analyze:
        analysis = analyzer.analyze_error(error_id)
        if "error" not in analysis:
            analyzer.print_error_summary(analysis)
        else:
            print(f"Error analizando {error_id}: {analysis['error']}")

if __name__ == "__main__":
    main()