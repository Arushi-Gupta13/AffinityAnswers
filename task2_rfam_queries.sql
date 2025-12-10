SELECT COUNT(*) AS total_tiger_types
FROM taxonomy
WHERE species LIKE '%tiger%' OR species LIKE '%Panthera tigris%';

SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE species LIKE '%tiger%' OR species LIKE '%Panthera tigris%'
ORDER BY species;

SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE species LIKE '%Panthera tigris sumatrae%' 
   OR species LIKE '%tigris sumatrae%'
   OR (species LIKE '%tigris%' AND common_name LIKE '%Sumatran%');

SELECT ncbi_id, species, common_name
FROM taxonomy
WHERE LOWER(species) LIKE '%tigris%sumatrae%'
   OR LOWER(common_name) LIKE '%sumatran%tiger%';

SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'Rfam'
  AND COLUMN_NAME IN ('ncbi_id', 'rfam_acc', 'rfam_id', 'rfamseq_acc', 'species')
ORDER BY COLUMN_NAME, TABLE_NAME;

SELECT 
    t.species,
    t.common_name,
    MAX(r.length) AS max_sequence_length
FROM rfamseq r
JOIN taxonomy t ON r.ncbi_id = t.ncbi_id
WHERE t.species LIKE '%Oryza%'
   OR t.common_name LIKE '%rice%'
GROUP BY t.species, t.common_name
ORDER BY max_sequence_length DESC
LIMIT 1;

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
