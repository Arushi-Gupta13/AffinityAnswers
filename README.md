# AffinityAnswers - Coding Assessment Solutions

This repository contains solutions for three coding assessment tasks.

## Task 1: OLX Car Cover Search Scraper

### Description
A Python program that scrapes search results from OLX for "Car Cover" and displays the results (title, description, and price) in a table format.

### Files
- `task1_olx_scraper.py` - Main scraper script

### Requirements
```bash
pip install -r requirements.txt
```

### Usage
```bash
python task1_olx_scraper.py
```

### Note
OLX may use JavaScript to dynamically load content. If the scraper doesn't return results, consider using Selenium for JavaScript-rendered content.

---

## Task 2: Rfam Database SQL Queries

### Description
SQL queries to answer questions about the Rfam database (https://docs.rfam.org/en/latest/database.html).

### Files
- `task2_rfam_queries.sql` - Contains all SQL queries with comments

### Questions Answered

#### 2a) Tigers in Taxonomy Table
- Query to count types of tigers
- Query to find the ncbi_id of Sumatran Tiger (Panthera tigris sumatrae)

#### 2b) Table Connection Columns
- Analysis of columns that connect tables:
  - `ncbi_id`: connects taxonomy ↔ rfamseq
  - `rfam_acc`: connects family ↔ full_region and other family-related tables
  - `rfamseq_acc`: connects rfamseq ↔ full_region
  - `species`: taxonomy (for text-based matching)

#### 2c) Longest DNA Sequence in Rice
- Query to find which type of rice (Oryza genus) has the longest DNA sequence

#### 2d) Paginated Family Query
- Query for 9th page (15 results per page) of families with DNA sequence lengths > 1,000,000
- Returns: family accession ID, family name, and maximum sequence length
- Sorted by length in descending order

### Usage
Connect to the Rfam database and execute the queries from `task2_rfam_queries.sql`.

---

## Task 3: AMFI Data Extraction Script

### Description
A shell script that extracts Scheme Name and Asset Value from AMFI data and saves them in both TSV and JSON formats.

### Files
- `task3_amfi_extract.sh` - Shell script for data extraction

### Usage
```bash
chmod +x task3_amfi_extract.sh
./task3_amfi_extract.sh
```

### Output Files
- `amfi_data.tsv` - Tab-separated values file with Scheme Name and Asset Value
- `amfi_data.json` - JSON format of the same data

### Data Source
URL: https://www.amfiindia.com/spages/NAVAll.txt

---

## Project Structure
```
AffinityAnswers/
├── task1_olx_scraper.py
├── task2_rfam_queries.sql
├── task3_amfi_extract.sh
├── requirements.txt
└── README.md
```

## Author
Solutions prepared for AffinityAnswers coding assessment.

