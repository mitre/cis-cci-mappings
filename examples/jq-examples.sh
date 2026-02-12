#!/bin/bash
#
# Example: Using CIS-CCI mappings with jq
#
# jq is a lightweight command-line JSON processor
# Install: brew install jq (macOS) or apt-get install jq (Linux)

MAPPING_DIR="$(cd "$(dirname "$0")/../mappings" && pwd)"
V8_FILE="$MAPPING_DIR/cis-cci-mapping-v8.json"

# Example 1: Get CCI for a specific CIS Control
echo "=== Example 1: Get CCI for CIS 5.4 ==="
jq '.mappings[] | select(.cis_id == "5.4") | {cis_id, primary_cci: .primary_cci.cci, nist_control}' "$V8_FILE"
echo

# Example 2: List all controls for a NIST family (e.g., AC)
echo "=== Example 2: All CIS Controls mapping to AC (Access Control) ==="
jq -r '.mappings[] | select(.nist_control | startswith("AC-")) | "\(.cis_id): \(.primary_cci.cci) → \(.nist_control)"' "$V8_FILE" | head -10
echo

# Example 3: Find high-confidence mappings (≥ 0.95)
echo "=== Example 3: High-confidence mappings (≥ 0.95) ==="
jq -r '.mappings[] | select(.primary_cci.confidence >= 0.95) | "\(.cis_id): confidence \(.primary_cci.confidence)"' "$V8_FILE" | head -10
echo

# Example 4: Get all CCIs for a control (primary + supporting)
echo "=== Example 4: All CCIs for CIS 5.4 (primary + supporting) ==="
jq '.mappings[] | select(.cis_id == "5.4") | {primary: .primary_cci.cci, supporting: [.supporting_ccis[].cci]}' "$V8_FILE"
echo

# Example 5: Count mappings by NIST family
echo "=== Example 5: Count of CIS Controls by NIST family ==="
jq -r '.mappings[] | .nist_control | split("-")[0]' "$V8_FILE" | sort | uniq -c | sort -rn | head -10
echo

# Example 6: Find controls with no supporting CCIs
echo "=== Example 6: Controls with no supporting CCIs ==="
jq -r '.mappings[] | select(.supporting_ccis | length == 0) | .cis_id' "$V8_FILE" | wc -l | xargs echo "Count:"
echo

# Example 7: Export as CSV for spreadsheet import
echo "=== Example 7: Export to CSV ==="
jq -r '.mappings[] | [.cis_id, .cis_title, .primary_cci.cci, .nist_control, .primary_cci.confidence] | @csv' "$V8_FILE" | head -5
echo

# Example 8: Compare v7 vs v8 for a specific control
echo "=== Example 8: Compare v7 vs v8 for CIS 1.1 ==="
echo "v7:"
jq '.mappings[] | select(.cis_id == "1.1") | {cci: .primary_cci.cci, nist: .nist_control}' "$MAPPING_DIR/cis-cci-mapping-v7.json"
echo "v8:"
jq '.mappings[] | select(.cis_id == "1.1") | {cci: .primary_cci.cci, nist: .nist_control}' "$V8_FILE"
echo

# Example 9: Get statistics
echo "=== Example 9: Dataset statistics ==="
jq '{version: .cis_controls_version, total: .entry_count, generated: .generated_at}' "$V8_FILE"
