#!/usr/bin/env python3
"""
Script para obtener stack trace completo de un evento específico de Sentry
"""

import requests
import json

def get_event_stacktrace(event_id: str):
    token = ""
    org_slug = "roble-sistemas"
    project_slug = "flutter_yerba_app"
    
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    
    url = f"https://sentry.io/api/0/projects/{org_slug}/{project_slug}/events/{event_id}/"
    response = requests.get(url, headers=headers)
    
    if response.status_code == 200:
        event_data = response.json()
        
        print(f"EVENT ID: {event_id}")
        print(f"TIMESTAMP: {event_data.get('dateCreated')}")
        print(f"MESSAGE: {event_data.get('message')}")
        print("=" * 80)
        
        # Stack trace
        if 'exception' in event_data and event_data['exception']:
            exceptions = event_data['exception']['values']
            for exc in exceptions:
                print(f"EXCEPTION TYPE: {exc.get('type')}")
                print(f"EXCEPTION VALUE: {exc.get('value')}")
                
                if 'stacktrace' in exc and exc['stacktrace']:
                    frames = exc['stacktrace']['frames']
                    print(f"\nSTACK TRACE ({len(frames)} frames):")
                    print("-" * 80)
                    
                    for i, frame in enumerate(frames):
                        filename = frame.get('filename', 'unknown')
                        function = frame.get('function', 'unknown')
                        lineno = frame.get('lineno', '?')
                        
                        print(f"{i+1:2d}. {filename}:{lineno}")
                        print(f"    in {function}")
                        
                        if frame.get('contextLine'):
                            print(f"    > {frame['contextLine'].strip()}")
                        
                        # Mostrar código de contexto si existe
                        if frame.get('preContext'):
                            print("    Context:")
                            for pre_line in frame['preContext'][-2:]:
                                print(f"      {pre_line}")
                        
                        if frame.get('postContext'):
                            for post_line in frame['postContext'][:2]:
                                print(f"      {post_line}")
                        
                        print()
        
        # Breadcrumbs
        if 'breadcrumbs' in event_data and event_data['breadcrumbs']:
            breadcrumbs = event_data['breadcrumbs']['values']
            print(f"\nBREADCRUMBS ({len(breadcrumbs)} items):")
            print("-" * 80)
            
            for bc in breadcrumbs[-10:]:  # Últimos 10
                timestamp = bc.get('timestamp', '')
                category = bc.get('category', '')
                message = bc.get('message', '')
                level = bc.get('level', '')
                
                print(f"[{timestamp}] {category} ({level}): {message}")
                
                if bc.get('data'):
                    for key, value in bc['data'].items():
                        print(f"  {key}: {value}")
        
        # Guardar evento completo
        with open(f"event_details_{event_id}.json", 'w', encoding='utf-8') as f:
            json.dump(event_data, f, indent=2, ensure_ascii=False)
        
        print(f"\nEvento completo guardado en: event_details_{event_id}.json")
        
    else:
        print(f"Error obteniendo evento: {response.status_code}")
        print(response.text)

if __name__ == "__main__":
    # Buscar evento específico del ANR
    event_id = "42fd596b893447829baf784025d45670"
    get_event_stacktrace(event_id)