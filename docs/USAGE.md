# Usage Guide

Detailed guide for using CIS Controls to CCI/NIST mappings in compliance automation workflows.

## Choosing the Right Version

| Your CIS Controls Version | Use This Mapping File |
|--------------------------|----------------------|
| CIS Controls v7 or v7.1 | `cis-cci-mapping-v7.json` |
| CIS Controls v8 | `cis-cci-mapping-v8.json` |
| CIS Controls v8.1 | `cis-cci-mapping-v8.1.json` |

**Important:** v7 and v8 mappings are NOT interchangeable. All overlapping safeguards have different CCI assignments between versions.

**For new projects:** Use v8 or v8.1 (more precise mappings, higher confidence).

## Common Use Cases

### 1. InSpec Profile Tagging

Tag InSpec controls with CCI/NIST references for STIG-ready output.

**Load mapping data:**
```ruby
require 'json'

mapping_file = 'mappings/cis-cci-mapping-v8.json'
mapping_data = JSON.parse(File.read(mapping_file))
cis_map = mapping_data['mappings'].index_by { |m| m['cis_id'] }
```

**Tag a control:**
```ruby
mapping = cis_map['5.4']

control 'cis-5.4' do
  title mapping['cis_title']

  tag cis_controls: ['5.4']
  tag cci: [mapping['primary_cci']['cci']]
  tag nist: [mapping['nist_control']]

  # Your describe blocks...
end
```

**See:** `examples/ruby-inspec-example.rb` for complete examples.

### 2. SCAP Content Development

Map CIS benchmarks to CCIs for XCCDF checklists.

**Python extraction:**
```python
import json

with open('mappings/cis-cci-mapping-v8.json') as f:
    data = json.load(f)

# Build XCCDF Rule mappings
for mapping in data['mappings']:
    rule_id = f"xccdf_org.cisecurity_rule_{mapping['cis_id']}"
    cci = mapping['primary_cci']['cci']

    print(f'<Rule id="{rule_id}">')
    print(f'  <ident system="http://cyber.mil/cci">{cci}</ident>')
    print(f'</Rule>')
```

### 3. Compliance Reporting

Generate reports showing CIS Controls coverage with CCI/NIST references.

**Query all AC (Access Control) mappings:**
```bash
jq -r '.mappings[] | select(.nist_control | startswith("AC-")) |
  "\(.cis_id),\(.cis_title),\(.primary_cci.cci),\(.nist_control)"' \
  mappings/cis-cci-mapping-v8.json > ac-controls.csv
```

### 4. OSCAL Catalog Generation

Convert CIS Controls to OSCAL format with NIST control linkages.

```python
import json

with open('mappings/cis-cci-mapping-v8.json') as f:
    data = json.load(f)

# Generate OSCAL control mapping
for mapping in data['mappings']:
    oscal_control = {
        "id": f"cis-{mapping['cis_id']}",
        "title": mapping['cis_title'],
        "links": [
            {"href": f"#cci-{mapping['primary_cci']['cci']}", "rel": "related"},
            {"href": f"#nist-{mapping['nist_control']}", "rel": "related"}
        ]
    }
    # Build your OSCAL structure...
```

### 5. Security Control Mapping

Cross-reference CIS Controls with NIST baselines.

**Find all LOW baseline controls:**
```bash
# Assuming you have NIST baseline data
for cci in $(jq -r '.mappings[].primary_cci.cci' mappings/cis-cci-mapping-v8.json); do
    # Check if CCI is in LOW baseline
    # Map back to CIS Controls
done
```

## Command-Line Tools

### Query Tool

Use `tools/query-mapping.sh` for quick lookups:

```bash
# Get CCI for CIS 5.4
./tools/query-mapping.sh cci 5.4

# Find all CIS Controls for NIST AC-2
./tools/query-mapping.sh nist AC-2 v8

# List all controls in AC family
./tools/query-mapping.sh family AC v8

# Show statistics
./tools/query-mapping.sh stats v8
```

### Validation Tool

Use `tools/validate-mapping.py` to verify mappings:

```bash
# Validate all versions
python3 tools/validate-mapping.py all

# Validate v8 with 20 API samples
python3 tools/validate-mapping.py v8 --sample-size 20

# Reproducible validation
python3 tools/validate-mapping.py v8 --seed 42
```

## Data Structure

### Mapping Entry

Each entry in the `mappings` array:

```json
{
  "cis_id": "5.4",
  "cis_title": "Restrict Administrator Privileges to Dedicated Administrator Accounts",
  "primary_cci": {
    "cci": "CCI-002235",
    "confidence": 0.95,
    "reasoning": "AC-6(10).1 prevents non-privileged users from executing privileged functions..."
  },
  "supporting_ccis": [
    {
      "cci": "CCI-002227",
      "confidence": 0.90,
      "reasoning": "AC-6(5).2 restricts privileged accounts to defined personnel/roles"
    }
  ],
  "nist_control": "AC-6 (5)",
  "coverage_assessment": "Strong coverage. AC-6(5) and AC-6(10) together...",
  "mapping_status": "OFFICIAL"
}
```

### Understanding Confidence Scores

| Range | Use Case |
|-------|----------|
| 0.95-1.00 | High confidence — use without additional review |
| 0.90-0.94 | Strong mapping — suitable for most compliance uses |
| 0.80-0.89 | Good mapping — may want to review for critical controls |
| <0.80 | Not included in dataset (insufficient confidence) |

### Mapping Status Values

| Status | Meaning |
|--------|---------|
| `OFFICIAL` | Derived from authoritative DISA CCI database via API |
| `MANUAL` | Expert-assigned where no direct API mapping exists |
| `NOT_MAPPED` | CIS explicitly designates as unmapped (e.g., 0.0 sentinel) |

