
R version 4.4.1 (2024-06-14) -- "Race for Your Life"
Copyright (C) 2024 The R Foundation for Statistical Computing
Platform: aarch64-apple-darwin20

R is free software and comes with ABSOLUTELY NO WARRANTY.
You are welcome to redistribute it under certain conditions.
Type 'license()' or 'licence()' for distribution details.

  Natural language support but running in an English locale

R is a collaborative project with many contributors.
Type 'contributors()' for more information and
'citation()' on how to cite R or R packages in publications.

Type 'demo()' for some demos, 'help()' for on-line help, or
'help.start()' for an HTML browser interface to help.
Type 'q()' to quit R.

[R.app GUI 1.80 (8416) aarch64-apple-darwin20]

[Workspace restored from /Users/seazerwu/.RData]
[History restored from /Users/seazerwu/.Rapp.history]

> library(httr)
Warning message:
package ‘httr’ was built under R version 4.4.3 
> library(jsonlite)
> library(dplyr)

Attaching package: ‘dplyr’

The following objects are masked from ‘package:stats’:

    filter, lag

The following objects are masked from ‘package:base’:

    intersect, setdiff, setequal, union

Warning message:
package ‘dplyr’ was built under R version 4.4.3 
> base_url <- "https://lscluster.hockeytech.com/feed/index.php"
> 
> response <- GET(
+   base_url,
+   query = list(
+     feed = "modulekit",
+     view = "seasons",
+     key = "446521baf8c38984",
+     client_code = "pwhl"
+   )
+ )
> 
> stop_for_status(response)
> 
> raw <- content(response, "text", encoding = "UTF-8")
> 
> print(raw)
[1] "{\"SiteKit\":{\"Parameters\":{\"feed\":\"modulekit\",\"view\":\"seasons\",\"key\":\"446521baf8c38984\",\"client_code\":\"pwhl\",\"league_id\":\"1\",\"season_id\":\"11\"},\"Seasons\":[{\"season_id\":\"11\",\"season_name\":\"2026-27 Regular Season\",\"shortname\":\"2026-27 Reg\",\"career\":\"1\",\"playoff\":\"0\",\"start_date\":\"2026-12-04\",\"end_date\":\"2027-04-19\"},{\"season_id\":\"10\",\"season_name\":\"2026-27 Pre-Season\",\"shortname\":\"2026-27 Pre-Season\",\"career\":\"0\",\"playoff\":\"0\",\"start_date\":\"2026-10-01\",\"end_date\":\"2026-11-30\"},{\"season_id\":\"9\",\"season_name\":\"2026 Playoffs\",\"shortname\":\"2026 Playoffs\",\"career\":\"1\",\"playoff\":\"1\",\"start_date\":\"2026-04-28\",\"end_date\":\"2026-05-28\"},{\"season_id\":\"8\",\"season_name\":\"2025-26 Regular Season\",\"shortname\":\"2025-26 Reg\",\"career\":\"1\",\"playoff\":\"0\",\"start_date\":\"2025-11-21\",\"end_date\":\"2026-04-27\"},{\"season_id\":\"7\",\"season_name\":\"2025-26 Preseason\",\"shortname\":\"2025-26 Preseason\",\"career\":\"0\",\"playoff\":\"0\",\"start_date\":\"2025-06-01\",\"end_date\":\"2025-11-19\"},{\"season_id\":\"6\",\"season_name\":\"2025 Playoffs\",\"shortname\":\"2025 Playoffs\",\"career\":\"1\",\"playoff\":\"1\",\"start_date\":\"2025-05-06\",\"end_date\":\"2025-06-03\"},{\"season_id\":\"5\",\"season_name\":\"2024-25 Regular Season\",\"shortname\":\"2024-25 Reg\",\"career\":\"1\",\"playoff\":\"0\",\"start_date\":\"2024-11-25\",\"end_date\":\"2025-05-05\"},{\"season_id\":\"4\",\"season_name\":\"2024-25 Preseason\",\"shortname\":\"2024-25 Preseason\",\"career\":\"0\",\"playoff\":\"0\",\"start_date\":\"2024-11-01\",\"end_date\":\"2024-11-29\"},{\"season_id\":\"3\",\"season_name\":\"2024 Playoffs\",\"shortname\":\"2024 Playoffs\",\"career\":\"1\",\"playoff\":\"1\",\"start_date\":\"2024-05-06\",\"end_date\":\"2024-06-10\"},{\"season_id\":\"1\",\"season_name\":\"2024 Regular Season\",\"shortname\":\"2024 Reg\",\"career\":\"1\",\"playoff\":\"0\",\"start_date\":\"2024-01-01\",\"end_date\":\"2024-05-27\"},{\"season_id\":\"2\",\"season_name\":\"2024 Preseason\",\"shortname\":\"2024 Preseason\",\"career\":\"0\",\"playoff\":\"0\",\"start_date\":\"2023-11-01\",\"end_date\":\"2023-12-31\"}],\"Copyright\":{\"required_copyright\":\"Official statistics provided by Professional Women's Hockey League\",\"required_link\":\"http:\\/\\/leaguestat.com\",\"powered_by\":\"Powered by HockeyTech.com\",\"powered_by_url\":\"http:\\/\\/hockeytech.com\"}}}"
> seasons <- fromJSON(raw)$SiteKit$Seasons
> 
> View(seasons)
> get_pwhl_stats <- function(season_id, position = "skaters") {
+ 
+   pages <- list()
+   offset <- 0
+ 
+   repeat {
+ 
+     response <- GET(
+       base_url,
+       query = list(
+         feed = "statviewfeed",
+         view = "players",
+         season = season_id,
+         team = "all",
+         position = position,
+         rookies = 0,
+         statsType = ifelse(position == "goalies",
+                            "expanded", "standard"),
+         site_id = 2,
+         first = offset,
+         limit = 100,
+         sort = ifelse(position == "goalies", "gaa", "points"),
+         league_id = 1,
+         lang = "en",
+         division = -1,
+         key = "694cfeed58c932ee",
+         client_code = "pwhl",
+         callback = "angular.callbacks._6"
+       )
+     )
+ 
+     stop_for_status(response)
+ 
+     txt <- content(response, "text", encoding = "UTF-8")
+     txt <- sub("^[^(]*\\(", "", txt)
+     txt <- sub("\\);?\\s*$", "", txt)
+ 
+     data <- fromJSON(txt, simplifyVector = FALSE)
+     rows <- data[[1]]$sections[[1]]$data
+ 
+     if (length(rows) == 0) break
+ 
+     page <- bind_rows(lapply(rows, function(x) x$row))
+ 
+     if (length(pages) > 0 &&
+         identical(page, pages[[length(pages)]])) {
+       stop("API returned a repeated page")
+     }
+ 
+     pages[[length(pages) + 1]] <- page
+ 
+     if (length(rows) < 100) break
+ 
+     offset <- offset + 100
+     Sys.sleep(0.5)
+   }
+ 
+   result <- bind_rows(pages)
+   result$season_id <- rep(season_id, nrow(result))
+ 
+   return(result)
+ }
> skaters <- get_pwhl_stats(8, "skaters")
> goalies <- get_pwhl_stats(8, "goalies")
> 
> View(skaters)
> View(goalies)
> nrow(skaters)
[1] 187
> nrow(goalies)
[1] 20
> 
> colnames(skaters)
 [1] "player_id"                "name"                     "active"                  
 [4] "position"                 "rookie"                   "team_code"               
 [7] "games_played"             "goals"                    "shots"                   
