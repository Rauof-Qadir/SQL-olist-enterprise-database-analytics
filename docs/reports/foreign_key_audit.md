
# Foreign Key and Referential Integrity Audit

## Summary

Six core relationships passed the initial referential integrity check.

Three lookup relationships require special handling.

## Passed Relationships

| Relationship | Result |
|---|---|
| Orders -> Customers | PASS |
| Order Items -> Orders | PASS |
| Order Items -> Products | PASS |
| Order Items -> Sellers | PASS |
| Payments -> Orders | PASS |
| Reviews -> Orders | PASS |

Missing parent references: 0 for all six relationships.

## Relationships Requiring Attention

### Product Categories

Two source categories are not available in the translation dataset:

- pc_gamer
- portateis_cozinha_e_preparadores_de_alimentos

Decision:
Preserve source category values and allow missing English translations.

### Customer Geolocation

157 distinct customer ZIP prefixes were not found in the geolocation dataset.

Decision:
Investigate unmatched prefixes and do not enforce a direct foreign key to raw geolocation records.

### Seller Geolocation

7 distinct seller ZIP prefixes were not found in the geolocation dataset.

Decision:
Investigate unmatched prefixes and preserve original seller ZIP values.

## Important Design Principles

- Raw source data must remain unchanged.
- Lookup gaps must not cause valid business records to be deleted.
- ZIP prefixes are geographic lookup attributes, not unique customer or seller identifiers.
- Geolocation data may contain multiple coordinates per ZIP prefix.
- Row-level impact must be measured separately from distinct unmatched values.

## Final Decision

Core transactional relationships can proceed to database schema design.

Category translations and geographic lookups will be handled through separate reference-data strategies.
