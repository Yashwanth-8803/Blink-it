# Blinkit Quick-Commerce Delivery Bottleneck Diagnosis

All figures are derived from the supplied deterministic synthetic dataset. No figure represents Blinkit.

## Setup and reproduction

- Python: 3.13 (compatible with required 3.9+)
- MySQL: 8.0+
- From the repository directory, run `python3 generate_data.py`, then create and select the database and load the SQL files:
  ```bash
  mysql -u root -p < schema.sql
  mysql -u root -p blinkit < load_data.sql
  mysql -u root -p blinkit < queries.sql
  python3 analysis.py
  ```
- Run `load_data.sql` once per fresh database; it inserts the generated rows and is not intended to be run repeatedly on the same tables. `analysis.py` uses the deterministic Python dataset directly and does not require a database connection.
- Printed counts: clusters 8, dark_stores 17, categories 6, orders 4,947.
- Self-check: `SUM(delivery_minutes) = 45822`; `SUM(order_value_inr) = 1826582`.

## Part A

`schema.sql` creates all four tables with `AUTO_INCREMENT` primary keys, nullable foreign-key columns, and table-level foreign keys using `ON UPDATE CASCADE ON DELETE SET NULL`. The generated `load_data.sql` inserts the supplied deterministic dataset.

## Part B output

