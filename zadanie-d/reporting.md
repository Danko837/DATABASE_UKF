# Príklad 1d – ELT Northwind pomocou DBT: reporting

Vizualizácie vychádzajú z pohľadov vrstvy reporting v databáze `northwind_dbt`
(schéma `dbt_reporting`, modely v `northwind_dbt/models/reporting/`). Pohľady čítajú
gold vrstvu – faktovú tabuľku `fact_orders` a dimenzie snehovej vločky.

Dáta pokrývajú obdobie od 4. 7. 1996 do 12. 2. 1997: 196 objednávok, 518 položiek
objednávok a tržby spolu 386 424,23. Tržba položky je množstvo × jednotková cena
produktu; mena v zdrojových dátach nie je uvedená, preto sú sumy bez označenia meny.

---

## Graf 1 – Ako sa vyvíjali tržby v jednotlivých mesiacoch?

Typ grafu: čiarový (vývoj v čase). V pgAdmin Graph Visualiser: *Line Chart*,
os X = `year_month`, os Y = `revenue`.

```sql
SELECT year_month, order_count, revenue, avg_order_value
FROM dbt_reporting.rpt_sales_by_month
ORDER BY year_month;
```

![Tržby podľa mesiacov](grafy/graf1_trzby_podla_mesiacov.png)

| year_month | order_count | revenue | avg_order_value |
|---|---:|---:|---:|
| 1996-07 | 22 | 37 779,85 | 1 717,27 |
| 1996-08 | 25 | 33 285,49 | 1 331,42 |
| 1996-09 | 23 | 34 565,60 | 1 502,85 |
| 1996-10 | 26 | 51 528,69 | 1 981,87 |
| 1996-11 | 25 | 62 163,99 | 2 486,56 |
| 1996-12 | 31 | 63 721,23 | 2 055,52 |
| 1997-01 | 33 | 83 400,47 | 2 527,29 |
| 1997-02 | 11 | 19 978,91 | 1 816,26 |

**Interpretácia.** Od júla do septembra 1996 boli tržby stabilné, približne
33 – 38 tisíc mesačne. Od októbra rástli a v januári 1997 dosiahli maximum 83 400,
čo je 2,5-násobok augusta 1996 (33 285). Rast mal dve príčiny naraz: pribudlo
objednávok (z 25 v auguste na 33 v januári) a stúpla aj priemerná hodnota jednej
objednávky (z 1 331 na 2 527). Júl 1996 a február 1997 nie sú úplné mesiace, lebo
dáta začínajú 4. 7. 1996 a končia 12. 2. 1997. Prepad vo februári preto neznamená
pokles predaja a tieto dva body sa nedajú porovnávať s ostatnými mesiacmi.

---

## Graf 2 – Ktoré kategórie produktov prinášajú najväčšie tržby?

Typ grafu: stĺpcový, zoradený od najvyšších tržieb (porovnanie veľkosti medzi
kategóriami). V pgAdmin Graph Visualiser: *Bar Chart*, os X = `category_name`,
os Y = `revenue`.

```sql
SELECT category_name, product_count, total_quantity, revenue, revenue_share_pct
FROM dbt_reporting.rpt_sales_by_category
ORDER BY revenue DESC;
```

![Tržby podľa kategórií produktov](grafy/graf2_trzby_podla_kategorii.png)

| category_name | product_count | total_quantity | revenue | revenue_share_pct |
|---|---:|---:|---:|---:|
| Beverages | 12 | 2 289 | 99 464,50 | 25,7 |
| Dairy Products | 10 | 2 601 | 69 921,00 | 18,1 |
| Confections | 13 | 2 110 | 54 909,16 | 14,2 |
| Meat/Poultry | 6 | 1 288 | 51 676,52 | 13,4 |
| Condiments | 12 | 1 383 | 35 071,60 | 9,1 |
| Seafood | 12 | 1 445 | 29 652,30 | 7,7 |
| Produce | 5 | 715 | 23 401,40 | 6,1 |
| Grains/Cereals | 7 | 912 | 22 327,75 | 5,8 |

**Interpretácia.** Najviac tržieb prinášajú nápoje (Beverages): 99 464,50, teda
viac ako štvrtinu všetkých tržieb (25,7 %). Nasledujú mliečne výrobky (Dairy
Products, 18,1 %) a cukrovinky (Confections, 14,2 %). Štyri najsilnejšie kategórie
tvoria spolu 71,4 % tržieb, najslabšie sú Produce (6,1 %) a Grains/Cereals (5,8 %).
Poradie podľa tržieb nie je rovnaké ako poradie podľa predaných kusov. Mliečnych
výrobkov sa predalo najviac (2 601 kusov oproti 2 289 kusom nápojov), nápoje však
majú vyššiu priemernú cenu za kus (43,45 oproti 26,88). Podobne kategória
Meat/Poultry má iba 6 produktov a 1 288 predaných kusov, no pri priemernej cene
40,12 za kus je v tržbách štvrtá.

---

## Graf 3 – Z ktorých krajín sú zákazníci s najvyššími tržbami?

Typ grafu: stĺpcový, zoradený od najvyšších tržieb, desať najsilnejších krajín.
V pgAdmin Graph Visualiser: *Bar Chart*, os X = `country_name`, os Y = `revenue`.

```sql
SELECT country_name, customer_count, order_count, revenue,
       avg_order_value, revenue_share_pct
FROM dbt_reporting.rpt_sales_by_country
ORDER BY revenue DESC
LIMIT 10;
```

![Desať krajín s najvyššími tržbami](grafy/graf3_trzby_podla_krajin.png)

| country_name | customer_count | order_count | revenue | avg_order_value | revenue_share_pct |
|---|---:|---:|---:|---:|---:|
| USA | 8 | 29 | 69 611,75 | 2 400,41 | 18,0 |
| Austria | 2 | 13 | 51 671,96 | 3 974,77 | 13,4 |
| Germany | 9 | 25 | 47 241,82 | 1 889,67 | 12,2 |
| Brazil | 9 | 19 | 40 215,25 | 2 116,59 | 10,4 |
| Canada | 2 | 9 | 31 326,35 | 3 480,71 | 8,1 |
| France | 7 | 18 | 29 549,15 | 1 641,62 | 7,6 |
| Denmark | 2 | 4 | 17 870,85 | 4 467,71 | 4,6 |
| UK | 6 | 12 | 16 695,79 | 1 391,32 | 4,3 |
| Ireland | 1 | 6 | 15 391,02 | 2 565,17 | 4,0 |
| Venezuela | 4 | 9 | 13 556,28 | 1 506,25 | 3,5 |

**Interpretácia.** Objednávky prišli od zákazníkov z 21 krajín; graf ukazuje desať
krajín s najvyššími tržbami, ktoré spolu tvoria 86,2 % všetkých tržieb. Najväčším
trhom sú USA (69 611,75; 18,0 %), nasleduje Rakúsko (13,4 %), Nemecko (12,2 %)
a Brazília (10,4 %). Tieto štyri krajiny dávajú 54,0 % tržieb. Rakúsko je druhé,
hoci z neho objednávali len 2 zákazníci v 13 objednávkach: priemerná objednávka tam
má hodnotu 3 974,77, kým v Nemecku (9 zákazníkov, 25 objednávok) 1 889,67. Tržby
z Rakúska, Kanady a Dánska teda stoja na dvoch zákazníkoch v každej krajine, takže
strata jediného odberateľa by sa v nich prejavila výrazne.
