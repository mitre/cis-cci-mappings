#!/usr/bin/env python3
"""
Example: Using CIS-CCI mappings in Python

This example shows how to load and query CIS Controls to CCI/NIST mappings
for compliance automation and reporting.
"""

import json
from pathlib import Path
from typing import Dict, List, Optional

# Load mapping file
def load_mapping(version: str = "v8") -> Dict:
    """Load CIS Controls mapping file for specified version."""
    mapping_file = Path(__file__).parent.parent / "mappings" / f"cis-cci-mapping-{version}.json"
    with open(mapping_file) as f:
        return json.load(f)

# Example 1: Get CCI for a specific CIS Control
def get_cci_for_control(cis_id: str, version: str = "v8") -> Optional[Dict]:
    """Get CCI/NIST mapping for a specific CIS Control ID."""
    data = load_mapping(version)

    for mapping in data['mappings']:
        if mapping['cis_id'] == cis_id:
            return {
                'cis_id': cis_id,
                'title': mapping['cis_title'],
                'primary_cci': mapping['primary_cci']['cci'],
                'nist_control': mapping['nist_control'],
                'confidence': mapping['primary_cci']['confidence']
            }
    return None

# Example 2: Find all controls for a NIST family
def find_by_nist_family(nist_family: str, version: str = "v8") -> List[Dict]:
    """Find all CIS Controls that map to a NIST control family (e.g., 'AC', 'AU')."""
    data = load_mapping(version)
    results = []

    for mapping in data['mappings']:
        nist_control = mapping['nist_control']
        if nist_control.startswith(f"{nist_family}-"):
            results.append({
                'cis_id': mapping['cis_id'],
                'title': mapping['cis_title'],
                'cci': mapping['primary_cci']['cci'],
                'nist_control': nist_control,
                'confidence': mapping['primary_cci']['confidence']
            })

    return sorted(results, key=lambda x: x['cis_id'])

# Example 3: Generate InSpec tags for a control
def generate_inspec_tags(cis_id: str, version: str = "v8") -> str:
    """Generate InSpec tag lines for a CIS Control."""
    data = load_mapping(version)

    for mapping in data['mappings']:
        if mapping['cis_id'] == cis_id:
            tags = []
            tags.append(f"  tag cis_controls: ['{cis_id}']")
            tags.append(f"  tag cci: ['{mapping['primary_cci']['cci']}']")
            tags.append(f"  tag nist: ['{mapping['nist_control']}']")

            # Add supporting CCIs if present
            if mapping.get('supporting_ccis'):
                supporting = [sc['cci'] for sc in mapping['supporting_ccis']]
                if supporting:
                    tags.append(f"  tag cci_supporting: {supporting}")

            return '\n'.join(tags)

    return ""

# Example 4: Statistics
def get_statistics(version: str = "v8") -> Dict:
    """Get statistics about the mapping dataset."""
    data = load_mapping(version)
    mappings = data['mappings']

    # Count by NIST family
    nist_families = {}
    for mapping in mappings:
        family = mapping['nist_control'].split('-')[0] if mapping['nist_control'] != 'N/A' else 'N/A'
        nist_families[family] = nist_families.get(family, 0) + 1

    # Confidence distribution
    confidences = [m['primary_cci']['confidence'] for m in mappings if m['primary_cci']]

    return {
        'total_entries': data['entry_count'],
        'cis_version': data['cis_controls_version'],
        'avg_confidence': sum(confidences) / len(confidences) if confidences else 0,
        'min_confidence': min(confidences) if confidences else 0,
        'max_confidence': max(confidences) if confidences else 0,
        'nist_families': dict(sorted(nist_families.items(), key=lambda x: -x[1])[:10])
    }


if __name__ == '__main__':
    # Example usage

    # Get CCI for CIS 5.4
    result = get_cci_for_control('5.4')
    print(f"CIS 5.4: {result['primary_cci']} → {result['nist_control']}")
    print(f"  Title: {result['title']}")
    print(f"  Confidence: {result['confidence']}")
    print()

    # Find all AC (Access Control) mappings
    ac_controls = find_by_nist_family('AC')
    print(f"Found {len(ac_controls)} CIS Controls mapping to AC family:")
    for ctrl in ac_controls[:5]:
        print(f"  {ctrl['cis_id']}: {ctrl['cci']} → {ctrl['nist_control']}")
    print()

    # Generate InSpec tags
    tags = generate_inspec_tags('5.4')
    print("InSpec tags for CIS 5.4:")
    print(tags)
    print()

    # Show statistics
    stats = get_statistics()
    print("Dataset statistics:")
    print(f"  Total entries: {stats['total_entries']}")
    print(f"  CIS version: {stats['cis_version']}")
    print(f"  Avg confidence: {stats['avg_confidence']:.3f}")
    print(f"  Top NIST families:")
    for family, count in list(stats['nist_families'].items())[:5]:
        print(f"    {family}: {count}")