```text
Task 1 - day-part labels
6 Morning
10 Morning
11 Afternoon
15 Afternoon
16 Evening
20 Evening
21 Late night
23 Late night
Mismatch count: 0
Task 2 - manual summaries
Hour
6 61 77.0 8.95
7 116 86.2 8.84
8 291 77.0 9.27
9 391 73.9 9.32
10 222 76.6 9.35
11 239 80.3 9.03
12 320 79.7 9.09
13 363 77.7 9.08
14 226 84.1 9.05
15 190 81.6 9.14
16 255 75.3 9.45
17 273 74.7 9.49
18 428 72.9 9.41
19 559 73.2 9.43
20 446 74.7 9.39
21 306 75.8 9.23
22 170 82.9 8.99
23 91 71.4 9.30
Cluster
Andheri-Bandra West 752 52.5 10.63
Electronic City-Bannerghatta 439 80.0 9.21
Indiranagar-CBD 686 89.9 8.46
Koramangala-HSR 773 78.3 9.13
Navi Mumbai 589 82.9 9.01
South Mumbai 615 92.0 8.27
Thane-Mulund 447 75.2 9.32
Whitefield-Marathahalli 646 67.2 9.85
Category
Dairy and Eggs 923 77.4 9.24
Fresh Produce 1158 73.1 9.41
Home and Cleaning 552 77.0 9.36
Personal Care 523 80.7 9.10
Snacks and Beverages 1012 78.3 9.11
Staples and Grains 779 76.0 9.31
Task 3 - delivery distribution
(3, 19, 9.26, 9, 9, 2.08)
Flag disagreements: 0
Task 4 - segmented tables shown above and reconciled in README
Task 5 - all cells
Andheri-Bandra West Afternoon 205 82.0 9.12
Andheri-Bandra West Evening 294 9.2 13.04
Andheri-Bandra West Late night 87 79.3 9.14
Andheri-Bandra West Morning 166 78.9 9.00
Electronic City-Bannerghatta Afternoon 125 76.0 9.34
Electronic City-Bannerghatta Evening 181 81.8 9.10
Electronic City-Bannerghatta Late night 54 79.6 9.24
Electronic City-Bannerghatta Morning 79 82.3 9.22
Indiranagar-CBD Afternoon 177 91.0 8.55
Indiranagar-CBD Evening 271 89.7 8.45
Indiranagar-CBD Late night 82 84.1 8.61
Indiranagar-CBD Morning 156 92.3 8.29
Koramangala-HSR Afternoon 214 59.8 9.99
Koramangala-HSR Evening 293 83.6 8.78
Koramangala-HSR Late night 94 85.1 8.94
Koramangala-HSR Morning 172 88.4 8.79
Navi Mumbai Afternoon 158 80.4 9.17
Navi Mumbai Evening 238 82.8 8.96
Navi Mumbai Late night 71 85.9 8.72
Navi Mumbai Morning 122 84.4 9.07
South Mumbai Afternoon 174 94.8 8.10
South Mumbai Evening 260 91.9 8.26
South Mumbai Late night 56 91.1 8.45
South Mumbai Morning 125 88.8 8.46
Thane-Mulund Afternoon 111 82.9 8.98
Thane-Mulund Evening 177 85.3 8.90
Thane-Mulund Late night 49 10.2 12.08
Thane-Mulund Morning 110 80.0 9.11
Whitefield-Marathahalli Afternoon 174 79.3 9.22
Whitefield-Marathahalli Evening 247 81.0 9.26
Whitefield-Marathahalli Late night 74 81.1 9.09
Whitefield-Marathahalli Morning 151 23.8 11.90
Qualifying cells: 23
Rank 1 ('Andheri-Bandra West', 'Evening') 294 9.2 late 267
Rank 2 ('Whitefield-Marathahalli', 'Morning') 151 23.8 late 115
Rank 3 ('Koramangala-HSR', 'Afternoon') 214 59.8 late 86
Lowest non-qualifying: ('Thane-Mulund', 'Late night') 49 10.2
Task 6 - reconciliation
1 ('Andheri-Bandra West', 'Evening') 294 9.2 267 yes
2 ('Whitefield-Marathahalli', 'Morning') 151 23.8 115 yes
3 ('Koramangala-HSR', 'Afternoon') 214 59.8 86 yes
Task 7 - stage and category
('Andheri-Bandra West', 'Evening') pick 7.59 excess 3.73 ride 5.45 excess 0.05 stage picking
  Dairy and Eggs 46 6.5 gap 2.7
  Fresh Produce 71 9.9 gap -0.7
  Home and Cleaning 36 13.9 gap -4.7
  Personal Care 36 11.1 gap -1.9
  Snacks and Beverages 61 6.6 gap 2.6
  Staples and Grains 44 9.1 gap 0.1
 category-driven: no
('Whitefield-Marathahalli', 'Morning') pick 3.58 excess -0.28 ride 8.32 excess 2.92 stage riding
  Dairy and Eggs 34 20.6 gap 3.3
  Fresh Produce 37 29.7 gap -5.9
  Snacks and Beverages 34 20.6 gap 3.3
 category-driven: no
('Koramangala-HSR', 'Afternoon') pick 4.83 excess 0.97 ride 5.16 excess -0.25 stage picking
  Dairy and Eggs 32 90.6 gap -30.8
  Fresh Produce 71 8.5 gap 51.4
  Home and Cleaning 25 76.0 gap -16.2
  Personal Care 20 95.0 gap -35.2
  Snacks and Beverages 42 88.1 gap -28.3
  Staples and Grains 24 75.0 gap -15.2
 category-driven: yes
 Fresh Produce vs others mean pick: 7.52 3.49
Task 8 - early/late trends
Bengaluru all 562 84.9 698 72.6 fall 12.2
Bengaluru outside 475 89.1 590 78.0 fall 11.1
Mumbai all 574 80.8 639 66.7 fall 14.2
Mumbai outside 512 87.7 547 77.5 fall 10.2
```

### Python-SQL reconciliation

| cell | orders (Python) | orders (SQL) | compliance % (Python) | compliance % (SQL) | late orders (Python) | late orders (SQL) | match |
|---|---|---|---|---|---|---|---|
| Andheri-Bandra West - Evening | 294 | 294 | 9.2 | 9.2 | 267 | 267 | yes |
| Whitefield-Marathahalli - Morning | 151 | 151 | 23.8 | 23.8 | 115 | 115 | yes |
| Koramangala-HSR - Afternoon | 214 | 214 | 59.8 | 59.8 | 86 | 86 | yes |

## Part C

