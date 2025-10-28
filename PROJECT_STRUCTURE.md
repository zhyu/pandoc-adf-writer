# Project Structure

## Overview

The Pandoc ADF Writer repository is organized for clarity, maintainability, and ease of use.

```
pandoc-adf-writer/
│
├── adf-writer.lua           # Main implementation (12 KB)
│   └── Lua custom writer converting Pandoc AST to ADF JSON
│
├── README.md                # Primary documentation
│   ├── Quick start guide
│   ├── Feature overview
│   ├── Implementation references
│   ├── Usage examples
│   └── Project structure
│
├── CHANGELOG.md             # Version history
│   └── Semantic versioning with detailed changes
│
├── reference/               # Reference materials (validation basis)
│   ├── README.md           # About the reference test case
│   ├── test-case.md        # User-provided test input
│   └── expected-output.json # User-provided expected ADF output
│       └── **Primary validation reference**
│
├── tests/                   # Test suite
│   ├── run-tests.sh        # Automated test runner
│   ├── *.md                # Test input files (8 tests)
│   └── *.json              # Expected test outputs
│       ├── simple.md/json
│       ├── comprehensive.md/json
│       ├── headings.md/json
│       ├── text-styling.md/json
│       ├── lists.md/json
│       ├── code-blocks.md/json
│       ├── tables.md/json
│       └── links-quotes.md/json
│
└── docs/                    # Additional documentation
    ├── USAGE.md            # Comprehensive usage guide
    │   ├── Common use cases
    │   ├── Integration examples
    │   ├── Troubleshooting
    │   └── API integration patterns
    │
    └── IMPLEMENTATION.md   # Technical details
        ├── Architecture overview
        ├── Design decisions
        ├── Element mapping strategy
        ├── Validation approach
        └── Performance characteristics
```

## Directory Purposes

### `/` (Root)

**adf-writer.lua**
- Single-file Lua implementation
- No external dependencies
- Works with Pandoc 2.17.2+
- 12 KB, ~360 lines of code

**README.md**
- Entry point for users
- Quick start instructions
- Feature list and capabilities
- Links to detailed documentation

**CHANGELOG.md**
- Version history following Keep a Changelog
- Semantic versioning
- Implementation references for each version

### `/reference/`

**Purpose**: Documents the reference materials used for implementation validation

**Contents**:
- `test-case.md` - User-provided Markdown test case
- `expected-output.json` - User-provided expected ADF output
- `README.md` - Explains the reference materials and their role

**Significance**:
- **Primary validation reference**
- Defined exact format requirements
- Guided implementation decisions
- Used for continuous validation

**Validation**:
```bash
cd reference
pandoc --to=../adf-writer.lua test-case.md -o output.json
diff -u expected-output.json output.json
# Should show no differences
```

### `/tests/`

**Purpose**: Comprehensive test suite covering all supported elements

**Test Files**:
1. `simple.md` - Basic elements (headings, paragraphs, links)
2. `comprehensive.md` - Complex document with all features
3. `headings.md` - All heading levels (H1-H6)
4. `text-styling.md` - Bold, italic, strikethrough, code
5. `lists.md` - Nested ordered and unordered lists
6. `code-blocks.md` - Multiple programming languages
7. `tables.md` - Various table structures
8. `links-quotes.md` - Links and blockquotes

**Test Runner**:
```bash
cd tests
./run-tests.sh
# Runs all 8 tests and reports results
```

**Adding New Tests**:
```bash
echo "# My Test" > tests/my-test.md
echo "Content..." >> tests/my-test.md
cd tests
pandoc --to=../adf-writer.lua my-test.md -o my-test.json
./run-tests.sh
```

### `/docs/`

**Purpose**: Detailed documentation for users and developers

**USAGE.md**
- Comprehensive usage guide
- Common use cases (Jira, Confluence)
- Integration patterns (CI/CD, APIs)
- Troubleshooting guide
- Best practices

**IMPLEMENTATION.md**
- Technical architecture
- Design decisions and rationale
- Element mapping strategy
- Performance characteristics
- Future enhancement roadmap

## File Naming Conventions

### Test Files
- Markdown input: `<test-name>.md`
- Expected JSON output: `<test-name>.json`
- Naming describes what's being tested (e.g., `code-blocks.md`, `lists.md`)

### Documentation Files
- All caps for top-level docs: `README.md`, `CHANGELOG.md`
- PascalCase for subdirectory docs: `USAGE.md`, `IMPLEMENTATION.md`

### Reference Files
- Descriptive names: `test-case.md`, `expected-output.json`
- Makes purpose immediately clear

## Design Principles

### Clarity
- Clear separation of concerns
- Self-documenting file names
- Comprehensive README files in each directory

### Maintainability
- Single-file implementation (adf-writer.lua)
- Well-documented code
- Comprehensive test coverage
- Version history in CHANGELOG.md

### Validation
- Reference materials documented and accessible
- Automated test runner
- Validation commands in documentation

### User Experience
- Quick start in main README
- Detailed guides in `/docs/`
- Clear examples in every document
- Reference validation always accessible

## Implementation References

The implementation is based on three key references:

1. **User-Provided Reference Test Case** (`/reference/`)
   - **Primary validation reference**
   - Defined format requirements
   - Guided implementation decisions

2. **Official ADF Specification**
   - Structure documentation
   - JSON schema
   - Node types and marks

3. **Pandoc Custom Writer API**
   - Custom writers guide
   - Lua API documentation

## Validation Workflow

```bash
# 1. Validate against reference
cd reference
pandoc --to=../adf-writer.lua test-case.md -o output.json
diff -u expected-output.json output.json

# 2. Run full test suite
cd ../tests
./run-tests.sh

# 3. Add new tests as needed
echo "# New Test" > my-test.md
pandoc --to=../adf-writer.lua my-test.md -o my-test.json
```

## Documentation Hierarchy

```
User Journey:
1. README.md (overview & quick start)
   ↓
2. docs/USAGE.md (detailed usage)
   ↓
3. docs/IMPLEMENTATION.md (technical details)
   ↓
4. reference/README.md (validation basis)
   ↓
5. CHANGELOG.md (version history)
```

## Summary

The project structure is designed to be:
- **Clear**: Obvious purpose for each file/directory
- **Complete**: All necessary documentation included
- **Validated**: Reference materials and test suite
- **Maintainable**: Single implementation file with comprehensive tests
- **User-Friendly**: Progressive documentation from quick start to technical details

The `/reference/` directory is particularly important as it contains the user-provided test case that serves as the **primary validation reference** for the implementation.
