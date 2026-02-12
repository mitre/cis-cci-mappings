# Contributing to CIS-CCI Mappings

Thank you for your interest in improving the CIS Controls to CCI/NIST mappings!

## How to Contribute

### Reporting Issues

Found a mapping that looks incorrect? [Open an issue](https://github.com/mitre/cis-cci-mappings/issues/new) with:

**Required information:**
- CIS Controls version (v7, v8, or v8.1)
- CIS safeguard ID (e.g., "5.4")
- Current CCI/NIST mapping in the dataset
- Why you believe it's incorrect
- Proposed correction with reasoning

**Helpful additions:**
- Link to CCI verification: `https://cyber.trackr.live/api/cci/CCI-XXXXXX`
- NIST SP 800-53 control text
- CIS Controls safeguard description

### Proposing Mapping Updates

Submit a pull request with:

1. **Updated mapping file** (e.g., `mappings/cis-cci-mapping-v8.json`)
2. **Validation proof:**
   - CCI API verification showing the CCI exists
   - NIST control match confirmation
   - Reasoning for the change
3. **Confidence score** justification
4. **Update CHANGELOG.md** with your change

### Adding Supporting CCIs

If you find additional CCIs that provide coverage for a safeguard:

1. Verify the CCI via API: `https://cyber.trackr.live/api/cci/CCI-XXXXXX`
2. Add to `supporting_ccis` array with confidence and reasoning
3. Explain how it complements the primary CCI
4. Submit PR with validation proof

### Adding New CIS Controls Versions

When new CIS Controls versions are released:

1. Create new mapping file: `mappings/cis-cci-mapping-vX.json`
2. Follow the schema in `mappings/cis-cci-mapping.schema.json`
3. Ensure all confidence scores ≥ 0.80
4. Run validation: `python3 tools/validate-mapping.py vX`
5. Generate validation report in `docs/validation/`
6. Update README.md and CHANGELOG.md
7. Submit PR

## Mapping Guidelines

### Confidence Score Thresholds

| Score | Criteria |
|-------|----------|
| 0.95-1.00 | CCI definition directly matches safeguard requirement |
| 0.90-0.94 | Strong semantic match with minor interpretation |
| 0.80-0.89 | Good coverage with some conceptual gaps |
| <0.80 | Do not include (insufficient coverage) |

### Primary CCI Selection

**Use the first assessment procedure** (e.g., `.1` suffix in `ap_acronym`):
- CM-8.1 (CCI-000389) — first assessment procedure for CM-8
- SI-4.2 (CCI-002641) — first assessment procedure for SI-4

**Why?** The first assessment procedure typically represents the foundational requirement.

### Reasoning Field

Provide clear, concise reasoning (1-2 sentences):
- Reference the NIST control assessment procedure (e.g., "AC-6.1 requires...")
- Explain how the CCI maps to the CIS safeguard
- Note any semantic interpretation needed

**Good example:**
> "CM-8.1 requires developing an inventory of system components that accurately reflects the current system. Maintaining asset inventory is the core requirement of this CIS safeguard."

**Bad example:**
> "This CCI matches the control."

### Supporting CCIs

Include 1-3 supporting CCIs when:
- Multiple NIST assessment procedures apply
- Related controls provide additional coverage
- Enhancements add specificity to the base control

**Do not include:**
- Supporting CCIs that duplicate the primary CCI's coverage
- Tangentially related controls
- More than 3 supporting CCIs (reduces clarity)

## Code of Conduct

- Be respectful and professional
- Focus on technical accuracy
- Provide evidence for claims
- Accept feedback graciously
- Credit sources appropriately

## Review Process

1. Submit PR with changes
2. Automated validation runs (schema check, format check)
3. Maintainer reviews mapping accuracy
4. CCI API verification performed
5. Approval and merge
6. Release tagged (if significant changes)

## Questions?

For questions about contributing, open an issue or contact the maintainers.

---

Thank you for helping improve compliance automation for the security community!
