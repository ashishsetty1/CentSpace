PRAGMA foreign_keys = ON;

CREATE VIEW IF NOT EXISTS view_collection_summary AS
SELECT
    co.col_collectionID,
    co.col_name,
    COUNT(mc.mc_itemID) AS owned_count
FROM collection co
LEFT JOIN my_collection mc
    ON co.col_collectionID = mc.mc_collectionID
GROUP BY co.col_collectionID, co.col_name;

CREATE TABLE IF NOT EXISTS price_audit (
    audit_id INTEGER PRIMARY KEY,
    mc_itemID INTEGER NOT NULL,
    old_price NUMERIC,
    new_price NUMERIC,
    changed_on TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER IF NOT EXISTS trg_price_audit
AFTER UPDATE OF mc_price ON my_collection
FOR EACH ROW
WHEN OLD.mc_price IS NOT NEW.mc_price
BEGIN
    INSERT INTO price_audit (
        mc_itemID,
        old_price,
        new_price
    )
    VALUES (
        OLD.mc_itemID,
        OLD.mc_price,
        NEW.mc_price
    );
END;