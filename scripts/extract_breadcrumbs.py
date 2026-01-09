#!/usr/bin/env python3
"""
Script para extraer y analizar breadcrumbs de un evento Sentry
"""

import json
import datetime

def analyze_breadcrumbs(event_file):
    with open(event_file, 'r', encoding='utf-8') as f:
        event_data = json.load(f)
    
    # Buscar breadcrumbs
    breadcrumbs = []
    for entry in event_data.get('entries', []):
        if entry.get('type') == 'breadcrumbs':
            breadcrumbs = entry.get('data', {}).get('values', [])
            break
    
    if not breadcrumbs:
        print("No se encontraron breadcrumbs")
        return
    
    print(f"ANÁLISIS DE BREADCRUMBS - Total: {len(breadcrumbs)}")
    print("=" * 80)
    
    # Filtrar y mostrar breadcrumbs relevantes
    ui_events = []
    navigation_events = []
    network_events = []
    lifecycle_events = []
    
    for bc in breadcrumbs:
        timestamp = bc.get('timestamp', '')
        category = bc.get('category', '')
        bc_type = bc.get('type', '')
        message = bc.get('message', '')
        data = bc.get('data', {})
        
        if category == 'ui.click':
            ui_events.append({
                'timestamp': timestamp,
                'type': 'UI_CLICK',
                'data': data
            })
        elif category == 'navigation':
            navigation_events.append({
                'timestamp': timestamp,
                'type': 'NAVIGATION',
                'data': data
            })
        elif category in ['network.event', 'http']:
            network_events.append({
                'timestamp': timestamp,
                'type': 'NETWORK',
                'category': category,
                'data': data
            })
        elif category in ['app.lifecycle', 'ui.lifecycle']:
            lifecycle_events.append({
                'timestamp': timestamp,
                'type': 'LIFECYCLE',
                'category': category,
                'data': data
            })
    
    # Mostrar secuencia de eventos UI
    if ui_events:
        print(f"\n📱 EVENTOS UI ({len(ui_events)} eventos):")
        print("-" * 50)
        for event in ui_events[-10:]:  # Últimos 10
            timestamp = event['timestamp'].split('T')[1][:12]  # HH:MM:SS.sss
            elements = []
            if 'path' in event['data']:
                for path_item in event['data']['path']:
                    if 'element' in path_item:
                        elements.append(path_item['element'])
            element_str = ' -> '.join(elements) if elements else 'Unknown'
            print(f"  [{timestamp}] Click: {element_str}")
            
            # Mostrar detalles adicionales si existen
            if 'view.class' in event['data']:
                print(f"               View: {event['data']['view.class']}")
    
    # Mostrar eventos de red
    if network_events:
        print(f"\n🌐 EVENTOS DE RED ({len(network_events)} eventos):")
        print("-" * 50)
        for event in network_events[-5:]:  # Últimos 5
            timestamp = event['timestamp'].split('T')[1][:12]
            action = event['data'].get('action', 'Unknown')
            if event['category'] == 'network.event':
                print(f"  [{timestamp}] Network: {action}")
                if 'network_type' in event['data']:
                    print(f"               Type: {event['data']['network_type']}")
                    print(f"               Signal: {event['data'].get('signal_strength', 'N/A')}")
    
    # Mostrar eventos de ciclo de vida
    if lifecycle_events:
        print(f"\n🔄 EVENTOS LIFECYCLE ({len(lifecycle_events)} eventos):")
        print("-" * 50)
        for event in lifecycle_events[-10:]:  # Últimos 10
            timestamp = event['timestamp'].split('T')[1][:12]
            state = event['data'].get('state', event['data'].get('screen', 'Unknown'))
            print(f"  [{timestamp}] {event['category']}: {state}")
    
    # Buscar patrones sospechosos
    print(f"\n🔍 ANÁLISIS DE PATRONES:")
    print("-" * 50)
    
    # Clicks rápidos consecutivos
    click_times = []
    for event in ui_events:
        try:
            dt = datetime.datetime.fromisoformat(event['timestamp'].replace('Z', '+00:00'))
            click_times.append(dt)
        except:
            pass
    
    if len(click_times) > 1:
        rapid_clicks = []
        for i in range(1, len(click_times)):
            time_diff = (click_times[i] - click_times[i-1]).total_seconds()
            if time_diff < 1.0:  # Menos de 1 segundo
                rapid_clicks.append(time_diff)
        
        if rapid_clicks:
            print(f"  ⚠️ Clicks rápidos detectados: {len(rapid_clicks)} clicks en <1s")
            print(f"     Mínimo intervalo: {min(rapid_clicks):.3f}s")
    
    # Timeline final antes del ANR
    print(f"\n⏰ TIMELINE ANTES DEL ANR:")
    print("-" * 50)
    
    all_events = []
    for event in ui_events[-5:]:
        all_events.append((event['timestamp'], 'UI_CLICK', f"Click en UI"))
    for event in network_events[-3:]:
        all_events.append((event['timestamp'], 'NETWORK', event['data'].get('action', 'Network event')))
    for event in lifecycle_events[-5:]:
        all_events.append((event['timestamp'], 'LIFECYCLE', f"{event['category']}: {event['data'].get('state', 'Unknown')}"))
    
    # Ordenar por timestamp
    all_events.sort(key=lambda x: x[0])
    
    for timestamp, event_type, description in all_events[-10:]:
        time_str = timestamp.split('T')[1][:12]
        print(f"  [{time_str}] {event_type}: {description}")

if __name__ == "__main__":
    event_file = "event_details_42fd596b893447829baf784025d45670.json"
    analyze_breadcrumbs(event_file)