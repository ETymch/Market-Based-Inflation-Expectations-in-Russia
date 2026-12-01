library(tidyverse)
library(httr)

base_url <- "https://iss.moex.com/iss/history/engines/stock/markets/bonds/boards/TQOB/securities/"

bonds <- c(
  "52001"="SU52001RMFS3",
  "52002"="SU52002RMFS1",
  "52003"="SU52003RMFS9",
  "52004"="SU52004RMFS7",
  "52005"="SU52005RMFS4",
  "26224"="SU26224RMFS4",
  "26232"="SU26232RMFS7",
  "26235"="SU26235RMFS0",
  "26211"="SU26211RMFS1",
  "26215"="SU26215RMFS2",
  "26219"="SU26219RMFS4",
  "26228"="SU26228RMFS5",
  "26239"="SU26239RMFS2",
  "26241"="SU26241RMFS8",
  "26244"="SU26244RMFS2"
)

download_bond <- function(bond_code, moex_code){
  
  dir_path <- file.path("data_input", "data_daily", bond_code)
  dir.create(dir_path, showWarnings = FALSE, recursive = TRUE)
  
  i <- 0
  
  repeat {
    
    start_val <- i * 100
    
    if (start_val == 0) {
      link <- paste0(base_url, moex_code, ".csv")
    } else {
      link <- paste0(base_url, moex_code, ".csv?start=", start_val)
    }
    
    file_name <- file.path(dir_path, paste0("ofz_", bond_code, "_", i, ".csv"))
    
    GET(link, write_disk(file_name, overwrite = TRUE),
        config(ssl_verifypeer = 0L)
        )
    
    size <- file.info(file_name)$size
    
    if (size < 1024) {
      file.remove(file_name)
      break
    }
    
    i <- i + 1
  }
  
  cat("Finished:", bond_code, "Downloaded", i, "files\n")
}

for (i in seq_along(bonds)) {
  download_bond(names(bonds)[i], bonds[i])
}
