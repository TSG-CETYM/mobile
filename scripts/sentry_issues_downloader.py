#!/usr/bin/env python3
"""
Script para descargar issues de Sentry usando la API REST
Configuración basada en el proyecto de trazabilidad de yerba mate
"""

import requests
import json
import datetime
from typing import Dict, List, Optional
import os
import argparse

class SentryIssuesDownloader:
    def __init__(self, auth_token: str, org_slug: str = None, project_slug: str = None):
        self.auth_token = auth_token
        self.base_url = "https://sentry.io/api/0"
        self.org_slug = org_slug
        self.project_slug = project_slug
        
        self.headers = {
            "Authorization": f"Bearer {auth_token}",
            "Content-Type": "application/json"
        }
    
    def get_organizations(self) -> List[Dict]:
        """Obtiene lista de organizaciones disponibles"""
        url = f"{self.base_url}/organizations/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo organizaciones: {response.status_code}")
            print(response.text)
            return []
    
    def get_projects(self, org_slug: str = None) -> List[Dict]:
        """Obtiene lista de proyectos disponibles"""
        if org_slug is None:
            org_slug = self.org_slug
            
        if org_slug is None:
            print("Error: Se necesita especificar org_slug")
            return []
            
        url = f"{self.base_url}/organizations/{org_slug}/projects/"
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo proyectos: {response.status_code}")
            print(response.text)
            return []
    
    def get_issues(self, 
                   statsPeriod: str = "14d",
                   query: str = "",
                   sort: str = "date",
                   limit: int = 100) -> List[Dict]:
        """
        Obtiene issues del proyecto
        
        Args:
            statsPeriod: Período de tiempo (14d, 7d, 24h, etc.)
            query: Query de filtrado (ej: "is:unresolved", "environment:production")
            sort: Ordenamiento (date, new, freq, priority)
            limit: Límite de resultados
        """
        url = f"{self.base_url}/projects/{self.org_slug}/{self.project_slug}/issues/"
        
        params = {
            "statsPeriod": statsPeriod,
            "query": query,
            "sort": sort,
            "limit": limit
        }
        
        response = requests.get(url, headers=self.headers, params=params)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo issues: {response.status_code}")
            print(response.text)
            return []
    
    def get_issue_events(self, issue_id: str, limit: int = 50) -> List[Dict]:
        """Obtiene eventos específicos de un issue"""
        url = f"{self.base_url}/issues/{issue_id}/events/"
        
        params = {"limit": limit}
        response = requests.get(url, headers=self.headers, params=params)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo eventos del issue {issue_id}: {response.status_code}")
            return []
    
    def get_issue_details(self, issue_id: str) -> Optional[Dict]:
        """Obtiene detalles completos de un issue"""
        url = f"{self.base_url}/issues/{issue_id}/"
        
        response = requests.get(url, headers=self.headers)
        
        if response.status_code == 200:
            return response.json()
        else:
            print(f"Error obteniendo detalles del issue {issue_id}: {response.status_code}")
            return None
    
    def download_issues_report(self, 
                             statsPeriod: str = "14d",
                             include_events: bool = True,
                             output_file: str = None) -> Dict:
        """
        Descarga un reporte completo de issues
        
        Args:
            statsPeriod: Período de tiempo
            include_events: Si incluir eventos de cada issue
            output_file: Archivo donde guardar el reporte
        """
        print(f"Descargando issues de los últimos {statsPeriod}...")
        
        # Obtener issues principales
        issues = self.get_issues(statsPeriod=statsPeriod)
        
        report = {
            "metadata": {
                "generated_at": datetime.datetime.now().isoformat(),
                "organization": self.org_slug,
                "project": self.project_slug,
                "period": statsPeriod,
                "total_issues": len(issues)
            },
            "issues": []
        }
        
        for i, issue in enumerate(issues):
            print(f"Procesando issue {i+1}/{len(issues)}: {issue.get('title', 'Sin título')}")
            
            # Obtener detalles completos del issue
            issue_details = self.get_issue_details(issue['id'])
            
            issue_data = {
                "basic_info": issue,
                "details": issue_details
            }
            
            # Obtener eventos si se solicita
            if include_events:
                events = self.get_issue_events(issue['id'])
                issue_data["events"] = events
            
            report["issues"].append(issue_data)
        
        # Guardar reporte
        if output_file is None:
            timestamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
            output_file = f"sentry_issues_report_{timestamp}.json"
        
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        
        print(f"Reporte guardado en: {output_file}")
        return report
    
    def get_error_summary(self, statsPeriod: str = "7d") -> Dict:
        """Obtiene un resumen de errores más comunes"""
        issues = self.get_issues(
            statsPeriod=statsPeriod,
            query="is:unresolved",
            sort="freq",
            limit=50
        )
        
        summary = {
            "period": statsPeriod,
            "total_unresolved": len(issues),
            "top_errors": []
        }
        
        for issue in issues[:10]:  # Top 10 errores
            error_info = {
                "title": issue.get('title', 'Sin título'),
                "count": issue.get('count', 0),
                "users_affected": issue.get('userCount', 0),
                "first_seen": issue.get('firstSeen'),
                "last_seen": issue.get('lastSeen'),
                "level": issue.get('level'),
                "platform": issue.get('platform'),
                "short_id": issue.get('shortId'),
                "permalink": issue.get('permalink')
            }
            summary["top_errors"].append(error_info)
        
        return summary

