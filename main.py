"""OpenSecrets Lobbying API — main.py"""

import sqlite3
from contextlib import contextmanager

from fastapi import FastAPI, HTTPException, Query

DB_PATH = "opensecrets_api.sqlite"

app = FastAPI(
    title="OpenSecrets Lobbying API",
    description="Query OpenSecrets lobbying data (1998-2018)",
)


@contextmanager
def get_con():
    con = sqlite3.connect(DB_PATH)
    con.row_factory = sqlite3.Row
    try:
        yield con
    finally:
        con.close()


@app.get("/")
def root():
    return {"status": "ok", "docs": "/docs"}


@app.get("/healthz")
def healthz():
    return {"status": "ok", "message": "OpenSecrets Lobbying API is running"}


@app.get("/lobbyists")
def lobbyists(year: int = Query(default=2016, ge=1998, le=2018)):
    with get_con() as con:
        row = con.execute(
            "SELECT COUNT(DISTINCT Lobbyist_id) AS unique_lobbyists FROM lobbyists WHERE Year = ?",
            (year,),
        ).fetchone()
    return {"year": year, "unique_lobbyists": row["unique_lobbyists"]}


@app.get("/search")
def search(
    name: str = Query(default="SMITH"),
    limit: int = Query(default=20, ge=1, le=100),
):
    with get_con() as con:
        rows = con.execute(
            """
            SELECT DISTINCT Lobbyist, Lobbyist_id, Year
            FROM lobbyists
            WHERE UPPER(Lobbyist) LIKE UPPER(?)
            ORDER BY Year DESC
            LIMIT ?
            """,
            (f"%{name}%", limit),
        ).fetchall()
    results = [dict(r) for r in rows]
    return {"query": name, "count": len(results), "results": results}


@app.get("/firms")
def firms(
    year: int = Query(default=2016, ge=1998, le=2018),
    limit: int = Query(default=20, ge=1, le=100),
):
    with get_con() as con:
        rows = con.execute(
            """
            SELECT Registrant_raw AS firm, Client_raw AS client, Amount
            FROM lobbying
            WHERE Year = ?
            ORDER BY Amount DESC
            LIMIT ?
            """,
            (year, limit),
        ).fetchall()
    results = [dict(r) for r in rows]
    return {"year": year, "count": len(results), "results": results}