[10] "hits"                     "shots_blocked_by_player"  "ice_time_minutes_seconds"
[13] "shooting_percentage"      "assists"                  "points"                  
[16] "points_per_game"          "plus_minus"               "penalty_minutes"         
[19] "penalty_minutes_per_game" "ice_time_per_game_avg"    "hits_per_game_avg"       
[22] "power_play_goals"         "power_play_assists"       "short_handed_goals"      
[25] "short_handed_assists"     "faceoff_attempts"         "faceoff_wins"            
[28] "faceoff_pct"              "rank"                     "season_id"               
> colnames(goalies)
 [1] "player_id"              "rookie"                 "name"                  
 [4] "active"                 "team_code"              "games_played"          
 [7] "minutes_played"         "shots"                  "save_percentage"       
[10] "goals_against"          "shutouts"               "wins"                  
[13] "losses"                 "shootout_goals_against" "shootout_attempts"     
[16] "shootout_percentage"    "goals_against_average"  "rank"                  
[19] "season_id"             
> season_ids <- c(1, 5, 8, 11)
> 
> skaters_all <- bind_rows(lapply(season_ids, function(id) {
+   get_pwhl_stats(id, "skaters")
+ }))
> 
> goalies_all <- bind_rows(lapply(season_ids, function(id) {
+   get_pwhl_stats(id, "goalies")
+ }))
> season_lookup <- data.frame(
+   season_id = c(1, 5, 8, 11),
+   season = c("2024", "2024-25", "2025-26", "2026-27")
+ )
> 
> skaters_all <- left_join(
+   skaters_all, season_lookup, by = "season_id"
+ )
> 
> goalies_all <- left_join(
+   goalies_all, season_lookup, by = "season_id"
+ )
> dir.create("~/Desktop/PWHL_Data", showWarnings = FALSE)
> 
> write.csv(skaters_all,
+           "~/Desktop/PWHL_Data/pwhl_skaters.csv",
+           row.names = FALSE)
> 
> write.csv(goalies_all,
+           "~/Desktop/PWHL_Data/pwhl_goalies.csv",
+           row.names = FALSE)
> library(dplyr)
> 
> skaters <- read.csv("~/Desktop/PWHL_Data/pwhl_skaters.csv")
> 
> clustering_data <- skaters %>%
+   filter(
+     games_played >= 10,
+     season_id %in% c(1, 5, 8)
+   ) %>%
+   mutate(
+     goals_per_game = goals / games_played,
+     assists_per_game = assists / games_played,
+     shots_per_game = shots / games_played,
+     blocks_per_game = shots_blocked_by_player / games_played,
+     pp_points_per_game = 
+       (power_play_goals + power_play_assists) / games_played
+   ) %>%
+   select(
+     player_id, name, position, team_code, season,
+     goals_per_game,
+     assists_per_game,
+     shots_per_game,
+     shooting_percentage,
+     blocks_per_game,
+     penalty_minutes_per_game,
+     pp_points_per_game
+   ) %>%
+   na.omit()
> 
> View(clustering_data)
> write.csv(
+   clustering_data,
+   "~/Desktop/PWHL_Data/clustering_data.csv",
+   row.names = FALSE
+ )
> 