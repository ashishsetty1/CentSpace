-- CSE 111 Fall 2026 | CentSpace | Checkpoint 2
-- Team: Ashish Setty and James Rodriguez
-- Contributions: TO BE COMPLETED BY TEAM AFTER REVIEW (do not invent percentages).
-- Schema modifications since Checkpoint 1:
-- 1. Corrected malformed commas and foreign key names in the written schema.
-- 2. Used the existing type table (rather than undefined coin_type) and removed
--    the undefined cent.c_designID reference; design mapping is through designtype.
-- 3. Removed type.t_designID UNIQUE to preserve the intended type/design mapping.
-- 4. Fixed collection definition and added my_collection primary/foreign keys.
-- 5. Added grade/color to my_collection to support the documented use case.
-- 6. Added indexes on cent year and owned-coin foreign keys.
-- 7. The Checkpoint 1 slides and specification differ on trait/goal entities;
--    this implementation follows the eight tables explicitly defined in the specs.
-- Statement contributions: team must add actual percentages for each statement.
PRAGMA foreign_keys=ON;
.headers on
.mode column

-- ===== SECTION 1: SIMPLE =====

-- Statement 01: Coins Minted in 1943
-- Explanation: Find reference cents dated 1943, sorted by mint.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT c_centID,c_year,c_mintID FROM cent WHERE c_year=1943 ORDER BY c_mintID;

-- Statement 02: Unique Coin Materials
-- Explanation: List the distinct materials used by reference coins.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT DISTINCT c_material FROM cent ORDER BY c_material;

-- Statement 03: Cents with Errors
-- Explanation: Find cataloged cents with an error description.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT c_centID,c_year,c_error FROM cent WHERE c_error IS NOT NULL;

-- Statement 04: Cent Count by Year Range
-- Explanation: Count reference cents minted before 1960.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT COUNT(*) AS pre_1960_count FROM cent WHERE c_year<1960;

-- Statement 05: Collection Names
-- Explanation: List named collections alphabetically.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT col_collectionID,col_name FROM collection ORDER BY col_name;

-- Statement 06: Add a Collection
-- Explanation: Create a temporary collection to demonstrate a single-row insertion.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
INSERT INTO collection(col_collectionID,col_name,col_description) VALUES (99,'Temporary Review','Created for checkpoint testing');

-- Statement 07: Rename Temporary Collection
-- Explanation: Update the name of the newly inserted temporary collection.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
UPDATE collection SET col_name='Temporary Review Updated' WHERE col_collectionID=99;

-- Statement 08: Remove Temporary Collection
-- Explanation: Delete the temporary collection after its update; no coins reference it.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
DELETE FROM collection WHERE col_collectionID=99;

-- Statement 09: Expensive Acquisitions
-- Explanation: Find owned coin records with purchase prices over 30 dollars.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_itemID,mc_price FROM my_collection WHERE mc_price>30 ORDER BY mc_price DESC;

-- Statement 10: Search Collection Names
-- Explanation: Find collection names containing the word Cents.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT col_name FROM collection WHERE col_name LIKE '%Cents%';

-- ===== SECTION 2: INTERMEDIATE =====

-- Statement 11: Cents and Mints
-- Explanation: Show each reference cent alongside its mint name.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT c.c_centID,c.c_year,m.m_name FROM cent c JOIN mint m ON c.c_mintID=m.m_mintID;

-- Statement 12: Cents and Types
-- Explanation: Show each reference cent and its type name.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT c.c_centID,c.c_year,t.t_name FROM cent c JOIN type t ON c.c_typeID=t.t_typeID;

-- Statement 13: Owned Coins by Collection
-- Explanation: Show the collection name and year for every owned coin.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT co.col_name,c.c_year,mc.mc_grade FROM my_collection mc JOIN collection co ON mc.mc_collectionID=co.col_collectionID JOIN cent c ON mc.mc_centID=c.c_centID;

-- Statement 14: Collection Size
-- Explanation: Count owned records in each collection, including empty collections.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT co.col_name,COUNT(mc.mc_itemID) AS owned_count FROM collection co LEFT JOIN my_collection mc ON co.col_collectionID=mc.mc_collectionID GROUP BY co.col_collectionID,co.col_name;

-- Statement 15: Collection Spending
-- Explanation: Calculate total spending for each collection with more than two owned records.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT co.col_name,ROUND(SUM(mc.mc_price),2) AS total_spent FROM collection co JOIN my_collection mc ON co.col_collectionID=mc.mc_collectionID GROUP BY co.col_collectionID,co.col_name HAVING COUNT(*)>2;

-- Statement 16: Coins Above Average Purchase Price
-- Explanation: Find owned specimens costing more than the overall average.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_itemID,mc_price FROM my_collection WHERE mc_price>(SELECT AVG(mc_price) FROM my_collection);

-- Statement 17: Coins Not Yet Owned
-- Explanation: List reference cents with no corresponding owned records.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT c.c_centID,c.c_year FROM cent c LEFT JOIN my_collection mc ON c.c_centID=mc.mc_centID WHERE mc.mc_itemID IS NULL;

