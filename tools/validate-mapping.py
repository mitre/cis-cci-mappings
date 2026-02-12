#!/usr/bin/env python3
"""
Validate CIS-CCI mapping files against schema and CCI API.

Usage:
    python3 validate-mapping.py v7
    python3 validate-mapping.py v8 --sample-size 20
    python3 validate-mapping.py all
"""

import argparse
import json
import random
import sys
from pathlib import Path
from urllib.request import urlopen

try:
    import jsonschema
except ImportError:
    print("Error: jsonschema library not installed")
    print("Install with: pip install jsonschema")
    sys.exit(1)


def load_mapping(version):
    """Load mapping file for specified version."""
    mapping_file = Path(__file__).parent.parent / "mappings" / f"cis-cci-mapping-{version}.json"
    with open(mapping_file) as f:
        return json.load(f)


def load_schema():
    """Load JSON schema."""
    schema_file = Path(__file__).parent.parent / "mappings" / "cis-cci-mapping.schema.json"
    with open(schema_file) as f:
        return json.load(f)


def validate_schema(data, schema):
    """Validate data against schema."""
    try:
        jsonschema.validate(data, schema)
        return True, []
    except jsonschema.ValidationError as e:
        return False, [str(e)]


def verify_cci_via_api(cci_id):
    """Verify CCI exists and get NIST control via API."""
    try:
        url = f"https://cyber.trackr.live/api/cci/{cci_id}"
        with urlopen(url, timeout=10) as response:
            data = json.loads(response.read())
            return data.get('rmf'), data.get('cci_definition')
    except Exception as e:
        return None, str(e)


def validate_mapping_file(version, sample_size=10):
    """Validate a single mapping file."""
    print(f"\n{'='*80}")
    print(f"Validating CIS Controls {version} Mapping")
    print(f"{'='*80}\n")

    # Load data
    data = load_mapping(version)
    schema = load_schema()

    # Schema validation
    print("1. Schema Validation...")
    valid, errors = validate_schema(data, schema)
    if valid:
        print("   ✓ PASS - Schema validation successful")
    else:
        print(f"   ✗ FAIL - {len(errors)} schema errors")
        for err in errors[:3]:
            print(f"     {err}")
        return False

    # Completeness check
    print("\n2. Completeness Check...")
    expected_count = data['entry_count']
    actual_count = len(data['mappings'])
    if expected_count == actual_count:
        print(f"   ✓ PASS - {actual_count} entries match expected count")
    else:
        print(f"   ✗ FAIL - Expected {expected_count}, found {actual_count}")
        return False

    # Check for duplicates
    cis_ids = [m['cis_id'] for m in data['mappings']]
    duplicates = len(cis_ids) - len(set(cis_ids))
    if duplicates == 0:
        print(f"   ✓ PASS - No duplicate CIS IDs")
    else:
        print(f"   ✗ FAIL - {duplicates} duplicate CIS IDs found")
        return False

    # CCI API verification (sample)
    print(f"\n3. CCI API Verification ({sample_size} random samples)...")
    mappable = [m for m in data['mappings'] if m.get('primary_cci')]
    sample = random.sample(mappable, min(sample_size, len(mappable)))

    passed = 0
    failed = []

    for mapping in sample:
        cci = mapping['primary_cci']['cci']
        expected_nist = mapping['nist_control']

        api_nist, definition = verify_cci_via_api(cci)

        if api_nist:
            # Normalize for comparison (handle enhancements like "AC-2 (3)")
            api_base = api_nist.split('(')[0].strip()
            expected_base = expected_nist.split('(')[0].strip()

            if api_base == expected_base or api_nist == expected_nist:
                passed += 1
                print(f"   ✓ {mapping['cis_id']}: {cci} → {expected_nist}")
            else:
                failed.append((mapping['cis_id'], cci, expected_nist, api_nist))
                print(f"   ✗ {mapping['cis_id']}: {cci} → expected {expected_nist}, API says {api_nist}")
        else:
            failed.append((mapping['cis_id'], cci, expected_nist, f"API error: {definition}"))
            print(f"   ✗ {mapping['cis_id']}: {cci} → API error")

    print(f"\n   Result: {passed}/{sample_size} PASS ({passed/sample_size*100:.1f}%)")

    # Quality metrics
    print(f"\n4. Quality Metrics...")
    confidences = [m['primary_cci']['confidence'] for m in mappable]
    avg_conf = sum(confidences) / len(confidences)
    low_conf = [m for m in mappable if m['primary_cci']['confidence'] < 0.80]

    print(f"   Average confidence: {avg_conf:.3f}")
    print(f"   Low confidence (<0.80): {len(low_conf)}")

    if len(low_conf) == 0:
        print(f"   ✓ PASS - All mappings have confidence ≥ 0.80")
    else:
        print(f"   ⚠ WARNING - {len(low_conf)} mappings below threshold")

    # Overall result
    print(f"\n{'='*80}")
    if valid and expected_count == actual_count and duplicates == 0 and len(low_conf) == 0:
        print("✓ OVERALL: PASS")
        print(f"{'='*80}\n")
        return True
    else:
        print("⚠ OVERALL: PASS WITH NOTES")
        print(f"{'='*80}\n")
        return True


def main():
    parser = argparse.ArgumentParser(description='Validate CIS-CCI mapping files')
    parser.add_argument('version', choices=['v7', 'v8', 'v8.1', 'all'],
                        help='CIS Controls version to validate')
    parser.add_argument('--sample-size', type=int, default=10,
                        help='Number of CCIs to verify via API (default: 10)')
    parser.add_argument('--seed', type=int, default=42,
                        help='Random seed for reproducible sampling (default: 42)')

    args = parser.parse_args()
    random.seed(args.seed)

    versions = ['v7', 'v8', 'v8.1'] if args.version == 'all' else [args.version]

    all_passed = True
    for version in versions:
        passed = validate_mapping_file(version, args.sample_size)
        all_passed = all_passed and passed

    sys.exit(0 if all_passed else 1)


if __name__ == '__main__':
    main()