## Integration Patterns

### Pattern 1: Static Lookup

Load mappings once at profile/script initialization:

```python
# Cache mappings in memory
MAPPINGS = {}

def load_mappings():
    global MAPPINGS
    with open('mappings/cis-cci-mapping-v8.json') as f:
        data = json.load(f)
        MAPPINGS = {m['cis_id']: m for m in data['mappings']}

load_mappings()

# Fast lookup
cci = MAPPINGS['5.4']['primary_cci']['cci']
```

### Pattern 2: Dynamic Query

Query on-demand using jq:

```bash
get_cci() {
    local cis_id=$1
    jq -r ".mappings[] | select(.cis_id == \"$cis_id\") | .primary_cci.cci" \
        mappings/cis-cci-mapping-v8.json
}

CCI=$(get_cci "5.4")
echo "CCI for 5.4: $CCI"
```

### Pattern 3: Bulk Processing

Process all mappings for catalog generation:

```python
import json

with open('mappings/cis-cci-mapping-v8.json') as f:
    data = json.load(f)

# Generate control catalog
for mapping in data['mappings']:
    create_control(
        id=f"cis-{mapping['cis_id']}",
        title=mapping['cis_title'],
        cci=mapping['primary_cci']['cci'],
        nist=mapping['nist_control']
    )
```

## Advanced Queries

### Find High-Impact Controls

```bash
# Controls mapping to HIGH baseline NIST controls
# (Assumes you have NIST baseline data)
jq -r '.mappings[] | select(.nist_control as $n |
  ["AC-2", "AC-3", "AC-6", "AU-2", "AU-12", "IA-2", "SC-7", "SI-4"] |
  any(. == $n or ($n | startswith(. + " ")) or ($n | startswith(. + "("))))
  | "\(.cis_id): \(.nist_control)"' \
  mappings/cis-cci-mapping-v8.json
```

### Compare Versions

```bash
# Find controls with different CCIs between v7 and v8
comm -12 \
  <(jq -r '.mappings[].cis_id' mappings/cis-cci-mapping-v7.json | sort) \
  <(jq -r '.mappings[].cis_id' mappings/cis-cci-mapping-v8.json | sort) | \
while read cis_id; do
  v7_cci=$(jq -r ".mappings[] | select(.cis_id == \"$cis_id\") | .primary_cci.cci" mappings/cis-cci-mapping-v7.json)
  v8_cci=$(jq -r ".mappings[] | select(.cis_id == \"$cis_id\") | .primary_cci.cci" mappings/cis-cci-mapping-v8.json)
  if [ "$v7_cci" != "$v8_cci" ]; then
    echo "$cis_id: v7=$v7_cci, v8=$v8_cci"
  fi
done
```

### Export to Different Formats

**CSV for spreadsheets:**
```bash
jq -r '["CIS ID","Title","CCI","NIST Control","Confidence"],
       (.mappings[] | [.cis_id, .cis_title, .primary_cci.cci, .nist_control, .primary_cci.confidence]) |
       @csv' \
  mappings/cis-cci-mapping-v8.json > cis-v8-mappings.csv
```

**Markdown table:**
```bash
echo "| CIS ID | CCI | NIST Control | Confidence |"
echo "|--------|-----|--------------|------------|"
jq -r '.mappings[] |
  "| \(.cis_id) | \(.primary_cci.cci) | \(.nist_control) | \(.primary_cci.confidence) |"' \
  mappings/cis-cci-mapping-v8.json
```

## Troubleshooting

### Issue: CCI API Returns Different NIST Control

If the cyber.trackr.live API shows a different NIST control than the mapping:

1. Verify you're querying the correct CCI: `curl -s 'https://cyber.trackr.live/api/cci/CCI-XXXXXX'`
2. Check if the mapping uses a control enhancement (e.g., "AC-6 (5)" vs "AC-6")
3. Review the reasoning field — mapping may use a more specific enhancement
4. [Open an issue](https://github.com/mitre/cis-cci-mappings/issues) if you believe it's incorrect

### Issue: Missing Safeguard

If a CIS safeguard is missing from the mapping file:

1. Check if you're using the correct version (v7 vs v8)
2. Verify the safeguard ID exists in that CIS Controls version
3. Some v7 safeguards were deprecated in v8 (see cross-version analysis)
4. [Open an issue](https://github.com/mitre/cis-cci-mappings/issues) to request the mapping

### Issue: Low Confidence Score

If a mapping has confidence <0.85 and you need higher certainty:

1. Review the `coverage_assessment` — it explains any gaps
2. Check `supporting_ccis` — additional CCIs may provide better coverage
3. Verify the mapping via CCI API to understand the alignment
4. Consider proposing an alternative CCI if you find a better match

## Best Practices

### Do:
- ✅ Use the version matching your CIS Controls framework
- ✅ Review confidence scores for critical controls
- ✅ Include both primary and supporting CCIs when appropriate
- ✅ Validate mappings via API before production use
- ✅ Document which mapping version you're using

### Don't:
- ❌ Mix v7 and v8 mappings in the same profile
- ❌ Use mappings with confidence <0.80 without review
- ❌ Treat these as official DISA or NIST guidance
- ❌ Ignore the reasoning and coverage assessment fields
- ❌ Assume all safeguards have identical mappings across versions

## Additional Resources

- [METHODOLOGY.md](METHODOLOGY.md) — How mappings were created
- [CONTRIBUTING.md](CONTRIBUTING.md) — How to propose updates
- [Validation Reports](validation/) — Quality assurance documentation
- [Examples](../examples/) — Code examples in Ruby, Python, jq

---

For usage questions, [open an issue](https://github.com/mitre/cis-cci-mappings/issues) or contact the maintainers.
