# Comprehensive ADF Test Document

This document tests all supported Markdown elements for conversion to Atlassian Document Format.

## Text Styling

This paragraph contains **bold text**, *italic text*, ***bold and italic***, ~~strikethrough~~, and `inline code`.

You can also have text with [a hyperlink](https://www.atlassian.com) embedded in it.

## Headings

# Heading 1
## Heading 2
### Heading 3
#### Heading 4
##### Heading 5
###### Heading 6

## Lists

### Unordered List

- Item 1
- Item 2
  - Nested item 2.1
  - Nested item 2.2
    - Deeply nested item 2.2.1
- Item 3

### Ordered List

1. First item
2. Second item
   1. Nested item 2.1
   2. Nested item 2.2
3. Third item

### Mixed List

1. Ordered item
   - Unordered nested
   - Another unordered
2. Another ordered item

## Code Blocks

Inline code: `const x = 42;`

### JavaScript Code Block

```javascript
function hello(name) {
  console.log(`Hello, ${name}!`);
  return true;
}
```

### Python Code Block

```python
def factorial(n):
    if n <= 1:
        return 1
    return n * factorial(n - 1)
```

### Plain Code Block

```
This is a code block without a language specification.
It should still be rendered as a code block.
```

## Blockquotes

> This is a blockquote.
> It can span multiple lines.
>
> And can contain multiple paragraphs.

> Blockquotes can also contain **formatted** text and [links](https://example.com).

## Tables

| Header 1 | Header 2 | Header 3 |
|----------|----------|----------|
| Cell 1   | Cell 2   | Cell 3   |
| Cell 4   | Cell 5   | Cell 6   |
| **Bold** | *Italic* | `Code`   |

### Table with Alignment

| Left | Center | Right |
|:-----|:------:|------:|
| A    | B      | C     |
| 1    | 2      | 3     |

## Horizontal Rule

Above the line.

---

Below the line.

## Complex Nested Structures

This section tests complex nesting:

1. First ordered item
   - Unordered nested item
   - Another unordered item with **bold** and *italic*
2. Second ordered item with a [link](https://atlassian.com)
   > A blockquote inside a list item
   >
   > With multiple paragraphs
3. Third item with code: `const x = 1;`

## Links and References

Regular link: [Atlassian](https://www.atlassian.com)

Link with **bold text**: [**Bold Link**](https://example.com)

Link with `code`: [`Code Link`](https://example.com)

## Combination Test

This paragraph has **bold**, *italic*, ***both***, ~~strikethrough~~, `code`, and a [link](https://example.com) all in one line.

---

End of comprehensive test document.