-- Statement 18: Certified Owned Coins
-- Explanation: Show certified acquisitions and their mint marks.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc.mc_itemID,c.c_year,m.m_mark FROM my_collection mc JOIN cent c ON mc.mc_centID=c.c_centID JOIN mint m ON c.c_mintID=m.m_mintID WHERE mc.mc_certified=1;

-- Statement 19: Type Design Associations
-- Explanation: Show the obverse and reverse designs assigned to coin types.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT t.t_name,dt.dt_side,d.d_name FROM designtype dt JOIN type t ON dt.dt_typeID=t.t_typeID JOIN design d ON dt.dt_designID=d.d_designID ORDER BY t.t_name,dt.dt_side;

-- Statement 20: Collection Average Price
-- Explanation: Show the average purchase price by collection.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT co.col_name,ROUND(AVG(mc.mc_price),2) AS avg_price FROM collection co JOIN my_collection mc ON co.col_collectionID=mc.mc_collectionID GROUP BY co.col_collectionID,co.col_name;

-- Statement 21: Increase Low Purchase Price
-- Explanation: Apply a one-dollar correction to owned records with prices below five dollars.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
UPDATE my_collection SET mc_price=mc_price+1 WHERE mc_price<5;

-- ===== SECTION 3: COMPLEX =====

-- Statement 22: Target Coins Not Owned
-- Explanation: Find target coins that do not appear in the owned inventory, using a correlated NOT EXISTS subquery.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT t.t_collectionID,t.t_centID FROM target t WHERE NOT EXISTS (SELECT 1 FROM my_collection mc WHERE mc.mc_centID=t.t_centID AND mc.mc_collectionID=t.t_collectionID);

-- Statement 23: Owned and Targeted Coins
-- Explanation: Find coin IDs that occur in both owned and target tables using INTERSECT.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_centID AS cent_id FROM my_collection INTERSECT SELECT t_centID FROM target;

-- Statement 24: Owned but Not Targeted
-- Explanation: Find coin IDs present in the owned collection but not in target lists using EXCEPT.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_centID AS cent_id FROM my_collection EXCEPT SELECT t_centID FROM target;

-- Statement 25: Owned or Targeted Coins
-- Explanation: Combine unique cent IDs appearing in owned or target lists using UNION.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_centID AS cent_id FROM my_collection UNION SELECT t_centID FROM target;

-- Statement 26: Spending by Mint CTE
-- Explanation: Use a common table expression to total purchase spending by mint.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
WITH mint_spending AS (SELECT m.m_name,SUM(mc.mc_price) AS total_spent FROM my_collection mc JOIN cent c ON mc.mc_centID=c.c_centID JOIN mint m ON c.c_mintID=m.m_mintID GROUP BY m.m_mintID,m.m_name) SELECT m_name,ROUND(total_spent,2) AS total_spent FROM mint_spending ORDER BY total_spent DESC;

-- Statement 27: Rank Expensive Specimens
-- Explanation: Rank owned coins by price within each collection using DENSE_RANK.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_collectionID,mc_itemID,mc_price,DENSE_RANK() OVER (PARTITION BY mc_collectionID ORDER BY mc_price DESC) AS price_rank FROM my_collection;

-- Statement 28: Create Collection Summary View
-- Explanation: Create a view of collection names and their number of owned records.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
CREATE VIEW IF NOT EXISTS view_collection_summary AS SELECT co.col_collectionID,co.col_name,COUNT(mc.mc_itemID) AS owned_count FROM collection co LEFT JOIN my_collection mc ON co.col_collectionID=mc.mc_collectionID GROUP BY co.col_collectionID,co.col_name;

-- Statement 29: Query Collection Summary View
-- Explanation: Read the collection summary view in descending size order.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT col_name,owned_count FROM view_collection_summary ORDER BY owned_count DESC;

-- Statement 30: Purchase Price Categories
-- Explanation: Classify owned coins by price using a CASE expression.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
SELECT mc_itemID,mc_price,CASE WHEN mc_price>=50 THEN 'Premium' WHEN mc_price>=20 THEN 'Midrange' ELSE 'Budget' END AS price_category FROM my_collection;

-- Statement 31: Create Purchase Audit Trigger
-- Explanation: Create an audit trigger that logs price changes for owned specimens.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
CREATE TABLE IF NOT EXISTS price_audit(audit_id INTEGER PRIMARY KEY,mc_itemID INTEGER NOT NULL,old_price NUMERIC,new_price NUMERIC,changed_on TEXT DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER IF NOT EXISTS trg_price_audit AFTER UPDATE OF mc_price ON my_collection FOR EACH ROW WHEN OLD.mc_price IS NOT NEW.mc_price BEGIN INSERT INTO price_audit(mc_itemID,old_price,new_price) VALUES(OLD.mc_itemID,OLD.mc_price,NEW.mc_price); END;

-- Statement 32: Test Purchase Audit Trigger
-- Explanation: Update a specimen purchase price and display the resulting audit entry.
-- Contributions: Ashish __%; James __% (fill in actual work; total 100%).
UPDATE my_collection SET mc_price=mc_price+0.50 WHERE mc_itemID=1;
SELECT audit_id,mc_itemID,old_price,new_price FROM price_audit WHERE mc_itemID=1;
