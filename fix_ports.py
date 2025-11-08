import yaml
import sys

# Mappings de correction
port_corrections = {
    'service-authentification': {'old': 8080, 'new': 8081},
    'service-patient': {'old': 8081, 'new': 8082},
    'service-consultation': {'old': 8082, 'new': 8083},
    'service-laboratoire': {'old': 8083, 'new': 8085},
    'service-facturation': {'old': 8084, 'new': 8084},  # Déjà correct
    'service-notification': {'old': 8085, 'new': 8086},
    'service-statistique': {'old': 8086, 'new': 8087}
}

# Lire le fichier
with open('docker-compose.yml', 'r') as f:
    data = yaml.safe_load(f)

# Appliquer les corrections
for service, correction in port_corrections.items():
    if service in data['services'] and 'ports' in data['services'][service]:
        for port_mapping in data['services'][service]['ports']:
            if isinstance(port_mapping, str) and f":{correction['old']}" in port_mapping:
                port_mapping = port_mapping.replace(f":{correction['old']}", f":{correction['new']}")
            elif isinstance(port_mapping, dict) and port_mapping.get('target') == correction['old']:
                port_mapping['target'] = correction['new']

# Écrire le fichier corrigé
with open('docker-compose.yml', 'w') as f:
    yaml.dump(data, f, default_flow_style=False)

print("✅ Corrections appliquées avec succès!")
