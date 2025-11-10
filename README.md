# About

![ReadMeImage](ReadMeImage.png)

A Windows only CMD script for file integrity verification using SHA-256 cryptographic hashing. Generate unique digital fingerprints for your files and verify their authenticity against tampering and/or corruption.

# Features

- Automatic .sha256 file management.
- Color-coded pass/fail results.
- Drag & drop file support.
- No installation required.
- Runs without administrator privileges.
- SHA-256 cryptographic hashing.

# Unsupported

- Cannot function without PowerShell.
- File paths with special characters.
- Multiple file processing.
- Network paths.
- Non-Windows operating systems.

# Why not other algorithms?

| Algorithm   | Pros                              | Cons                                                         |
| ----------- | --------------------------------- | ------------------------------------------------------------ |
| **SHA-512** | Higher security, 64-bit systems   | Slower, overkill for file integrity                          |
| **SHA-3**   | Future-proofing, different design | Less tool support, slower                                    |
| **BLAKE3**  | Extreme speed, new                | Newer and thus less battle-tested                            |
| **MD5**     | -                                 | Completely broken (attackers can create two different files with the same hash) |
| **SHA-1**   | -                                 | Cryptographically broken (attackers can create two different files with the same hash) |

SHA-256 is currently the de facto standard for file hashing.