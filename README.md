# kmpy-requests

Kotlin Multiplatform transliteration scaffold for [requests `v2.34.2`][upstream].

- **Upstream archive**: `requests-2.34.2.tar.gz`
- **SHA-256**: `f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed`
- **License**: `Apache-2.0`
- **Kotlin namespace**: `io.github.kotlinmania.requests`
- **Package source root**: `tmp/requests-2.34.2/src/requests/` (19 package `.py` modules)
- **Upstream source inventory (excl. tests/docs)**: 20 `.py`
- **Sibling `kmpy-*` dependencies**: `kmpy-certifi`, `kmpy-charset-normalizer`, `kmpy-idna`, `kmpy-urllib3`

## Transliteration & Verification

```sh
./scripts/regenerate-python.sh
./scripts/regenerate-python.sh --check
./gradlew test
./gradlew build
```

[upstream]: https://github.com/psf/requests
