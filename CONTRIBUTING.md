# Contributing to Ethereal

Thank you for considering contributing to Ethereal!

## How to Contribute

### Reporting Bugs

- Check existing issues first
- Include distribution, version, and error details
- Provide steps to reproduce

### Suggesting Features

- Open an issue with `enhancement` label
- Describe the feature and use case
- Explain why it would be useful

### Pull Requests

1. Fork the repository
2. Create feature branch: `git checkout -b feature/my-feature`
3. Make changes following coding standards
4. Test on at least one supported distribution
5. Update documentation if needed
6. Commit: `git commit -m "feat: add my feature"`
7. Push: `git push origin feature/my-feature`
8. Open Pull Request

## Coding Standards

- Use 4 spaces for indentation
- Maximum line length: 100 characters
- Quote all variables: `"$variable"`
- Add comments for complex logic
- Use `set -euo pipefail`
- Document all functions

## Testing

```bash
# Test your changes
sudo bash ethereal/ethereal.sh

# Check syntax
shellcheck lib/*.sh
```

## License

By contributing, you agree your contributions will be licensed under MIT License.

---

**Thank you for contributing! 🌌**
