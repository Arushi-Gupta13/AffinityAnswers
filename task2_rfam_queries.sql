-- Task 2: SQL Queries for Rfam Database
-- Database: https://docs.rfam.org/en/latest/database.html

-- ============================================================================
-- Question 2a: How many types of tigers can be found in the taxonomy table?
--              What is the "ncbi_id" of the Sumatran Tiger?
-- ============================================================================

-- Count total types of tigers in taxonomy table
SELECT COUNT(*) AS total_tiger_types
FROM taxonomy
WHERE species LIKE '%tiger%' OR species LIKE '%Panthera tigris%';

-- Find all tiger types with their details
SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE species LIKE '%tiger%' OR species LIKE '%Panthera tigris%'
ORDER BY species;

-- Find the ncbi_id of Sumatran Tiger (biological name: Panthera tigris sumatrae)
SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE species LIKE '%Panthera tigris sumatrae%' 
   OR species LIKE '%tigris sumatrae%'
   OR (species LIKE '%tigris%' AND common_name LIKE '%Sumatran%');

-- Alternative query if the exact species name format differs
SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE LOWER(species) LIKE '%tigris%sumatrae%'
   OR LOWER(common_name) LIKE '%sumatran%tiger%';

-- ============================================================================
-- Question 2b: Find all the columns that can be used to connect the tables
-- ============================================================================

-- This query examines the database schema to find foreign key relationships
-- Common connection columns in Rfam database:

-- 1. taxonomy table connections:
--    - ncbi_id: connects to rfamseq.ncbi_id
--    - species: can be used for text-based joins

-- 2. rfamseq table connections:
--    - ncbi_id: connects to taxonomy.ncbi_id
--    - rfamseq_acc: connects to other tables

-- 3. family table connections:
--    - rfam_acc: primary key, connects to many tables
--    - rfam_id: alternative identifier

-- 4. full_region table connections:
--    - rfamseq_acc: connects to rfamseq.rfamseq_acc
--    - rfam_acc: connects to family.rfam_acc

-- Query to find common column names across tables (if information_schema is available):
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'Rfam'
  AND COLUMN_NAME IN ('ncbi_id', 'rfam_acc', 'rfam_id', 'rfamseq_acc', 'species')
ORDER BY COLUMN_NAME, TABLE_NAME;

-- Key connection columns:
-- - ncbi_id: taxonomy <-> rfamseq
-- - rfam_acc: family <-> full_region, family <-> other family-related tables
-- - rfamseq_acc: rfamseq <-> full_region
-- - species: taxonomy (for text-based matching)

-- ============================================================================
-- Question 2c: Which type of rice has the longest DNA sequence?
-- ============================================================================

SELECT 
    t.species,
    t.common_name,
    MAX(r.length) AS max_sequence_length
FROM rfamseq r
JOIN taxonomy t ON r.ncbi_id = t.ncbi_id
WHERE t.species LIKE '%Oryza%'  -- Oryza is the genus for rice
   OR t.common_name LIKE '%rice%'
GROUP BY t.species, t.common_name
ORDER BY max_sequence_length DESC
LIMIT 1;

-- Alternative query if we want to see all rice types sorted by length:
SELECT 
    t.species,
    t.common_name,
    MAX(r.length) AS max_sequence_length,
    r.rfamseq_acc
FROM rfamseq r
JOIN taxonomy t ON r.ncbi_id = t.ncbi_id
WHERE t.species LIKE '%Oryza%'
   OR t.common_name LIKE '%rice%'
GROUP BY t.species, t.common_name, r.rfamseq_acc
ORDER BY max_sequence_length DESC;

-- ============================================================================
-- Question 2d: Paginate family names and longest DNA sequence lengths
--             (9th page, 15 results per page, only families with length > 1,000,000)
-- ============================================================================

-- We need: family accession ID (rfam_acc), family name, and maximum length
-- Only families with DNA sequence lengths > 1,000,000
-- Sorted by length descending
-- Page 9 with 15 results per page = skip first 8*15 = 120 results, return next 15

SELECT 
    f.rfam_acc AS family_accession_id,
    f.rfam_id AS family_name,
    MAX(fr.seq_start - fr.seq_end + 1) AS max_sequence_length
FROM family f
JOIN full_region fr ON f.rfam_acc = fr.rfam_acc
GROUP BY f.rfam_acc, f.rfam_id
HAVING MAX(ABS(fr.seq_end - fr.seq_start) + 1) > 1000000
ORDER BY max_sequence_length DESC
LIMIT 15 OFFSET 120;

-- Note: The actual length calculation depends on the schema
-- If full_region stores length directly:
SELECT 
    f.rfam_acc AS family_accession_id,
    f.rfam_id AS family_name,
    MAX(fr.length) AS max_sequence_length
FROM family f
JOIN full_region fr ON f.rfam_acc = fr.rfam_acc
WHERE fr.length > 1000000
GROUP BY f.rfam_acc, f.rfam_id
ORDER BY max_sequence_length DESC
LIMIT 15 OFFSET 120;

-- Alternative if we need to join with rfamseq to get actual sequence length:
SELECT 
    f.rfam_acc AS family_accession_id,
    f.rfam_id AS family_name,
    MAX(rs.length) AS max_sequence_length
FROM family f
JOIN full_region fr ON f.rfam_acc = fr.rfam_acc
JOIN rfamseq rs ON fr.rfamseq_acc = rs.rfamseq_acc
GROUP BY f.rfam_acc, f.rfam_id
HAVING MAX(rs.length) > 1000000
ORDER BY max_sequence_length DESC
LIMIT 15 OFFSET 120;

