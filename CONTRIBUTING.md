# Contributing to neuralbrew

Thank you for your interest in contributing! We welcome all contributions, big or small.

## How to Contribute

### Reporting Bugs

Before creating a bug report:

1. Check the [existing issues](https://github.com/neuralbrew/neuralbrew/issues)
2. Determine if the issue is specific to your hardware
3. Collect information: macOS version, chip, RAM, error messages

When submitting a bug report, include:

- **System info:** `neuralbrew` output from detection step
- **Steps to reproduce**
- **Expected vs actual behavior**
- **Screenshots/logs** if applicable

### Suggesting Features

- Check existing issues and discussions first
- Describe the problem your feature solves
- Be specific about the expected behavior
- Consider implementation approach

### Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test on at least one Apple Silicon Mac
5. Commit with clear messages (`git commit -m 'Add: amazing feature'`)
6. Push to your fork (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/neuralbrew.git
cd neuralbrew

# Test the install script
bash install.sh

# Test with flags
bash install.sh --gui --mlx
```

## Script Conventions

- Use `set -euo pipefail` at the top of all scripts
- Follow the existing color/style conventions
- Functions should be lowercase with underscores
- Comments use `# --- Section Name ---` dividers
- Print functions: `print_ok`, `print_error`, `print_warn`, `print_info`, `print_step`

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive feedback
- Assume good intentions

## Questions?

Open a [Discussion](https://github.com/neuralbrew/neuralbrew/discussions) or tag us in an issue.
