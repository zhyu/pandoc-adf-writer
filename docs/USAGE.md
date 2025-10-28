# Usage Guide

Comprehensive examples and common patterns for using the Pandoc ADF Writer.

## Quick Start

### Basic Conversion

```bash
pandoc --to=adf-writer.lua input.md -o output.json
```

The output JSON is valid ADF that can be used with Atlassian APIs.

### Verification

You can verify the output matches the reference implementation:

```bash
# Compare with reference test case
pandoc --to=adf-writer.lua reference/test-case.md -o output.json
diff -u reference/expected-output.json output.json
```

## Common Use Cases

### 1. Creating Jira Issue Descriptions

```bash
# Write your issue description in Markdown
cat > issue.md << 'EOF'
# Bug Report

## Problem
The login button is not working on mobile devices.

## Steps to Reproduce
1. Open app on mobile
2. Navigate to login page
3. Tap login button

## Expected Behavior
User should be logged in.

## Actual Behavior
Nothing happens when button is tapped.
EOF

# Convert to ADF
pandoc --to=adf-writer.lua issue.md -o issue-description.json

# Use with Jira API
curl -X POST \
  https://your-domain.atlassian.net/rest/api/3/issue \
  -H "Authorization: Bearer $JIRA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "fields": {
      "project": {"key": "PROJ"},
      "summary": "Login button not working on mobile",
      "description": '"$(cat issue-description.json)"',
      "issuetype": {"name": "Bug"}
    }
  }'
```

### 2. Converting Documentation to Confluence

```bash
# Convert your documentation
pandoc --to=adf-writer.lua docs/api-guide.md -o api-guide.adf

# Create/update Confluence page
curl -X POST \
  https://your-domain.atlassian.net/wiki/rest/api/content \
  -H "Authorization: Bearer $CONFLUENCE_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "page",
    "title": "API Guide",
    "space": {"key": "DOCS"},
    "body": {
      "atlas_doc_format": {
        "value": '"$(cat api-guide.adf | jq -c .)"',
        "representation": "atlas_doc_format"
      }
    }
  }'
```

### 3. Batch Converting Multiple Files

```bash
# Convert all Markdown files in a directory
for file in docs/*.md; do
  output="${file%.md}.adf"
  echo "Converting $file -> $output"
  pandoc --to=adf-writer.lua "$file" -o "$output"
done
```

### 4. Converting from Other Formats

The writer works with any Pandoc-supported input format:

```bash
# From HTML
pandoc --to=adf-writer.lua page.html -o page.adf

# From Microsoft Word
pandoc --to=adf-writer.lua document.docx -o document.adf

# From LaTeX
pandoc --to=adf-writer.lua paper.tex -o paper.adf

# From reStructuredText
pandoc --to=adf-writer.lua guide.rst -o guide.adf

# From Org Mode
pandoc --to=adf-writer.lua notes.org -o notes.adf

# From Jupyter Notebook
pandoc --to=adf-writer.lua analysis.ipynb -o analysis.adf
```

### 5. Pipeline Integration

```bash
# As part of a CI/CD pipeline
#!/bin/bash
set -e

# Convert release notes
pandoc --to=adf-writer.lua CHANGELOG.md -o changelog.adf

# Post to Confluence
confluence-cli \
  --action storePage \
  --space "RELEASE" \
  --title "v$VERSION Release Notes" \
  --file changelog.adf

# Create Jira release ticket
jira-cli create \
  --project "PROJ" \
  --type "Release" \
  --summary "Release v$VERSION" \
  --description-file changelog.adf
```

## Advanced Patterns

### Using with Pandoc Filters

You can combine the writer with Pandoc filters for additional processing:

```bash
# Apply a filter before converting to ADF
pandoc input.md \
  --lua-filter my-filter.lua \
  --to=adf-writer.lua \
  -o output.json
```

### Custom Preprocessing

```bash
# Preprocess Markdown before conversion
cat input.md \
  | sed 's/TODO:/⚠️ TODO:/g' \
  | pandoc --to=adf-writer.lua -o output.json
```

### Combining with jq for API Payloads

```bash
# Generate complete API payload
pandoc --to=adf-writer.lua description.md | \
  jq '{
    fields: {
      project: {key: "PROJ"},
      summary: "New Feature",
      description: .,
      issuetype: {name: "Story"}
    }
  }' > create-issue.json

curl -X POST \
  https://your-domain.atlassian.net/rest/api/3/issue \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d @create-issue.json
```

