# TyFPCode Lazarus import ledger (spec 34.11)

Zero-import statement: no Lazarus IDE source file has been imported into
this repository in any row from 0.1.0 through 1.0.0. Reuse stays at the
dependency level through the five pinned works named in
config/dependencies.lock.json, each consumed as a linked package, never
as copied source.

Verification method: the 1.0.0 gate asserts this file exists and names
its verification method, and the repository carries no copied Lazarus
source tree. A reviewer verifies by listing the tracked source set and
confirming every third-party unit resolves to one of the five locked
works or to the Lazarus packages the build links against.

Rows: 0.1.0 records the original zero-import position; this ledger makes
it formal for 1.0.0 without changing the position.
