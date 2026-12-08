# ============================================================
# PWHL Player Archetype Clustering
# Data Acquisition and Preprocessing
# ============================================================
# Data source: Official PWHL statistics via HockeyTech API
# https://lscluster.hockeytech.com/feed/index.php
# Date retrieved: December 7, 2026
# ============================================================


# Load packages

library(httr)
library(jsonlite)
library(dplyr)


# Retrieve available PWHL seasons

base_url <- "https://lscluster.hockeytech.com/feed/index.php"

response <- GET(
  base_url,
  query = list(
    feed = "modulekit",
    view = "seasons",
    key = "446521baf8c38984",
    client_code = "pwhl"
  )
)

stop_for_status(response)

raw <- content(response, "text", encoding = "UTF-8")

seasons <- fromJSON(raw)$SiteKit$Seasons

View(seasons)


# Player stats

get_pwhl_stats <- function(season_id, position = "skaters") {

  pages <- list()
  offset <- 0

  repeat {

    response <- GET(
      base_url,
      query = list(
        feed = "statviewfeed",
        view = "players",
        season = season_id,
        team = "all",
        position = position,
        rookies = 0,
        statsType = ifelse(
          position == "goalies", "expanded", "standard"
        ),
        site_id = 2,
        first = offset,
        limit = 100,
        sort = ifelse(
          position == "goalies", "gaa", "points"
        ),
        league_id = 1,
        lang = "en",
        division = -1,
        key = "694cfeed58c932ee",
        client_code = "pwhl",
        callback = "angular.callbacks._6"
      )
    )

    stop_for_status(response)

    # Extract and clean JSONP response
    txt <- content(response, "text", encoding = "UTF-8")
    txt <- sub("^[^(]*\\(", "", txt)
    txt <- sub("\\);?\\s*$", "", txt)

    data <- fromJSON(txt, simplifyVector = FALSE)
    rows <- data[[1]]$sections[[1]]$data

    # Stop when no additional records are available
    if (length(rows) == 0) break

    page <- bind_rows(lapply(rows, function(x) x$row))

    # Prevent duplicate pages
    if (
      length(pages) > 0 &&
      identical(page, pages[[length(pages)]])
    ) {
      stop("API returned a repeated page")
    }

    pages[[length(pages) + 1]] <- page

    if (length(rows) < 100) break

    offset <- offset + 100

    # Limit frequency of API requests
    Sys.sleep(0.5)
  }

  # Combine pages and assign season identifier
  result <- bind_rows(pages)
  result$season_id <- rep(season_id, nrow(result))

  return(result)
}


# Test for 25/26 season

skaters <- get_pwhl_stats(8, "skaters")
goalies <- get_pwhl_stats(8, "goalies")

# Inspect datasets
View(skaters)
View(goalies)

# Verify number of observations
nrow(skaters)
nrow(goalies)

# Inspect available variables
colnames(skaters)
colnames(goalies)


# All reg season 

# identifiers:
# 1  = 2024
# 5  = 2024-25
# 8  = 2025-26
# 11 = 2026-27

season_ids <- c(1, 5, 8, 11)

# Retrieve skater statistics
skaters_all <- bind_rows(
  lapply(season_ids, function(id) {
    get_pwhl_stats(id, "skaters")
  })
)

# Retrieve goaltender statistics
goalies_all <- bind_rows(
  lapply(season_ids, function(id) {
    get_pwhl_stats(id, "goalies")
  })
)


# labels

season_lookup <- data.frame(
  season_id = c(1, 5, 8, 11),
  season = c("2024", "2024-25", "2025-26", "2026-27")
)

skaters_all <- left_join(
  skaters_all,
  season_lookup,
  by = "season_id"
)

goalies_all <- left_join(
  goalies_all,
  season_lookup,
  by = "season_id"
)


# export

output_dir <- "~/Desktop/PWHL_Data"

dir.create(output_dir, showWarnings = FALSE)

write.csv(
  skaters_all,
  file.path(output_dir, "pwhl_skaters.csv"),
  row.names = FALSE
)

write.csv(
  goalies_all,
  file.path(output_dir, "pwhl_goalies.csv"),
  row.names = FALSE
)


# import 

# Goaltenders are excluded from clustering because their
# performance metrics differ from those of skaters.

skaters <- read.csv(
  file.path(output_dir, "pwhl_skaters.csv")
)


# filtering

# Inclusion criteria:
# - Minimum of 10 games played per season
# - Completed regular seasons only
#
# Exclusion criteria:
# - Goaltenders
# - Preseason and playoff statistics
# - Ongoing 2026-27 regular season
# - Observations with missing selected variables

clustering_data <- skaters %>%
  filter(
    games_played >= 10,
    season_id %in% c(1, 5, 8)
  ) %>%
  mutate(
    goals_per_game = goals / games_played,
    assists_per_game = assists / games_played,
    shots_per_game = shots / games_played,
    blocks_per_game = shots_blocked_by_player / games_played,
    pp_points_per_game =
      (power_play_goals + power_play_assists) / games_played
  ) %>%
  select(
    # metadata
    player_id,
    name,
    position,
    team_code,
    season,

    # features
    goals_per_game,
    assists_per_game,
    shots_per_game,
    shooting_percentage,
    blocks_per_game,
    penalty_minutes_per_game,
    pp_points_per_game
  ) %>%
  na.omit()

View(clustering_data)


# Export 

write.csv(
  clustering_data,
  file.path(output_dir, "clustering_data.csv"),
  row.names = FALSE
)
