# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-12

### Added
- Initial release of CIS Controls to CCI/NIST mappings
- CIS Controls v7.1 mappings (172 entries: 171 safeguards + 1 sentinel)
- CIS Controls v8 mappings (150 entries, 100% coverage)
- CIS Controls v8.1 mappings (150 entries, 100% coverage)
- JSON Schema for validation (`cis-cci-mapping.schema.json`)
- Comprehensive validation reports for all three versions
- Cross-version analysis documentation
- Usage examples (Ruby, Python, jq)
- Validation and query tools
- Complete documentation (README, METHODOLOGY, CONTRIBUTING, USAGE)

### Validation
- 472 total CIS safeguard → CCI/NIST mappings
- All confidence scores ≥ 0.80 (avg: 0.913-0.930)
- 100% CCI API verification across sampled entries
- Independent validation by multiple verification agents
- Zero unmapped gaps (except intentional 0.0 sentinel in v7)

### Data Quality
- v7: 171/171 mapped (100%), avg confidence 0.913
- v8: 150/150 mapped (100%), avg confidence 0.930
- v8.1: 150/150 mapped (100%), avg confidence 0.930

[1.0.0]: https://github.com/mitre/cis-cci-mappings/releases/tag/v1.0.0
