# Mapping Methodology

This document describes how CIS Controls safeguards were mapped to DISA CCI and NIST SP 800-53 Rev 5 controls.

## Overview

The mapping process combined:
1. Semantic analysis of CIS safeguard requirements
2. NIST control matching based on control statements
3. Authoritative CCI lookup via DISA's CCI database
4. Expert review for edge cases
5. Independent validation by multiple verification agents

## Mapping Process

### Step 1: Semantic Analysis

For each CIS Controls safeguard:
1. Read the safeguard title and description
2. Identify the core security objective (e.g., asset inventory, access control, monitoring)
3. Determine the primary security function (identify, protect, detect, respond, recover)

### Step 2: NIST Control Selection

Match the CIS safeguard to the most appropriate NIST SP 800-53 Rev 5 control:

**Selection criteria:**
- Control statement alignment with safeguard objective
- Supplemental guidance relevance
- Assessment procedures applicability
- Related controls consideration

**Preference order:**
1. Base control if it covers the requirement directly
2. Control enhancement if specificity needed
3. Most foundational control if multiple options exist

### Step 3: CCI Lookup

Once the NIST control is identified:

1. Query cyber.trackr.live API: `GET /api/rmf/5/{CONTROL}`
2. Review all CCIs for that control
3. Select the **primary CCI** — typically the first assessment procedure (`.1` suffix)
4. Identify 1-3 **supporting CCIs** if additional assessment procedures apply

**API verification:**
```bash
# Get all CCIs for a NIST control
curl -s 'https://cyber.trackr.live/api/rmf/5/AC-2' | jq

# Verify a specific CCI
curl -s 'https://cyber.trackr.live/api/cci/CCI-000015' | jq
```

### Step 4: Confidence Scoring

Assign a confidence score (0.0-1.0) based on semantic alignment:

| Score Range | Criteria |
|-------------|----------|
| 0.95-1.00 | CCI definition directly matches safeguard requirement (near-exact match) |
| 0.90-0.94 | Strong semantic match with minor interpretation needed |
| 0.80-0.89 | Good coverage with some conceptual gaps or indirect mapping |
| <0.80 | Insufficient coverage (excluded from dataset) |

**Minimum threshold:** 0.80 for inclusion in the dataset.

### Step 5: Documentation

For each mapping, document:
- **Reasoning:** Why this CCI maps to this safeguard (1-2 sentences, reference assessment procedure)
- **Coverage assessment:** How well the CCI/NIST control covers the safeguard (1-2 sentences)
- **Mapping status:** OFFICIAL (API-derived) or MANUAL (expert-assigned)

### Step 6: Validation

Independent validation via:
1. Schema compliance check (JSON Schema validation)
2. CCI API verification (random sampling, 10-20% of entries)
3. Cross-version consistency check
4. Peer review by additional validation agents

## Special Cases

### Edge Case 1: No Direct CCI Mapping

When no CCI directly covers a safeguard:
- Identify the closest semantic match
- Use a confidence score 0.80-0.85 to indicate indirect mapping
- Document the gap in coverage_assessment
- Mark as MANUAL if expert judgment required

**Example:** OCI-specific controls with no CIS v8 mapping.

### Edge Case 2: Multiple Equally Valid CCIs

When multiple CCIs could be primary:
- Select the **first assessment procedure** (foundational requirement)
- Include alternatives as supporting CCIs
- Document the selection rationale

### Edge Case 3: Explicitly Not Mapped

CIS Controls may include sentinel values (e.g., "0.0 - Explicitly Not Mapped"):
- Set primary_cci to null
- Set nist_control to "N/A"
- Set mapping_status to "NOT_MAPPED"
- Document in coverage_assessment

## Data Sources

### CIS Controls
- **v7.1:** https://www.cisecurity.org/controls/v7-1
- **v8:** https://www.cisecurity.org/controls/v8
- **v8.1:** https://www.cisecurity.org/controls/v8-1

### DISA CCI
- **Official:** https://public.cyber.mil/stigs/cci/
- **API:** https://cyber.trackr.live/api/cci

### NIST SP 800-53 Rev 5
- **Official:** https://csrc.nist.gov/publications/detail/sp/800-53/rev-5/final
- **API:** https://cyber.trackr.live/api/rmf/5/{CONTROL}

## Quality Assurance

### Validation Criteria

All mappings must meet:
- ✅ CCI exists in DISA CCI database (API verified)
- ✅ NIST control matches CCI's `rmf` field
- ✅ Confidence score ≥ 0.80
- ✅ Reasoning explains the mapping
- ✅ Coverage assessment provided
- ✅ Schema compliant

### Independent Review

Each mapping version underwent:
1. **Creation validation:** CCIs verified during mapping creation
2. **Independent validation:** Separate agents re-verified via API
3. **Cross-validation:** Multiple agents compared results
4. **Sample verification:** 10-20% of entries API-verified

**Result:** 100% of sampled entries passed API verification.

## Version-Specific Notes

### v7 → v8 Remapping

CIS Controls v8 represents a significant framework evolution. The mapping reflects this:

- **124 safeguards** exist in both v7 and v8
- **ALL 124 have different CCI mappings** (100% remapping)
- v8 uses **161 new CCIs** not found in v7
- v8 mappings are **more precise** (avg confidence: 0.930 vs 0.913)

**Key shift:** v8 emphasizes process distinctions (e.g., active discovery vs passive monitoring) rather than grouping related activities under one control.

### v8.1 Stability

CIS Controls v8.1 (June 2024) uses the **same safeguard IDs as v8** with refined asset class taxonomy.

- v8 and v8.1 mappings are **identical**
- Only CIS framework taxonomy changed, not security controls
- Use either v8 or v8.1 — mappings are interchangeable

## Mapping Evolution

### Updates and Corrections

When mappings are corrected or improved:
1. Update the mapping file
2. Increment version in CHANGELOG.md
3. Document the change reason
4. Re-run validation
5. Tag a new release

### Adding New CIS Controls Versions

When CIS releases a new version:
1. Analyze safeguard changes from previous version
2. Determine if full remapping needed or incremental updates
3. Apply same methodology (semantic analysis → NIST → CCI → validation)
4. Generate validation report
5. Update cross-version analysis

## Reproducibility

All mappings can be independently verified:
- CCI IDs → cyber.trackr.live API
- NIST controls → NIST SP 800-53 Rev 5
- Validation scripts → `tools/validate-mapping.py`

The methodology is documented to enable community contributions and peer review.

---

For questions about the methodology, open an issue or contact the maintainers.
