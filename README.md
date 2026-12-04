# data-assignment-3
An analysis of technological growth rates on GDP growth in developed and non-developed countries, 1970-1999. 
# ECON 388 Data Assignment 3

This project examines the relationship between technology growth and real GDP
per capita growth across countries from 1970 to 1999.

- `chat.dta` — Technology data from Comin and Hobijn’s Cross-country Historical
  Adoption of Technology dataset. Source: https://data.nber.org/data-appendix/w15319/
- `pwt1001.dta` — Real GDP, population, and human capital data from Penn World
  Table 10.01. Source: https://doi.org/10.34894/QT5BCC
- `dataassignemt3.do` — Stata code that merges the datasets, calculates growth rates,
  and produces the regression and group comparisons.

To reproduce the analysis, download and extract the repository, set Stata’s
working directory to the extracted folder, and run `do analysis.do`.