### C1

| city | orders | compliance_pct | avg_delivery_minutes |
|---|---|---|---|
| Bengaluru | 2544 | 78.9 | 9.15 |
| Mumbai | 2403 | 74.3 | 9.39 |

### C2

| order_hour | orders | compliance_pct | avg_delivery_minutes |
|---|---|---|---|
| 6 | 61 | 77.0 | 8.95 |
| 7 | 116 | 86.2 | 8.84 |
| 8 | 291 | 77.0 | 9.27 |
| 9 | 391 | 73.9 | 9.32 |
| 10 | 222 | 76.6 | 9.35 |
| 11 | 239 | 80.3 | 9.03 |
| 12 | 320 | 79.7 | 9.09 |
| 13 | 363 | 77.7 | 9.08 |
| 14 | 226 | 84.1 | 9.05 |
| 15 | 190 | 81.6 | 9.14 |
| 16 | 255 | 75.3 | 9.45 |
| 17 | 273 | 74.7 | 9.49 |
| 18 | 428 | 72.9 | 9.41 |
| 19 | 559 | 73.2 | 9.43 |
| 20 | 446 | 74.7 | 9.39 |
| 21 | 306 | 75.8 | 9.23 |
| 22 | 170 | 82.9 | 8.99 |
| 23 | 91 | 71.4 | 9.30 |

### C3

| cluster_name | city | orders | compliance_pct | avg_delivery_minutes |
|---|---|---|---|---|
| Andheri-Bandra West | Mumbai | 752 | 52.5 | 10.63 |
| Whitefield-Marathahalli | Bengaluru | 646 | 67.2 | 9.85 |
| Thane-Mulund | Mumbai | 447 | 75.2 | 9.32 |
| Koramangala-HSR | Bengaluru | 773 | 78.3 | 9.13 |
| Electronic City-Bannerghatta | Bengaluru | 439 | 80.0 | 9.21 |
| Navi Mumbai | Mumbai | 589 | 82.9 | 9.01 |
| Indiranagar-CBD | Bengaluru | 686 | 89.9 | 8.46 |
| South Mumbai | Mumbai | 615 | 92.0 | 8.27 |

### C4

| category_name | orders | compliance_pct | avg_delivery_minutes |
|---|---|---|---|
| Fresh Produce | 1158 | 73.1 | 9.41 |
| Staples and Grains | 779 | 76.0 | 9.31 |
| Home and Cleaning | 552 | 77.0 | 9.36 |
| Dairy and Eggs | 923 | 77.4 | 9.24 |
| Snacks and Beverages | 1012 | 78.3 | 9.11 |
| Personal Care | 523 | 80.7 | 9.10 |

### C5

| cluster_name | day_part | orders | compliance_pct | rnk |
|---|---|---|---|---|
| Andheri-Bandra West | Evening | 294 | 9.2 | 1 |
| Whitefield-Marathahalli | Morning | 151 | 23.8 | 2 |
| Koramangala-HSR | Afternoon | 214 | 59.8 | 3 |

### C6

| city | cluster_name | orders | compliance_pct |
|---|---|---|---|
| Bengaluru | Whitefield-Marathahalli | 646 | 67.2 |
| Mumbai | Andheri-Bandra West | 752 | 52.5 |

### C7

| store_id | store_name | orders | compliance_pct |
|---|---|---|---|
| 1 | Andheri West DS-1 | 339 | 52.2 |
| 2 | Bandra West DS-2 | 413 | 52.8 |

### C8

