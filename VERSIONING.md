# Versioning policy

TyFPCode versions contain four numeric fields:

```text
Major.Minor.Patch.Build
```

- `Major` remains `0` until the first stable release satisfying the approved professional product requirements.
- While `Major = 0`, `Minor` increases only for a particularly significant capability or architecture change.
- Ordinary features, compatible improvements, and fixes increase `Patch`.
- A round that changes no product code does not increase `Patch`. Adding only tests, documents, or build tooling leaves the line where it is and is carried by `Build` alone.
- `Build` is the monotonically increasing compile count for the current `Major.Minor.Patch` line. A build identity is allocated before compilation, so a failed attempt is not silently reused.
- Changing Major, Minor, or Patch resets Build to `0`; the first produced binary on that line is normally Build `1`.
- The initial source baseline is `0.1.0.0`; the first produced application binary is expected to be `0.1.0.1`.
- The first complete stable release is `1.0.0.0`.

Local builds may maintain a checkout-local counter, while official builds use a persistent release counter. Every binary also records its Git revision and dependency fingerprints so equal local Build fields cannot be mistaken for identical Artifacts.

## Examples

- `0.1.0.17 -> 0.1.1.0` for an ordinary compatible capability.
- `0.1.9.42 -> 0.2.0.0` for a particularly significant capability or architecture change.
- `0.9.x.y -> 1.0.0.0` for the first complete stable release.
