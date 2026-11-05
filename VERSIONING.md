# Versioning policy

TyFPCode versions contain four numeric fields:

```text
Major.Minor.Patch.Build
```

- `Major` remains `0` until the first stable release satisfying the approved professional product requirements.
- While `Major = 0`, `Minor` increases only for a particularly significant capability or architecture change.
- Ordinary features, compatible improvements, and fixes increase `Patch`.
- A round that changes no product code does not increase `Patch`. Adding only tests, documents, or build tooling leaves the version where it is.
- The four fields are declared in the Lazarus project files, which are their only source.
- `Build` identifies a cut Artifact. It is raised in the project files when an Artifact is cut and is `0` until then; compiling does not change it, and an ordinary development build therefore reports Build `0`.
- Changing Major, Minor, or Patch resets Build to `0`.
- The initial source baseline is `0.1.0.0`.
- The first complete stable release is `1.0.0.0`.

Release tooling records the Git revision and dependency fingerprints in every binary it produces. A build made directly in the IDE reports them as `unknown`, so it cannot be mistaken for a cut Artifact.

## Examples

- `0.1.0.17 -> 0.1.1.0` for an ordinary compatible capability.
- `0.1.9.42 -> 0.2.0.0` for a particularly significant capability or architecture change.
- `0.9.x.y -> 1.0.0.0` for the first complete stable release.