| city | order_week | orders | compliance_pct |
|---|---|---|---|
| Bengaluru | 1 | 273 | 85.0 |
| Bengaluru | 2 | 289 | 84.8 |
| Bengaluru | 3 | 296 | 83.1 |
| Bengaluru | 4 | 302 | 78.5 |
| Bengaluru | 5 | 339 | 80.2 |
| Bengaluru | 6 | 347 | 77.2 |
| Bengaluru | 7 | 343 | 72.6 |
| Bengaluru | 8 | 355 | 72.7 |
| Mumbai | 1 | 287 | 83.6 |
| Mumbai | 2 | 287 | 78.0 |
| Mumbai | 3 | 297 | 75.8 |
| Mumbai | 4 | 308 | 75.6 |
| Mumbai | 5 | 288 | 74.7 |
| Mumbai | 6 | 297 | 74.7 |
| Mumbai | 7 | 317 | 62.8 |
| Mumbai | 8 | 322 | 70.5 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Thane-Mulund | Evening | 26 | 11205 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Evening | 26 | 11205 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Evening | 26 | 11205 |
| South Mumbai | Evening | 21 | 7793 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Evening | 26 | 11205 |
| South Mumbai | Evening | 21 | 7793 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Andheri-Bandra West | Morning | 35 | 11560 |
| Thane-Mulund | Evening | 26 | 11205 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Andheri-Bandra West | Morning | 35 | 11560 |
| Electronic City-Bannerghatta | Evening | 33 | 11866 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Afternoon | 36 | 14322 |
| Andheri-Bandra West | Morning | 35 | 11560 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Whitefield-Marathahalli | Afternoon | 36 | 14322 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Whitefield-Marathahalli | Afternoon | 36 | 14322 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Andheri-Bandra West | Afternoon | 37 | 13198 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Andheri-Bandra West | Afternoon | 37 | 13198 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Andheri-Bandra West | Afternoon | 37 | 13198 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Andheri-Bandra West | Afternoon | 37 | 13198 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Thane-Mulund | Late night | 44 | 16838 |
| Andheri-Bandra West | Afternoon | 37 | 13198 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Evening | 48 | 18908 |
| Thane-Mulund | Late night | 44 | 16838 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Afternoon | 86 | 28377 |
| Koramangala-HSR | Evening | 48 | 18908 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Afternoon | 86 | 28377 |
| Koramangala-HSR | Evening | 48 | 18908 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Afternoon | 86 | 28377 |
| Koramangala-HSR | Evening | 48 | 18908 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Koramangala-HSR | Afternoon | 86 | 28377 |
| Koramangala-HSR | Evening | 48 | 18908 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C9

| cluster_name | day_part | late_orders | late_order_value_inr |
|---|---|---|---|
| Andheri-Bandra West | Evening | 267 | 100062 |
| Whitefield-Marathahalli | Morning | 115 | 39178 |
| Koramangala-HSR | Afternoon | 86 | 28377 |

### C9b

| total_late_orders |
|---|
| 1155 |

### C10a

| total_rows | distinct_order_id | distinct_store_id | distinct_category_id | distinct_order_hour | distinct_day_part |
|---|---|---|---|---|---|
| 4947 | 4947 | 16 | 6 | 18 | 4 |

| column | distinct values | selectivity |
|---|---|---|
| order_id | 4947 | 1.0000 |
| store_id | 16 | 0.0032 |
| category_id | 6 | 0.0012 |
| order_hour | 18 | 0.0036 |
| day_part | 4 | 0.0008 |

`day_part` has the lowest stand-alone selectivity (0.0008). A low-selectivity column is a poor stand-alone index because each value matches a large share of rows. `store_id` and `order_hour` also have low selectivity, so the composite index is justified by their combined use in filters, not by either column alone.

### C10b

| Key_name | Seq_in_index | Column_name |
|---|---|---|
| idx_orders_store_hour | 1 | store_id |
| idx_orders_store_hour | 2 | order_hour |

### C10c

- `WHERE store_id = 5`: **Yes**. It uses the leftmost column of the composite index.
- `WHERE store_id = 5 AND order_hour = 19`: **Yes**. It uses both columns in left-to-right order.
- `WHERE order_hour = 19`: **No, not efficiently as a direct lookup**. The leading `store_id` column is absent, so the leftmost-prefix rule is not met.

## D1 - Diagnosis

### Pattern table

