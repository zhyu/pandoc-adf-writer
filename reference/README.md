# Reference Implementation Materials

This directory contains the reference materials that were used to validate and refine the ADF writer implementation.

## Files

### `test-case.md`
A comprehensive Markdown test case provided by the user that covers the core ADF elements:
- Headings (H1, H2)
- Text styling (bold, italic)
- Lists (bullet lists with nesting, ordered lists)
- Blockquotes
- Code blocks with language specification

This test case served as the **primary validation reference** for ensuring the writer produces correct ADF output.

### `expected-output.json`
The expected ADF JSON output corresponding to `test-case.md`, also provided by the user.

This file defined the **exact format requirements** including:
- Text node consolidation (consecutive text merged into single nodes)
- OrderedList `order` attribute
- JSON key ordering (`version`, `type`, `attrs`, `content`, `text`, `marks`)

## Implementation References

The ADF writer implementation (`adf-writer.lua`) was developed by referencing:

1. **This user-provided test case and expected output** (primary reference)
   - Validated the correct ADF structure
   - Defined formatting requirements
   - Guided optimization decisions

2. **Official ADF Documentation**
   - [ADF Structure Documentation](https://developer.atlassian.com/cloud/jira/platform/apis/document/structure/)
   - [ADF JSON Schema](http://go.atlassian.com/adf-json-schema)
   - [Document Builder Playground](https://developer.atlassian.com/cloud/jira/platform/apis/document/playground/)

3. **Pandoc Custom Writer Documentation**
   - [Custom Writers Guide](https://pandoc.org/custom-writers.html)
   - Pandoc Lua Filters documentation

## Validation

The implementation was validated by ensuring the output for `test-case.md` exactly matches `expected-output.json`:

```bash
pandoc --to=../adf-writer.lua test-case.md -o output.json
diff -u expected-output.json output.json
# No differences - exact match ✓
```

This validation ensures the writer meets both the ADF specification and practical usage requirements.