def main():
    parser = argparse.ArgumentParser(description="Descarga issues de Sentry")
    parser.add_argument("--period", default="14d", help="Período de tiempo (ej: 14d, 7d, 24h)")
    parser.add_argument("--summary", action="store_true", help="Solo mostrar resumen de errores")
    parser.add_argument("--no-events", action="store_true", help="No incluir eventos detallados")
    parser.add_argument("--output", help="Archivo de salida")
    parser.add_argument("--query", default="", help="Query de filtrado")
    parser.add_argument("--list-orgs", action="store_true", help="Listar organizaciones disponibles")
    parser.add_argument("--list-projects", help="Listar proyectos de una organización")
    parser.add_argument("--org", help="Slug de la organización")
    parser.add_argument("--project", help="Slug del proyecto")
    
    args = parser.parse_args()
    
    # Token desde variable de entorno o hardcodeado
    token = ""
    
    downloader = SentryIssuesDownloader(token, args.org, args.project)
    
    if args.list_orgs:
        print("Obteniendo organizaciones disponibles...")
        orgs = downloader.get_organizations()
        print("\nOrganizaciones disponibles:")
        print("-" * 50)
        for org in orgs:
            print(f"- Slug: {org['slug']}")
            print(f"  Nombre: {org['name']}")
            print(f"  ID: {org['id']}")
            print()
        return
    
    if args.list_projects:
        print(f"Obteniendo proyectos de la organización '{args.list_projects}'...")
        projects = downloader.get_projects(args.list_projects)
        print(f"\nProyectos en '{args.list_projects}':")
        print("-" * 50)
        for project in projects:
            print(f"- Slug: {project['slug']}")
            print(f"  Nombre: {project['name']}")
            print(f"  ID: {project['id']}")
            print(f"  Plataforma: {project['platform']}")
            print()
        return
    
    if args.summary:
        print("Generando resumen de errores...")
        summary = downloader.get_error_summary(args.period)
        
        print(f"\n=== RESUMEN DE ERRORES ({summary['period']}) ===")
        print(f"Total de issues sin resolver: {summary['total_unresolved']}")
        print("\nTop 10 errores más frecuentes:")
        print("-" * 80)
        
        for i, error in enumerate(summary['top_errors'], 1):
            print(f"{i}. {error['title']}")
            print(f"   Ocurrencias: {error['count']} | Usuarios afectados: {error['users_affected']}")
            print(f"   Nivel: {error['level']} | Plataforma: {error['platform']}")
            print(f"   ID: {error['short_id']}")
            print(f"   Último evento: {error['last_seen']}")
            print()
    else:
        # Descargar reporte completo
        report = downloader.download_issues_report(
            statsPeriod=args.period,
            include_events=not args.no_events,
            output_file=args.output
        )
        
        print(f"\nResumen del reporte:")
        print(f"- Total de issues: {report['metadata']['total_issues']}")
        print(f"- Período: {report['metadata']['period']}")
        print(f"- Organización: {report['metadata']['organization']}")
        print(f"- Proyecto: {report['metadata']['project']}")

if __name__ == "__main__":
    main()