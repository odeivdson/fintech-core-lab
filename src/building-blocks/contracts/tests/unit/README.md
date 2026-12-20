# Unit Tests — `building-blocks/contracts`

Co-located **xUnit** unit tests for shared contracts, event envelopes, and monetary value objects.

## Scope
- Event envelope required fields and semantic `schemaVersion` validation.
- Integer minor-unit / exact decimal serialization and `ISO 4217` currency checks (`INV-06`).
- Backward-compatible deserialization (ignoring unknown optional fields).
