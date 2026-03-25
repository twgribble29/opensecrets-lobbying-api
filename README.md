---
title: opensecrets-lobbying-api
sdk: docker
app_port: 7860
---

# OpenSecrets Lobbying API

A REST API built with Python + FastAPI serving OpenSecrets lobbying data (1998–2018).
Data sourced from the [OpenSecrets](https://www.opensecrets.org/) lobbying database.

## Endpoints

### `GET /healthz`
Health check — verify the API is running.
```
curl -s https://tygribble-opensecrets-lobbying-api.hf.space/healthz
```

---

### `GET /lobbyists?year=2016`
Returns the number of unique lobbyists registered in a given year.

**Parameters:**
- `year` (integer, 1998–2018) — the year to query

**Example:**
```
curl -s "https://tygribble-opensecrets-lobbying-api.hf.space/lobbyists?year=2007"
```
**Response:**
```json
{"year": 2007, "unique_lobbyists": 15121}
```

---

### `GET /search?name=SMITH`
Search for lobbyists by name (case-insensitive partial match).

**Parameters:**
- `name` (string) — partial name to search
- `limit` (integer, default 20, max 100) — max results

**Example:**
```
curl -s "https://tygribble-opensecrets-lobbying-api.hf.space/search?name=SMITH&limit=5"
```

---

### `GET /firms?year=2016`
Returns top lobbying firms and their clients for a given year, ordered by spending.

**Parameters:**
- `year` (integer, 1998–2018) — the year to query
- `limit` (integer, default 20, max 100) — max results

**Example:**
```
curl -s "https://tygribble-opensecrets-lobbying-api.hf.space/firms?year=2016&limit=10"
```

---

## Reflection

This API was built using Python's `FastAPI` framework to expose OpenSecrets lobbying
data via HTTP endpoints. The SQLite database was pre-processed to retain only the
fields needed for each endpoint, reducing the file size from ~550MB to ~53MB. The
API was containerized using Docker and deployed to a Hugging Face Space, which
provides free hosting for Docker-based services. Endpoints were tested locally using
`curl` before deployment, and the `/healthz` check was used to confirm the container
came up correctly after each push.