## Markdown Best Practices

### Supported Elements

For best results, use these Markdown elements:

```markdown
# Heading 1
## Heading 2
### Heading 3

**Bold text**
*Italic text*
~~Strikethrough~~
`inline code`

- Bullet list item 1
- Bullet list item 2
  - Nested item

1. Ordered item 1
2. Ordered item 2

[Link text](https://example.com)

> Blockquote

\```javascript
const code = "block";
\```

| Header 1 | Header 2 |
|----------|----------|
| Cell 1   | Cell 2   |
```

### Unsupported Elements

These Markdown elements won't convert to ADF (no equivalent):

- Images (no media node support yet)
- Footnotes
- Definition lists
- Raw HTML (will be ignored)

## Troubleshooting

### Empty Output

If you get an empty or invalid JSON file:

```bash
# Check Pandoc is recognizing the file format
pandoc --list-input-formats

# Try specifying the input format explicitly
pandoc --from=markdown --to=adf-writer.lua input.md -o output.json
```

### Validation Errors

Validate your ADF output:

```bash
# Pretty-print to check structure
cat output.json | jq '.'

# Validate against reference
diff -u <(jq -S . reference/expected-output.json) \
        <(jq -S . output.json)
```

### Character Encoding

Ensure UTF-8 encoding:

```bash
# Convert file to UTF-8
iconv -f ISO-8859-1 -t UTF-8 input.md | \
  pandoc --to=adf-writer.lua -o output.json
```

## Testing Your Output

### Manual Testing

Use the ADF Document Builder to test output:

1. Go to: https://developer.atlassian.com/cloud/jira/platform/apis/document/playground/
2. Paste your generated JSON
3. Verify the rendered output

### Automated Testing

```bash
# Run the test suite
cd tests
./run-tests.sh

# Add your own tests
echo "# My Test" > tests/my-test.md
pandoc --to=../adf-writer.lua tests/my-test.md -o tests/my-test.json
```

### Reference Validation

Always validate against the reference test case:

```bash
cd reference
pandoc --to=../adf-writer.lua test-case.md -o output.json
diff -u expected-output.json output.json
# Should show no differences
```

## Performance Tips

### Large Documents

For very large documents:

```bash
# Process in chunks
split -l 1000 large-doc.md chunk_

for chunk in chunk_*; do
  pandoc --to=adf-writer.lua "$chunk" -o "${chunk}.adf"
done

# Combine JSON arrays manually or via jq
```

### Batch Processing

For better performance when converting many files:

```bash
# Parallel processing
find docs/ -name '*.md' | \
  parallel pandoc --to=adf-writer.lua {} -o {.}.adf
```

## Integration Examples

### GitHub Actions

```yaml
name: Convert to ADF

on: [push]

jobs:
  convert:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Install Pandoc
        run: |
          wget https://github.com/jgm/pandoc/releases/download/3.1/pandoc-3.1-linux-amd64.tar.gz
          tar xvzf pandoc-3.1-linux-amd64.tar.gz --strip-components 1 -C /usr/local

      - name: Convert to ADF
        run: |
          pandoc --to=adf-writer.lua README.md -o README.adf

      - name: Upload artifact
        uses: actions/upload-artifact@v2
        with:
          name: adf-output
          path: "*.adf"
```

### GitLab CI

```yaml
convert-adf:
  image: pandoc/core:latest
  script:
    - pandoc --to=adf-writer.lua docs/*.md -o documentation.adf
  artifacts:
    paths:
      - "*.adf"
```

## Getting Help

If you encounter issues:

1. Check the [Implementation Details](IMPLEMENTATION.md) for technical information
2. Review the [reference test case](../reference/) for examples
3. Verify your Pandoc version: `pandoc --version`
4. Run the test suite to ensure the writer works: `cd tests && ./run-tests.sh`
5. Compare your input/output with the test cases

## Additional Resources

- [Pandoc Manual](https://pandoc.org/MANUAL.html)
- [ADF Documentation](https://developer.atlassian.com/cloud/jira/platform/apis/document/structure/)
- [Jira Cloud API](https://developer.atlassian.com/cloud/jira/platform/rest/v3/)
- [Confluence Cloud API](https://developer.atlassian.com/cloud/confluence/rest/)
