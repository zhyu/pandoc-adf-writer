# Code Blocks Test

## JavaScript

```javascript
function fibonacci(n) {
  if (n <= 1) return n;
  return fibonacci(n - 1) + fibonacci(n - 2);
}
```

## Python

```python
class Dog:
    def __init__(self, name):
        self.name = name

    def bark(self):
        print(f"{self.name} says woof!")
```

## TypeScript

```typescript
interface User {
  id: number;
  name: string;
  email: string;
}

function getUser(id: number): User | null {
  return null;
}
```

## Rust

```rust
fn main() {
    let mut numbers = vec![1, 2, 3];
    numbers.push(4);
    println!("Numbers: {:?}", numbers);
}
```

## Plain Code Block

```
No language specified here.
Just plain text in a code block.
```

## Inline Code

Here's some `inline code` in a paragraph.
