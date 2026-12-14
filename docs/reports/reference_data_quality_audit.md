# Reference Data Quality Audit

## 1. Customer ZIP Prefix

- Total rows: 99441
- Unmatched rows: 278
- Distinct unmatched prefixes: 157
- Examples: 72300, 11547, 64605, 72465, 07729, 72904, 35408, 78554, 73369, 08980

## 2. Seller ZIP Prefix

- Total rows: 3095
- Unmatched rows: 7
- Distinct unmatched prefixes: 7
- Examples: 82040, 91901, 72580, 02285, 07412, 71551, 37708

## 3. Product Categories

- Total products: 32951
- Products with missing category: 610
- Unmatched category rows: 13
- Distinct untranslated categories: 2
- Examples: pc_gamer, portateis_cozinha_e_preparadores_de_alimentos

## 4. Design Decisions

1. Customer ZIP prefix will not have a direct FK to geolocation.
2. Seller ZIP prefix will not have a direct FK to geolocation.
3. A category master table will be created.
4. English translations will be optional.
5. Products with missing category will retain NULL category references.
6. Original source values will be preserved.

## 5. Data Governance

Unmatched values will not be deleted merely to force referential integrity.
All transformations will be documented and traceable.