| rank | cluster | city | day part | orders | compliance % | late orders | share of all late orders (%) | slow stage | category-driven |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Andheri-Bandra West | Mumbai | Evening | 294 | 9.2 | 267 | 23.1 | picking | no |
| 2 | Whitefield-Marathahalli | Bengaluru | Morning | 151 | 23.8 | 115 | 10.0 | riding | no |
| 3 | Koramangala-HSR | Bengaluru | Afternoon | 214 | 59.8 | 86 | 7.4 | picking | yes |

### H1 - One-stage delay

**Hypothesis:** In Andheri-Bandra West - Evening, the delay comes from one stage only.  
**Test:** Part B task 7 stage-excess function.  
**Numbers:** Pick excess 3.73 min; ride excess 0.05 min.  
**Verdict:** Confirmed. The diagnosed slow stage is picking.

**Hypothesis:** In Whitefield-Marathahalli - Morning, the delay comes from one stage only.  
**Test:** Part B task 7 stage-excess function.  
**Numbers:** Pick excess -0.28 min; ride excess 2.92 min.  
**Verdict:** Confirmed. The diagnosed slow stage is riding.

**Hypothesis:** In Koramangala-HSR - Afternoon, the delay comes from one stage only.  
**Test:** Part B task 7 stage-excess function.  
**Numbers:** Pick excess 0.97 min; ride excess -0.25 min.  
**Verdict:** Confirmed. The diagnosed slow stage is picking.

### H2 - Fresh Produce is slow everywhere

**Hypothesis:** Fresh Produce is slow in every cluster, not in one place only.  
**Test:** `D1-H2`.  
**Numbers:** Fresh Produce is 0.1 percentage points below all other categories outside Koramangala-HSR Afternoon.

| category_group | orders | compliance_pct |
|---|---|---|
| Fresh Produce | 1087 | 77.4 |
| All other categories | 3646 | 77.4 |

**Verdict:** Rejected. The stated threshold is applied to the compliance gap outside the focal cell.

### H3 - Patterns explain the city declines

**Hypothesis:** The three patterns explain the decline in Bengaluru.  
**Test:** Part B task 8.  
**Numbers:** All-orders fall 12.2 points; outside-pattern fall 11.1 points; 1.2 points disappear after removal.  
**Verdict:** Rejected. A material decline remains outside the three patterns.

**Hypothesis:** The three patterns explain the decline in Mumbai.  
**Test:** Part B task 8.  
**Numbers:** All-orders fall 14.2 points; outside-pattern fall 10.2 points; 4.0 points disappear after removal.  
**Verdict:** Rejected. A material decline remains outside the three patterns.

### Diagnosis summary

The three bottlenecks are Andheri-Bandra West Evening (9.2%), Whitefield-Marathahalli Morning (23.8%), Koramangala-HSR Afternoon (59.8%). Their slow stages are Andheri-Bandra West Evening: picking, Whitefield-Marathahalli Morning: riding, Koramangala-HSR Afternoon: picking. Category analysis finds Andheri-Bandra West Evening category-driven: no, Whitefield-Marathahalli Morning category-driven: no, Koramangala-HSR Afternoon category-driven: yes. Together, they contain 468 of 1155 late orders (40.5%) and 659 of 4947 total orders (13.3%).

## D2 - Dashboard specification

The **Regional Ops Review** dashboard has exactly four sheets.

### Sheet 1 - Weekly compliance by city

**Chart type:** Line chart. **Fields:** `order_week` (Dimension), `city` (Dimension/colour), `compliance_pct` (Measure). **Axes:** horizontal = order week; vertical = compliance %; colour = city. **Data:** C8.

