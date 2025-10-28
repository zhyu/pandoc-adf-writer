# Pandoc ADF Writer

A custom Pandoc writer that converts documents to Atlassian Document Format (ADF), the format used by modern cloud-based Atlassian products such as Jira and Confluence Wiki.

## Overview

This writer converts Markdown (and other Pandoc-supported formats) to valid ADF JSON that can be used directly with Jira and Confluence Cloud APIs.

## Implementation References

This implementation was developed by referencing:

1. **User-Provided Reference Test Case** (see [`reference/`](reference/))
   - A comprehensive test case with expected ADF output
   - Defined exact format requirements including text consolidation, list attributes, and key ordering
   - Primary validation reference for correctness

2. **Official Atlassian ADF Documentation**
   - [ADF Structure Documentation](https://developer.atlassian.com/cloud/jira/platform/apis/document/structure/)
   - [ADF JSON Schema](http://go.atlassian.com/adf-json-schema)
   - [Document Builder Playground](https://developer.atlassian.com/cloud/jira/platform/apis/document/playground/)

3. **Pandoc Custom Writer Documentation**
   - [Custom Writers Guide](https://pandoc.org/custom-writers.html)
   - Pandoc Lua Filters documentation

The implementation has been validated to exactly match the reference test case output while conforming to the ADF specification.

## Features

### Comprehensive Markdown Support

- **Headings** (H1-H6) → `heading` nodes with level attributes
- **Text Styling**:
  - Bold (`**text**`) → `strong` mark
  - Italic (`*text*`) → `em` mark
  - Strikethrough (`~~text~~`) → `strike` mark
  - Inline code (`` `code` ``) → `code` mark
- **Lists**:
  - Ordered lists → `orderedList` with `order` attribute
  - Unordered lists → `bulletList`
  - Full nesting support
- **Code Blocks** → `codeBlock` with language specification preserved
- **Tables** → `table` with `tableHeader` and `tableCell` nodes
- **Links** → `link` mark with href attribute
- **Blockquotes** → `blockquote` with nested content support
- **Horizontal Rules** → `rule` nodes

### Optimizations

- **Text Node Consolidation**: Consecutive text with identical marks is merged into single nodes for efficiency
- **Proper Attributes**: Includes all required ADF attributes (e.g., `order` for ordered lists)
- **Semantic Key Ordering**: JSON keys follow ADF conventions (`version`, `type`, `attrs`, `content`, `text`, `marks`)

## Installation

No installation required! The writer is a single Lua file that works with your existing Pandoc installation.

**Requirements:**
- Pandoc 2.17.2 or later (with Lua support built-in)

## Usage

### Basic Usage

```bash
pandoc --to=adf-writer.lua input.md -o output.json
```

### Examples

```bash
# Convert Markdown to ADF
pandoc --to=adf-writer.lua README.md -o readme.adf

# Convert from HTML
pandoc --to=adf-writer.lua page.html -o page.adf

# Convert from Word
pandoc --to=adf-writer.lua document.docx -o document.adf

# Convert from reStructuredText
pandoc --to=adf-writer.lua docs.rst -o docs.adf
```

### Using with Jira/Confluence APIs

```bash
# Convert your markdown
pandoc --to=adf-writer.lua issue-description.md -o description.json

# Use with Jira API (example)
curl -X POST \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d @description.json \
  https://your-domain.atlassian.net/rest/api/3/issue
```

## Output Format

The writer generates valid ADF JSON:

```json
{
  "version": 1,
  "type": "doc",
  "content": [
    {
      "type": "heading",
      "attrs": {
        "level": 1
      },
      "content": [
        {
          "type": "text",
          "text": "Hello World"
        }
      ]
    },
    {
      "type": "paragraph",
      "content": [
        {
          "type": "text",
          "text": "This is a paragraph with "
        },
        {
          "type": "text",
          "text": "bold",
          "marks": [
            {
              "type": "strong"
            }
          ]
        },
        {
          "type": "text",
          "text": " text."
        }
      ]
    }
  ]
}
```

## Testing

Run the test suite to verify the writer works correctly:

```bash
cd tests
./run-tests.sh
```

All tests should pass:

```
================================
Pandoc ADF Writer - Test Suite
================================

Found 8 test files

Testing code-blocks... ✓ PASS
Testing comprehensive... ✓ PASS
Testing headings... ✓ PASS
Testing links-quotes... ✓ PASS
Testing lists... ✓ PASS
Testing simple... ✓ PASS
Testing tables... ✓ PASS
Testing text-styling... ✓ PASS

================================
Results: 8 passed, 0 failed
================================
```

### Reference Validation

The implementation is validated against the reference test case:

```bash
cd reference
pandoc --to=../adf-writer.lua test-case.md -o output.json
diff -u expected-output.json output.json
# No differences - exact match ✓
```

## Project Structure

```
pandoc-adf-writer/
├── adf-writer.lua           # Main writer implementation
├── README.md                # This file
├── CHANGELOG.md             # Version history
├── reference/               # Reference materials
│   ├── README.md           # About the reference test case
│   ├── test-case.md        # User-provided test case
│   └── expected-output.json # Expected ADF output
├── tests/                   # Test suite
│   ├── run-tests.sh        # Test runner script
│   ├── *.md                # Test input files
│   └── *.json              # Expected test outputs
└── docs/                    # Additional documentation
    ├── USAGE.md            # Detailed usage examples
    └── IMPLEMENTATION.md   # Implementation details
```

## Documentation

- **[Usage Guide](docs/USAGE.md)** - Detailed usage examples and common patterns
- **[Implementation Details](docs/IMPLEMENTATION.md)** - Technical architecture and design decisions
- **[Reference Materials](reference/README.md)** - About the reference test case used for validation
- **[Changelog](CHANGELOG.md)** - Version history and changes

## Element Mapping

| Markdown | ADF Node Type | Notes |
|----------|---------------|-------|
| `# Heading` | `heading` | Levels 1-6 supported via `attrs.level` |
| `**bold**` | Mark: `strong` | Applied to text nodes |
| `*italic*` | Mark: `em` | Applied to text nodes |
| `~~strike~~` | Mark: `strike` | Applied to text nodes |
| `` `code` `` | Mark: `code` | Applied to text nodes |
| `[link](url)` | Mark: `link` | With `attrs.href` |
| Bullet list | `bulletList` | Contains `listItem` nodes |
| Numbered list | `orderedList` | With `attrs.order`, contains `listItem` |
| Code block | `codeBlock` | Language preserved in `attrs.language` |
| Table | `table` | With `tableRow`, `tableHeader`, `tableCell` |
| Blockquote | `blockquote` | Nested content supported |
| `---` | `rule` | Horizontal rule |

## Compatibility

- **ADF Version**: 1
- **Compatible with**:
  - Jira Cloud API
  - Confluence Cloud API
  - All Atlassian Cloud products supporting ADF

## License

This is a custom writer implementation for document conversion purposes.

## Contributing

The implementation follows these principles:
- Exact compliance with ADF specification
- Validation against reference test cases
- Clean, readable Lua code
- Comprehensive test coverage

For bugs or feature requests, please provide:
1. Input Markdown sample
2. Expected ADF output
3. Actual output from the writer
4. Pandoc version information

## Acknowledgments

- Implementation validated against user-provided reference test case (see [`reference/`](reference/))
- Based on official ADF specification from Atlassian
- Built using Pandoc's custom writer API
