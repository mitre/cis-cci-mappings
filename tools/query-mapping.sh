#!/bin/bash
#
# Query CIS-CCI mappings from the command line
#
# Usage:
#   ./query-mapping.sh cci 5.4          # Get CCI for CIS 5.4
#   ./query-mapping.sh nist AC-2        # Find all CIS Controls mapping to AC-2
#   ./query-mapping.sh family AC        # Find all CIS Controls in AC family
#   ./query-mapping.sh stats v8         # Show statistics

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MAPPING_DIR="$SCRIPT_DIR/../mappings"

# Default to v8
VERSION="${2:-v8}"
MAPPING_FILE="$MAPPING_DIR/cis-cci-mapping-$VERSION.json"

if [ ! -f "$MAPPING_FILE" ]; then
    echo "Error: Mapping file not found: $MAPPING_FILE"
    echo "Available versions: v7, v8, v8.1"
    exit 1
fi

case "$1" in
    cci)
        # Get CCI for a CIS Control ID
        if [ -z "$2" ]; then
            echo "Usage: $0 cci <cis-id> [version]"
            echo "Example: $0 cci 5.4 v8"
            exit 1
        fi
        CIS_ID="$2"
        VERSION="${3:-v8}"
        MAPPING_FILE="$MAPPING_DIR/cis-cci-mapping-$VERSION.json"

        jq -r ".mappings[] | select(.cis_id == \"$CIS_ID\") | \"CIS $CIS_ID: \(.cis_title)\n  Primary CCI: \(.primary_cci.cci) → \(.nist_control)\n  Confidence: \(.primary_cci.confidence)\n  Reasoning: \(.primary_cci.reasoning)\"" "$MAPPING_FILE"
        ;;

    nist)
        # Find all CIS Controls mapping to a NIST control
        if [ -z "$2" ]; then
            echo "Usage: $0 nist <nist-control> [version]"
            echo "Example: $0 nist AC-2 v8"
            exit 1
        fi
        NIST="$2"
        VERSION="${3:-v8}"
        MAPPING_FILE="$MAPPING_DIR/cis-cci-mapping-$VERSION.json"

        echo "CIS Controls mapping to $NIST:"
        jq -r ".mappings[] | select(.nist_control | startswith(\"$NIST\")) | \"  \(.cis_id): \(.primary_cci.cci) → \(.nist_control)\"" "$MAPPING_FILE"
        ;;

    family)
        # Find all controls in a NIST family (e.g., AC, AU, CM)
        if [ -z "$2" ]; then
            echo "Usage: $0 family <family-code> [version]"
            echo "Example: $0 family AC v8"
            exit 1
        fi
        FAMILY="$2"
        VERSION="${3:-v8}"
        MAPPING_FILE="$MAPPING_DIR/cis-cci-mapping-$VERSION.json"

        COUNT=$(jq -r ".mappings[] | select(.nist_control | startswith(\"$FAMILY-\")) | .cis_id" "$MAPPING_FILE" | wc -l | tr -d ' ')
        echo "CIS Controls mapping to $FAMILY family ($COUNT controls):"
        jq -r ".mappings[] | select(.nist_control | startswith(\"$FAMILY-\")) | \"  \(.cis_id): \(.primary_cci.cci) → \(.nist_control) (conf: \(.primary_cci.confidence))\"" "$MAPPING_FILE"
        ;;

    stats)
        # Show statistics
        VERSION="${2:-v8}"
        MAPPING_FILE="$MAPPING_DIR/cis-cci-mapping-$VERSION.json"

        echo "CIS Controls $VERSION Mapping Statistics"
        echo "========================================"
        jq -r '"Version: \(.cis_controls_version)\nGenerated: \(.generated_at)\nTotal entries: \(.entry_count)\nSource: \(.source)"' "$MAPPING_FILE"

        echo -e "\nTop 10 NIST families:"
        jq -r '.mappings[] | .nist_control | split("-")[0]' "$MAPPING_FILE" | sort | uniq -c | sort -rn | head -10 | awk '{printf "  %s: %d\n", $2, $1}'

        echo -e "\nConfidence distribution:"
        jq -r '.mappings[] | select(.primary_cci) | .primary_cci.confidence' "$MAPPING_FILE" | \
        awk '{
            if ($1 >= 0.95) high++
            else if ($1 >= 0.90) med_high++
            else if ($1 >= 0.80) med++
            else low++
            total++
            sum += $1
        }
        END {
            printf "  Average: %.3f\n", sum/total
            printf "  ≥0.95: %d (%.1f%%)\n", high, high/total*100
            printf "  0.90-0.94: %d (%.1f%%)\n", med_high, med_high/total*100
            printf "  0.80-0.89: %d (%.1f%%)\n", med, med/total*100
            printf "  <0.80: %d (%.1f%%)\n", low, low/total*100
        }'
        ;;

    *)
        echo "Usage: $0 <command> <args>"
        echo ""
        echo "Commands:"
        echo "  cci <cis-id> [version]       Get CCI/NIST for a CIS Control"
        echo "  nist <control> [version]     Find CIS Controls for a NIST control"
        echo "  family <code> [version]      Find all controls in NIST family"
        echo "  stats [version]              Show dataset statistics"
        echo ""
        echo "Versions: v7, v8, v8.1 (default: v8)"
        echo ""
        echo "Examples:"
        echo "  $0 cci 5.4"
        echo "  $0 nist AC-2 v8"
        echo "  $0 family SI v7"
        echo "  $0 stats v8"
        exit 1
        ;;
esac
