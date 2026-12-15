"""Exercise the SQLite engine without opening a user's database."""
from contextlib import closing
import sqlite3


with closing(sqlite3.connect(":memory:")) as db:
    db.execute("CREATE TABLE tasks(id INTEGER PRIMARY KEY, title TEXT NOT NULL)")
    db.execute("INSERT INTO tasks(title) VALUES (?)", ("demo",))
    if db.execute("SELECT title FROM tasks WHERE id = ?", (1,)).fetchone() != ("demo",):
        raise RuntimeError("SQLite round trip failed")
    try:
        db.execute("INSERT INTO tasks(title) VALUES (NULL)")
    except sqlite3.IntegrityError:
        db.rollback()
    else:
        raise RuntimeError("NOT NULL constraint did not reject missing title")
    if db.execute("SELECT count(*) FROM tasks").fetchone() != (0,):
        raise RuntimeError("SQLite rollback failed")
    print(f"SQLite {sqlite3.sqlite_version} passed round trip, constraint and rollback")
