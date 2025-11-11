# Micro-Commit-Chronographer

A Clarity smart contract system that splits changes so each commit feels artisanal.

## Overview

Micro-Commit-Chronographer is a blockchain-based solution designed to bring poetic elegance to version control. This project leverages the Stacks blockchain and Clarity smart contracts to transform mundane commit messages into works of art and optimize code diffs for maximum reviewer serenity.

## Project Description

In a world where "fix bug" and "update code" dominate commit histories, Micro-Commit-Chronographer rises to elevate your development workflow. This system provides two specialized contracts that work in harmony to make every commit meaningful and every diff beautiful.

## Smart Contracts

### 1. haiku-commit-messages

For when 'fix bug' lacks poetic weight. This contract manages the generation and validation of commit messages formatted as haiku poetry, ensuring that every code change is accompanied by a thoughtful three-line reflection.

**Key Features:**
- Haiku structure validation (5-7-5 syllable pattern)
- Commit message storage and retrieval
- Author tracking and attribution
- Timestamp recording for historical context

### 2. diff-aestheticizer

Aligns whitespace to maximize reviewer serenity. This contract focuses on optimizing code diffs by analyzing and improving whitespace patterns, indentation consistency, and visual alignment.

**Key Features:**
- Whitespace pattern analysis
- Diff optimization scoring
- Aesthetic preferences management
- Reviewer satisfaction metrics

## Technical Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Testing:** Clarinet test suite

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing dependencies)
- Git

### Installation

1. Clone this repository:
```bash
git clone https://github.com/suleimanbello97654-hash/Micro-Commit-Chronographer.git
cd Micro-Commit-Chronographer
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

Open Clarinet console:
```bash
clarinet console
```

## Project Structure

```
Micro-Commit-Chronographer/
├── contracts/
│   ├── haiku-commit-messages.clar
│   └── diff-aestheticizer.clar
├── tests/
│   ├── haiku-commit-messages_test.ts
│   └── diff-aestheticizer_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

### Creating a Haiku Commit Message

```clarity
(contract-call? .haiku-commit-messages create-haiku-commit
  "Code flows like water"
  "Bugs dissolve in the testing"
  "Peace returns at last"
  "feature-branch-name")
```

### Optimizing a Diff

```clarity
(contract-call? .diff-aestheticizer optimize-diff
  u100  ;; diff-id
  u85)  ;; alignment-score
```

## Contract Functions

### haiku-commit-messages.clar

- `create-haiku-commit` - Register a new haiku-formatted commit message
- `get-haiku-by-id` - Retrieve a haiku commit by its ID
- `validate-syllable-count` - Verify haiku structure compliance
- `get-author-haikus` - List all haikus by a specific author

### diff-aestheticizer.clar

- `register-diff` - Record a new diff for analysis
- `optimize-diff` - Calculate and apply aesthetic improvements
- `get-diff-score` - Retrieve aesthetic score for a diff
- `update-preferences` - Configure whitespace and alignment preferences

## Testing

The project includes comprehensive test coverage for both contracts. Run the test suite with:

```bash
clarinet test
```

## Contributing

Contributions are welcome! Please ensure that:

1. All contracts pass `clarinet check`
2. Tests are included for new functionality
3. Commit messages follow haiku format (when possible)
4. Code diffs are aesthetically pleasing

## License

MIT License - Feel free to use this project for your own artisanal commit needs.

## Roadmap

- [ ] Integration with popular Git hosting platforms
- [ ] AI-powered haiku generation suggestions
- [ ] Real-time diff beautification tools
- [ ] Community haiku repository
- [ ] Aesthetic theme customization

## Support

For issues, questions, or poetic inspiration, please open an issue on GitHub.

## Acknowledgments

Special thanks to the Stacks community and all developers who believe that code can be both functional and beautiful.

---

*"Version control meets verse control"* 🎋