| city | order_week | orders | compliance_pct |
|---|---|---|---|
| Bengaluru | 1 | 273 | 85.0 |
| Bengaluru | 2 | 289 | 84.8 |
| Bengaluru | 3 | 296 | 83.1 |
| Bengaluru | 4 | 302 | 78.5 |
| Bengaluru | 5 | 339 | 80.2 |
| Bengaluru | 6 | 347 | 77.2 |
| Bengaluru | 7 | 343 | 72.6 |
| Bengaluru | 8 | 355 | 72.7 |
| Mumbai | 1 | 287 | 83.6 |
| Mumbai | 2 | 287 | 78.0 |
| Mumbai | 3 | 297 | 75.8 |
| Mumbai | 4 | 308 | 75.6 |
| Mumbai | 5 | 288 | 74.7 |
| Mumbai | 6 | 297 | 74.7 |
| Mumbai | 7 | 317 | 62.8 |
| Mumbai | 8 | 322 | 70.5 |

**Conclusion:** Compare the week-by-week decline and its size between the two cities.

### Sheet 2 - Compliance by hour

**Chart type:** Bar chart. **Fields:** `order_hour` (Dimension), `compliance_pct` (Measure), `orders` (Measure for context). **Axes:** horizontal = order hour; vertical = compliance %; colour = single neutral series. **Data:** C2.

| order_hour | orders | compliance_pct |
|---|---|---|
| 6 | 61 | 77.0 |
| 7 | 116 | 86.2 |
| 8 | 291 | 77.0 |
| 9 | 391 | 73.9 |
| 10 | 222 | 76.6 |
| 11 | 239 | 80.3 |
| 12 | 320 | 79.7 |
| 13 | 363 | 77.7 |
| 14 | 226 | 84.1 |
| 15 | 190 | 81.6 |
| 16 | 255 | 75.3 |
| 17 | 273 | 74.7 |
| 18 | 428 | 72.9 |
| 19 | 559 | 73.2 |
| 20 | 446 | 74.7 |
| 21 | 306 | 75.8 |
| 22 | 170 | 82.9 |
| 23 | 91 | 71.4 |

**Conclusion:** Focus staffing and rider interventions on the hours with the lowest compliance.

### Sheet 3 - Cluster by day-part heat map

**Chart type:** Heat map. **Fields:** `cluster_name` (Dimension/rows), `day_part` (Dimension/columns), `compliance_pct` (Measure/colour), `orders` (Measure/label), qualification marker (Measure-derived label). **Axes:** rows = clusters; columns = day parts; colour = compliance %; label = order count and `<100` marker. **Data:** Part B task 5.

| cluster | day part | orders | compliance % | avg delivery | marker |
|---|---|---|---|---|---|
| Andheri-Bandra West | Afternoon | 205 | 82.0 | 9.12 |  |
| Andheri-Bandra West | Evening | 294 | 9.2 | 13.04 |  |
| Andheri-Bandra West | Late night | 87 | 79.3 | 9.14 | <100 |
| Andheri-Bandra West | Morning | 166 | 78.9 | 9.00 |  |
| Electronic City-Bannerghatta | Afternoon | 125 | 76.0 | 9.34 |  |
| Electronic City-Bannerghatta | Evening | 181 | 81.8 | 9.10 |  |
| Electronic City-Bannerghatta | Late night | 54 | 79.6 | 9.24 | <100 |
| Electronic City-Bannerghatta | Morning | 79 | 82.3 | 9.22 | <100 |
| Indiranagar-CBD | Afternoon | 177 | 91.0 | 8.55 |  |
| Indiranagar-CBD | Evening | 271 | 89.7 | 8.45 |  |
| Indiranagar-CBD | Late night | 82 | 84.1 | 8.61 | <100 |
| Indiranagar-CBD | Morning | 156 | 92.3 | 8.29 |  |
| Koramangala-HSR | Afternoon | 214 | 59.8 | 9.99 |  |
| Koramangala-HSR | Evening | 293 | 83.6 | 8.78 |  |
| Koramangala-HSR | Late night | 94 | 85.1 | 8.94 | <100 |
| Koramangala-HSR | Morning | 172 | 88.4 | 8.79 |  |
| Navi Mumbai | Afternoon | 158 | 80.4 | 9.17 |  |
| Navi Mumbai | Evening | 238 | 82.8 | 8.96 |  |
| Navi Mumbai | Late night | 71 | 85.9 | 8.72 | <100 |
| Navi Mumbai | Morning | 122 | 84.4 | 9.07 |  |
| South Mumbai | Afternoon | 174 | 94.8 | 8.10 |  |
| South Mumbai | Evening | 260 | 91.9 | 8.26 |  |
| South Mumbai | Late night | 56 | 91.1 | 8.45 | <100 |
| South Mumbai | Morning | 125 | 88.8 | 8.46 |  |
| Thane-Mulund | Afternoon | 111 | 82.9 | 8.98 |  |
| Thane-Mulund | Evening | 177 | 85.3 | 8.90 |  |
| Thane-Mulund | Late night | 49 | 10.2 | 12.08 | <100 |
| Thane-Mulund | Morning | 110 | 80.0 | 9.11 |  |
| Whitefield-Marathahalli | Afternoon | 174 | 79.3 | 9.22 |  |
| Whitefield-Marathahalli | Evening | 247 | 81.0 | 9.26 |  |
| Whitefield-Marathahalli | Late night | 74 | 81.1 | 9.09 | <100 |
| Whitefield-Marathahalli | Morning | 151 | 23.8 | 11.90 |  |

