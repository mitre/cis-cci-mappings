# Security Policy

## Reporting Security Issues

The MITRE SAF team takes security seriously. If you discover a security vulnerability in the CIS-CCI Mappings dataset or tooling, please report it responsibly.

### Contact Information

- **Email**: [saf-security@mitre.org](mailto:saf-security@mitre.org)
- **GitHub**: Use the [Security tab](https://github.com/mitre/cis-cci-mappings/security) to report vulnerabilities privately

### What to Include

When reporting security issues, please provide:

1. **Description** of the vulnerability
2. **Steps to reproduce** the issue
3. **Potential impact** assessment
4. **Suggested fix** (if you have one)
5. **Version affected** (check mapping file version or git tag)

### Response Timeline

- **Acknowledgment**: Within 48 hours
- **Initial Assessment**: Within 7 days
- **Fix Timeline**: Varies by severity

## Security Best Practices

### For Users

- **Keep Updated**: Use the latest release from GitHub (check tags)
- **Validate Mappings**: Verify CCIs via API before production use
- **Review Confidence Scores**: Low confidence (<0.80) requires additional review
- **Understand Limitations**: These are best-effort mappings, not official guidance

### For Contributors

- **Validate via API**: Always verify CCIs via cyber.trackr.live API
- **Schema Compliance**: Validate changes against JSON schema
- **Data Integrity**: Never commit auto-generated or unverified mappings
- **Test Changes**: Run validation tools before submitting PRs

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | ✅ Yes    |

## Data Integrity

The mapping dataset ensures data integrity through:

```bash
# Validate mapping files against schema
python3 tools/validate-mapping.py all

# Verify CCIs via API
python3 tools/validate-mapping.py v8 --sample-size 20
```

## Known Security Considerations

### Data Source Integrity
- All CCI data verified against DISA's official CCI database via cyber.trackr.live API
- Mappings include confidence scores to indicate certainty
- Independent validation performed by multiple verification agents
- All mapping decisions documented with reasoning

### JSON Schema Validation
- All mapping files validated against `mappings/cis-cci-mapping.schema.json`
- Schema prevents invalid data structures
- Required fields enforced for all entries

### No Executable Code in Mappings
- Mapping files contain only JSON data (no code execution)
- Tools are provided separately in `tools/` directory
- Users can review JSON files without security concerns
