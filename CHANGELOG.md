# Changelog

All notable changes to the Pandoc ADF Writer will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-10-28

### Added
- Complete Lua-based custom writer implementation
- Support for all core Markdown elements:
  - Headings (H1-H6)
  - Text styling (bold, italic, strikethrough, inline code)
  - Lists (ordered and unordered with nesting)
  - Code blocks with language specification
  - Tables with headers and cells
  - Links
  - Blockquotes
  - Horizontal rules
- Text node consolidation: consecutive text nodes with identical marks are merged
- `order` attribute for `orderedList` nodes to specify starting number
- Semantic JSON key ordering following ADF conventions
- Comprehensive test suite with 8 test files
- Test runner script (`tests/run-tests.sh`)
- Reference materials directory documenting the user-provided test case
- Detailed implementation documentation (README, USAGE, IMPLEMENTATION)
- Custom JSON encoder with proper formatting
- Element mapping from Pandoc AST to ADF nodes
- Mark accumulation system for text styling

### Implementation
- 12 KB, ~360 lines of Lua code
- No external dependencies
- Works with Pandoc 2.17.2+
- Processes Pandoc AST to generate valid ADF JSON

### Implementation References
- User-provided reference test case ([`reference/`](reference/))
  - Primary validation reference ensuring format correctness
  - Defined text consolidation, order attribute, and key ordering requirements
- Official ADF specification from Atlassian
- Pandoc custom writer API documentation

### Validation
- Output exactly matches user-provided expected output
- All 8 test files pass successfully
- Verified against official ADF schema
- Compliant with ADF v1 specification

## Roadmap

### Future Enhancements (Potential)
- Image support (ADF `media` and `mediaInline` nodes)
- ADF-specific extensions (panels, expands, status lozenges)
- Metadata extraction for ADF properties
- Schema validation integration
- Reverse converter (ADF → Markdown)
- Support for mentions and emojis
- Table column width specifications
- Cell merging for complex tables

---

## Version History

- **1.0.0** - Initial release with complete functionality

[1.0.0]: https://github.com/youruser/pandoc-adf-writer/releases/tag/v1.0.0