**Conclusion:** The three qualifying low-compliance cells are operational bottlenecks; marked cells are excluded from ranking.

### Sheet 4 - Where the late orders come from

**Chart type:** Pie chart. **Fields:** `segment` (Dimension), `late_orders` (Measure/segment size), `share_pct` (Measure/label). **Segments and labels:** three bottleneck cells plus All other cells; label = share of all late orders. **Data:** C9 and C9b.

| segment | late orders | share of all late orders (%) |
|---|---|---|
| Andheri-Bandra West - Evening | 267 | 23.1 |
| Whitefield-Marathahalli - Morning | 115 | 10.0 |
| Koramangala-HSR - Afternoon | 86 | 7.4 |
| All other cells | 687 | 59.5 |

**Conclusion:** The chart shows how much of the late-order pool the three targeted fixes can directly influence.

## D3 - Prioritised fixes

Outside the three bottleneck patterns, **B = 84.0%**, derived as compliant orders divided by all orders after excluding those three cells. Expected gains use unrounded compliance values and are rounded to whole orders.

| priority | target cell | evidence | concrete action | target and expected gain | effort | side-effect or risk | verification |
|---|---|---|---|---|---|---|---|
| 1 | Andheri-Bandra West - Evening | picking; pick excess 3.73 min, ride excess 0.05 min; category-driven no | Add/rebalance peak-hour pick capacity and pre-stage fast-moving items inside the store. | Target 84.0%; 294 x (84.0 - 9.2) / 100 = 220 recovered late orders | Medium - requires roster and process changes. | Extra picker hours may raise labour cost if demand is lower than forecast. | Re-run C5/C9 and Part B task 7; watch compliance %, late orders and stage excess. |
| 2 | Whitefield-Marathahalli - Morning | riding; pick excess -0.28 min, ride excess 2.92 min; category-driven no | Increase rider supply in the affected hours and tighten the delivery radius for overflow orders. | Target 84.0%; 151 x (84.0 - 23.8) / 100 = 91 recovered late orders | Medium - requires rider scheduling and dispatch-rule changes. | A smaller radius can reduce short-term order availability at the edge. | Re-run C5/C9 and Part B task 7; watch compliance %, late orders and stage excess. |
| 3 | Koramangala-HSR - Afternoon | picking; pick excess 0.97 min, ride excess -0.25 min; category-driven yes | Create a dedicated Fresh Produce pick zone and add peak-hour produce picking capacity. | Target 84.0%; 214 x (84.0 - 59.8) / 100 = 52 recovered late orders | Medium - requires layout and roster changes. | Dedicated capacity may be underused outside the affected hours. | Re-run C5/C9 and Part B task 7; watch compliance %, late orders and stage excess. |
