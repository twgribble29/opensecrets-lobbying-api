# ══════════════════════════════════════════════════════════════════
# OpenSecrets Lobbying API — plumber.R
# ══════════════════════════════════════════════════════════════════

library(plumber)
library(DBI)
library(RSQLite)

# ── Database connection helper ─────────────────────────────────────
get_con <- function() {
  dbConnect(RSQLite::SQLite(), "opensecrets_api.sqlite")
}

#* @apiTitle OpenSecrets Lobbying API
#* @apiDescription Query OpenSecrets lobbying data (1998-2018)

# ── Health check ───────────────────────────────────────────────────
#* @get /healthz
function() {
  list(status = "ok", message = "OpenSecrets Lobbying API is running")
}

# ── Unique lobbyist count by year ──────────────────────────────────
#* @param year The year to query (1998-2018)
#* @get /lobbyists
function(year = 2016) {
  year <- as.integer(year)
  if (is.na(year) || year < 1998 || year > 2018) {
    stop("year must be an integer between 1998 and 2018")
  }
  con <- get_con()
  on.exit(dbDisconnect(con))
  result <- dbGetQuery(con, sprintf("
    SELECT COUNT(DISTINCT Lobbyist_id) AS unique_lobbyists
    FROM lobbyists
    WHERE Year = %d
  ", year))
  list(year = year, unique_lobbyists = result$unique_lobbyists[1])
}

# ── Lobbyist name search ───────────────────────────────────────────
#* @param name Partial lobbyist name to search (case-insensitive)
#* @param limit Max results to return (default 20)
#* @get /search
function(name = "SMITH", limit = 20) {
  limit <- min(as.integer(limit), 100)  # cap at 100
  con <- get_con()
  on.exit(dbDisconnect(con))
  result <- dbGetQuery(con, sprintf("
    SELECT DISTINCT Lobbyist, Lobbyist_id, Year
    FROM lobbyists
    WHERE UPPER(Lobbyist) LIKE UPPER('%%%s%%')
    ORDER BY Year DESC
    LIMIT %d
  ", name, limit))
  list(query = name, count = nrow(result), results = result)
}

# ── Lobbying firms/clients by year ─────────────────────────────────
#* @param year The year to query (1998-2018)
#* @param limit Max results to return (default 20)
#* @get /firms
function(year = 2016, limit = 20) {
  year  <- as.integer(year)
  limit <- min(as.integer(limit), 100)
  if (is.na(year) || year < 1998 || year > 2018) {
    stop("year must be an integer between 1998 and 2018")
  }
  con <- get_con()
  on.exit(dbDisconnect(con))
  result <- dbGetQuery(con, sprintf("
    SELECT Registrant_raw AS firm, Client_raw AS client, Amount
    FROM lobbying
    WHERE Year = %d
    ORDER BY Amount DESC
    LIMIT %d
  ", year, limit))
  list(year = year, count = nrow(result), results = result)
}
