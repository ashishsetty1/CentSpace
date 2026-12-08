
"""
CentSpace: Interactive SQLite Collection Manager
CSE 111 - Fall 2026
Project Checkpoint 3
Ashish Setty and James Rodriguez
"""

import sqlite3
from pathlib import Path
from datetime import date
from decimal import Decimal, InvalidOperation

DB = Path(__file__).with_name('Checkpoint2-dbase.sqlite3')


# ============================================================
# HELPER FUNCTIONS
# ============================================================

def show(db, sql, params=()):
    """Execute a parameterized query and display formatted results."""

    cur = db.execute(sql, params)
    rows = cur.fetchall()

    if not rows:
        print('No matching records.')
        return

    headers = [c[0] for c in cur.description]

    data = [
        [str(v) if v is not None else '-' for v in row]
        for row in rows
    ]

    widths = [
        max(len(h), *(len(r[i]) for r in data))
        for i, h in enumerate(headers)
    ]

    def line(row):
        return ' | '.join(
            v.ljust(w) for v, w in zip(row, widths)
        )

    print(line(headers))
    print('-+-'.join('-' * w for w in widths))

    for row in data:
        print(line(row))


def integer(prompt, minimum=1, maximum=2147483647):
    """Validate integer input."""

    while True:
        try:
            n = int(input(prompt))

            if minimum <= n <= maximum:
                return n

        except ValueError:
            pass

        print(f'Enter an integer between {minimum} and {maximum}.')


def price(prompt):
    """Validate nonnegative monetary input."""

    while True:
        try:
            n = Decimal(input(prompt))

            if (
                n.is_finite()
                and 0 <= n <= 1000000000
                and n == n.quantize(Decimal('0.01'))
            ):
                return float(n)

        except InvalidOperation:
            pass

        print('Enter a nonnegative price with at most two decimal places.')


def collections(db):
    """Display available collections and request a collection ID."""

    show(db, '''
        SELECT
            col_collectionID AS ID,
            col_name AS Collection
        FROM collection
        ORDER BY 1
    ''')

    return integer('Collection ID: ')


# ============================================================
# OPTION 1: SEARCH CENT DATABASE
# SELECT + MULTI-TABLE JOIN
# ============================================================

def search(db):
    """Filter reference coins by year and optional mint mark."""

    year = integer('Coin year: ', 1, 9999)

    mint = input(
        'Mint mark (P/D/S, blank for all): '
    ).strip().upper()

    show(db, '''
        SELECT
            c.c_centID AS ID,
            c.c_year AS Year,
            m.m_name AS Mint,
            t.t_name AS Type,
            c.c_material AS Material,
            c.c_error AS Error
        FROM cent c
        JOIN mint m
            ON c.c_mintID = m.m_mintID
        JOIN type t
            ON c.c_typeID = t.t_typeID
        WHERE c.c_year = ?
            AND (? = '' OR m.m_mark = ?)
        ORDER BY c.c_centID
    ''', (year, mint, mint))


# ============================================================
# OPTION 2: VIEW PERSONAL COLLECTION
# SELECT + MULTI-TABLE JOIN
# ============================================================

def owned(db):
    """Display owned specimens in a selected collection."""

    cid = collections(db)

    show(db, '''
        SELECT
            mc.mc_itemID AS Item,
            c.c_year AS Year,
            m.m_mark AS Mint,
            t.t_name AS Type,
            mc.mc_grade AS Grade,
            mc.mc_color AS Color,
            mc.mc_certified AS Certified,
            mc.mc_price AS Price
        FROM my_collection mc
        JOIN cent c
            ON mc.mc_centID = c.c_centID
        JOIN mint m
            ON c.c_mintID = m.m_mintID
        JOIN type t
            ON c.c_typeID = t.t_typeID
        WHERE mc.mc_collectionID = ?
        ORDER BY mc.mc_itemID
    ''', (cid,))


# ============================================================
# OPTION 3: VIEW MISSING TARGET COINS
# CORRELATED NOT EXISTS SUBQUERY
# ============================================================

def missing(db):
    """Find target coins not yet owned in a collection."""

    cid = collections(db)

    show(db, '''
        SELECT
            c.c_centID AS ID,
            c.c_year AS Year,
            m.m_name AS Mint,
            t.t_name AS Type
        FROM target g
        JOIN cent c
            ON g.t_centID = c.c_centID
        JOIN mint m
            ON c.c_mintID = m.m_mintID
        JOIN type t
            ON c.c_typeID = t.t_typeID
        WHERE g.t_collectionID = ?
            AND NOT EXISTS (
                SELECT 1
                FROM my_collection mc
                WHERE mc.mc_collectionID = g.t_collectionID
                    AND mc.mc_centID = g.t_centID
            )
        ORDER BY c.c_year
    ''', (cid,))


# ============================================================
# OPTION 4: ADD CENT TO COLLECTION
# PARAMETERIZED INSERT
# ============================================================

def add(db):
    """Insert a new owned specimen into a collection."""

    cid = collections(db)

    coin = integer('Reference coin ID (from search): ')

    grade = input('Grade: ').strip()
    color = input('Color: ').strip()

    certified = integer(
        'Certified (0=no, 1=yes): ', 0, 1
    )

    while True:

        acquired = input(
            'Acquisition date (YYYY-MM-DD, blank for today): '
        ).strip()

        try:
            acquired = (
                date.fromisoformat(acquired).isoformat()
                if acquired
                else date.today().isoformat()
            )

            break

        except ValueError:
            print('Invalid date.')

    cost = price('Purchase price: $')
    notes = input('Notes: ').strip()

    # Automatically commits on success or rolls back on failure.
        with db:
        db.execute('BEGIN IMMEDIATE')

        next_id = db.execute('''
            SELECT COALESCE(MAX(item_id), 0) + 1
            FROM (
                SELECT mc_itemID AS item_id
                FROM my_collection

                UNION ALL

                SELECT mc_itemID AS item_id
                FROM price_audit
            )
        ''').fetchone()[0]

        cur = db.execute('''
            INSERT INTO my_collection (
                mc_itemID,
                mc_centID,
                mc_collectionID,
                mc_grade,
                mc_color,
                mc_certified,
                mc_acquired_on,
                mc_price,
                mc_notes
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', (
            next_id,
            coin,
            cid,
            grade,
            color,
            certified,
            acquired,
            cost,
            notes
        ))
    
    print(f'Coin added. Item ID: {cur.lastrowid}')


# ============================================================
# OPTION 5: UPDATE COIN PURCHASE PRICE
# PARAMETERIZED UPDATE + AUDIT TRIGGER
# ============================================================

def update(db):
    """Update a specimen's purchase price."""

    item = integer('Owned item ID: ')
    cost = price('New purchase price: $')

    # The existing database trigger records the price change.
    with db:

        cur = db.execute('''
            UPDATE my_collection
            SET mc_price = ?
            WHERE mc_itemID = ?
        ''', (cost, item))

    if cur.rowcount:
        print('Price updated.')
    else:
        print('Item not found.')


# ============================================================
# OPTION 6: REMOVE CENT FROM COLLECTION
# PARAMETERIZED DELETE
# ============================================================

def remove(db):
    """Remove an owned specimen after user confirmation."""

    item = integer('Owned item ID to remove: ')

    confirmation = input(
        'Confirm deletion (y/n): '
    ).strip().lower()

    if confirmation != 'y':
        print('Cancelled.')
        return

    with db:

        cur = db.execute('''
            DELETE FROM my_collection
            WHERE mc_itemID = ?
        ''', (item,))

    if cur.rowcount:
        print('Coin removed.')
    else:
        print('Item not found.')


# ============================================================
# OPTION 7: VIEW COLLECTION SUMMARY
# SQL VIEW + AGGREGATION
# ============================================================

def summary(db):
    """Display collection sizes using the summary view."""

    minimum = integer(
        'Minimum owned count (0 for all): ', 0
    )

    show(db, '''
        SELECT
            col_collectionID AS ID,
            col_name AS Collection,
            owned_count AS Owned
        FROM view_collection_summary
        WHERE owned_count >= ?
        ORDER BY owned_count DESC, ID
    ''', (minimum,))


# ============================================================
# OPTION 8: VIEW COLLECTION SPENDING
# COMMON TABLE EXPRESSION + AGGREGATION
# ============================================================

def spending(db):
    """Calculate total acquisition spending by collection."""

    minimum = price('Minimum total spending: $')

    show(db, '''
        WITH totals AS (
            SELECT
                co.col_collectionID AS ID,
                co.col_name AS Collection,
                COUNT(mc.mc_itemID) AS Owned,
                COALESCE(SUM(mc.mc_price), 0) AS Total
            FROM collection co
            LEFT JOIN my_collection mc
                ON co.col_collectionID = mc.mc_collectionID
            GROUP BY
                co.col_collectionID,
                co.col_name
        )
        SELECT
            ID,
            Collection,
            Owned,
            ROUND(Total, 2) AS Spending
        FROM totals
        WHERE Total >= ?
        ORDER BY Total DESC, ID
    ''', (minimum,))


# ============================================================
# OPTION 9: RANK COINS BY PURCHASE PRICE
# WINDOW FUNCTION + CTE
# ============================================================

def ranking(db):
    """Rank owned specimens by purchase price."""

    cid = collections(db)

    limit = integer('Maximum price rank: ')

    show(db, '''
        WITH ranked AS (
            SELECT
                mc.mc_itemID AS Item,
                c.c_year AS Year,
                mc.mc_price AS Price,
                DENSE_RANK() OVER (
                    ORDER BY mc.mc_price DESC
                ) AS Rank
            FROM my_collection mc
            JOIN cent c
                ON mc.mc_centID = c.c_centID
            WHERE mc.mc_collectionID = ?
                AND mc.mc_price IS NOT NULL
        )
        SELECT *
        FROM ranked
        WHERE Rank <= ?
        ORDER BY Rank, Item
    ''', (cid, limit))


# ============================================================
# OPTION 10: VIEW PRICE AUDIT HISTORY
# PARAMETERIZED SELECT
# ============================================================

def audit(db):
    """Display historical purchase price modifications."""

    item = integer(
        'Owned item ID (0 for all history): ', 0
    )

    show(db, '''
        SELECT
            audit_id AS ID,
            mc_itemID AS Item,
            old_price AS Old,
            new_price AS New,
            changed_on AS Changed
        FROM price_audit
        WHERE (? = 0 OR mc_itemID = ?)
        ORDER BY audit_id DESC
    ''', (item, item))


# ============================================================
# INTERACTIVE MENU
# ============================================================

MENU = [
    ('Search Cent Database', search),
    ('View Personal Collection', owned),
    ('View Missing Target Coins', missing),
    ('Add Cent to Collection', add),
    ('Update Coin Purchase Price', update),
    ('Remove Cent from Collection', remove),
    ('View Collection Summary', summary),
    ('View Collection Spending', spending),
    ('Rank Coins by Purchase Price', ranking),
    ('View Price Audit History', audit)
]


# ============================================================
# MAIN APPLICATION
# ============================================================

def main():
    """Connect to the database and run the interactive menu."""

    if not DB.is_file():
        print(f'Database not found: {DB}')
        return

    db = sqlite3.connect(DB)

    try:

        # Enforce referential integrity for this connection.
        db.execute('PRAGMA foreign_keys = ON')

        while True:

            print('\n========== CENTSPACE ==========')

            for i, (label, _) in enumerate(MENU, 1):
                print(f'{i}. {label}')

            print('0. Exit')

            choice = integer(
                'Enter your choice: ', 0, len(MENU)
            )

            if choice == 0:
                break

            try:

                MENU[choice - 1][1](db)

            except sqlite3.Error as exc:

                db.rollback()

                print(f'Database operation failed: {exc}')

    except (EOFError, KeyboardInterrupt):

        print('\nExiting CentSpace.')

    finally:

        db.close()


if __name__ == '__main__':
    main()
