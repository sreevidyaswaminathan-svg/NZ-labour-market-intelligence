folder <- choose.dir(default = "D:/R CODES")
print(folder)
files <- list.files(
  path = folder,
  pattern = "\\.csv$",
  full.names = TRUE
)
basename(files)
length(files)
print(folder)
list.files(folder, recursive = TRUE)

files <- list.files(
  path = folder,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)

basename(files)
length(files)

hlfs_path <- files[1]

print(hlfs_path)

hlfs <- read.csv(
  hlfs_path,
  colClasses = c(Period = "character")
)

nrow(hlfs)
ncol(hlfs)
dim(hlfs)
names(hlfs)
head(hlfs)

basename(hlfs_path)
unique(hlfs$Subject)

hlfs_path <- files[
  grepl("^hlfs", basename(files), ignore.case = TRUE)
]

print(hlfs_path)
length(hlfs_path)

preview <- read.csv(
  hlfs_path,
  nrows = 5,
  colClasses = c(Period = "character")
)

preview$Subject
preview$Series_reference

zip_file <- file.choose()
unzip(zip_file, list = TRUE)
raw_folder <- "D:/R CODES/Labour_Market_Raw"

dir.create(raw_folder)

unzip(
  zip_file,
  exdir = raw_folder,
  overwrite = FALSE
)

list.files(raw_folder, recursive = TRUE)



raw_files <- list.files(
  raw_folder,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)

basename(raw_files)

hlfs_path <- raw_files[
  grepl("^hlfs", basename(raw_files))
]

print(hlfs_path)

preview <- read.csv(hlfs_path, nrows = 5)

unique(preview$Subject)

preview$Series_reference

hlfs <- read.csv(
  hlfs_path,
  colClasses = c(Period = "character")
)

dim(hlfs)
unique(hlfs$Subject)

names(hlfs)

class(hlfs$Period)
class(hlfs$Data_value)

range(hlfs$Period, na.rm = TRUE)

length(unique(hlfs$Series_reference))

sum(is.na(hlfs$Data_value))

sum(duplicated(
  hlfs[c("Series_reference", "Period")]
))

table(hlfs$STATUS, useNA = "ifany")


table(
  hlfs$STATUS,
  is.na(hlfs$Data_value)
)

missing_pct <- mean(is.na(hlfs$Data_value)) * 100

round(missing_pct, 2)


groups <- unique(hlfs$Group)

grep(
  "unemployment|underutilisation|labour force status|participation|employment rate",
  groups,
  value = TRUE,
  ignore.case = TRUE
)

unique(hlfs$Sex)

unique(hlfs$Seasonally.Adjusted.Trend.Series)

unique(hlfs$Labour.Force.Status)

unique(hlfs$Underutilisation)


selected_groups <- c(
  "Labour Force Status by Sex: Seasonally Adjusted",
  "Underutilisation by Sex: Seasonally Adjusted"
)



hlfs_focus <- subset(
  hlfs,
  Group %in% selected_groups &
    Period >= "2015.03" &
    Period <= "2026.09" &
    Sex %in% c("Male", "Female", "Total Both Sexes")
)


dim(hlfs_focus)

unique(hlfs_focus$Group)

range(hlfs_focus$Period)

table(hlfs_focus$Sex)

metric_col <- grep(
  "Persons.Employed.*Unemployed.*Not.in.Labour.Force",
  names(hlfs_focus),
  value = TRUE
)

latest <- hlfs_focus[
  hlfs_focus$Period == "2026.09" &
    hlfs_focus$Sex == "Total Both Sexes",
  c(
    "Series_reference",
    metric_col,
    "Underutilisation",
    "Data_value",
    "UNITS",
    "MAGNTUDE"
  )
]

View(latest)


hlfs_focus$Metric <- ifelse(
  is.na(hlfs_focus[[metric_col]]),
  hlfs_focus$Underutilisation,
  hlfs_focus[[metric_col]]
)

labour_clean <- data.frame(
  Series_ID = hlfs_focus$Series_reference,
  Quarter = hlfs_focus$Period,
  Sex = hlfs_focus$Sex,
  Metric = hlfs_focus$Metric,
  Value = hlfs_focus$Data_value,
  Unit = hlfs_focus$UNITS,
  Magnitude = hlfs_focus$MAGNTUDE,
  Status = hlfs_focus$STATUS
)

latest_clean <- subset(
  labour_clean,
  Quarter == "2026.09" &
    Sex == "Total Both Sexes"
)

print(latest_clean, row.names = FALSE)

dim(labour_clean)

unique(labour_clean$Metric)

sum(is.na(labour_clean$Metric))


labour_clean$Actual_Value <- ifelse(
  labour_clean$Unit == "Number",
  labour_clean$Value * 10^labour_clean$Magnitude,
  labour_clean$Value
)

rates <- subset(
  labour_clean,
  Sex == "Total Both Sexes" &
    Unit == "Percent"
)

table(rates$Metric)

rates <- rates[
  order(rates$Series_ID, rates$Quarter),
]

rates$Quarterly_Change_PP <- ave(
  rates$Value,
  rates$Series_ID,
  FUN = function(x) c(NA, diff(x))
)

rates$Annual_Change_PP <- ave(
  rates$Value,
  rates$Series_ID,
  FUN = function(x) c(
    rep(NA_real_, 4),
    diff(x, lag = 4)
  )
)


subset(
  rates,
  Quarter == "2026.09",
  select = c(
    Metric,
    Value,
    Quarterly_Change_PP,
    Annual_Change_PP
  )
)


rates$Quarter_Date <- as.Date(
  paste0(
    sub("\\.", "-", rates$Quarter),
    "-01"
  )
)


unemployment <- subset(
  rates,
  Metric == "Unemployment Rate"
)

underutilisation <- subset(
  rates,
  Metric == "Underutilisation rate"
)

plot(
  unemployment$Quarter_Date,
  unemployment$Value,
  type = "l",
  col = "steelblue",
  lwd = 2,
  ylim = c(0, max(rates$Value[
    rates$Metric %in% c(
      "Unemployment Rate",
      "Underutilisation rate"
    )
  ], na.rm = TRUE) + 2),
  xlab = "Quarter",
  ylab = "Rate (%)",
  main = "NZ Unemployment and Underutilisation"
)

lines(
  underutilisation$Quarter_Date,
  underutilisation$Value,
  col = "darkorange",
  lwd = 2
)

legend(
  "topright",
  legend = c("Unemployment", "Underutilisation"),
  col = c("steelblue", "darkorange"),
  lwd = 2,
  bty = "n"
)

par(mfrow = c(1, 1))

par(mar = c(4, 4, 2, 1))



plot(
  unemployment$Quarter_Date,
  unemployment$Value,
  type = "l",
  col = "steelblue",
  lwd = 2,
  xlab = "Quarter",
  ylab = "Unemployment rate (%)",
  main = "NZ Unemployment Trend"
)

graphics.off()

output_folder <- "D:/R CODES/NZ_Labour_Market_Intelligence/outputs"

dir.create(
  output_folder,
  recursive = TRUE,
  showWarnings = FALSE
)


png(
  file.path(output_folder, "Unemployment_Trend.png"),
  width = 1200,
  height = 800,
  res = 120
)

par(mar = c(4, 4, 3, 1))

plot(
  unemployment$Quarter_Date,
  unemployment$Value,
  type = "l",
  col = "steelblue",
  lwd = 2,
  xlab = "Year",
  ylab = "Unemployment Rate (%)",
  main = "New Zealand Unemployment Trend"
)

dev.off()

shell.exec(
  file.path(output_folder, "Unemployment_Trend.png")
)

png(
  file.path(output_folder, "Unemployment_Trend_Annual.png"),
  width = 1500,
  height = 800,
  res = 120
)

par(mar = c(4, 4, 3, 1))

plot(
  unemployment$Quarter_Date,
  unemployment$Value,
  type = "l",
  col = "steelblue",
  lwd = 3,
  xaxt = "n",
  xlab = "Year",
  ylab = "Unemployment Rate (%)",
  main = "New Zealand Unemployment Trend (2015–2026)"
)

axis.Date(
  side = 1,
  at = seq(
    as.Date("2015-01-01"),
    as.Date("2026-01-01"),
    by = "year"
  ),
  format = "%Y"
)

dev.off()

shell.exec(
  file.path(output_folder, "Unemployment_Trend_Annual.png")
)


install.packages("forecast")
library(forecast)

unemp_ts <- ts(
  unemployment$Value,
  start = c(2015, 1),
  frequency = 4
)

print(unemp_ts)


train <- window(unemp_ts, end = c(2024, 3))

test <- window(unemp_ts, start = c(2024, 4))

length(train)
length(test)


arima_model <- auto.arima(
  train,
  seasonal = FALSE
)

arima_test <- forecast(
  arima_model,
  h = length(test)
)

naive_test <- naive(
  train,
  h = length(test)
)

accuracy(arima_test, test)

accuracy(naive_test, test)


mae_arima <- mean(abs(test - arima_test$mean))

mae_naive <- mean(abs(test - naive_test$mean))

if (mae_arima < mae_naive) {
  final_model <- auto.arima(
    unemp_ts,
    seasonal = FALSE
  )
  future <- forecast(final_model, h = 4)
} else {
  future <- naive(unemp_ts, h = 4)
}

print(future)

png(
  file.path(output_folder, "NZ_Unemployment_Forecast.png"),
  width = 1500,
  height = 900,
  res = 120
)

par(mar = c(4, 4, 3, 1))

plot(
  future,
  xaxt = "n",
  main = "New Zealand Unemployment Forecast (2015–2027)",
  xlab = "Year",
  ylab = "Unemployment Rate (%)"
)

axis(1, at = 2015:2027)

dev.off()

shell.exec(
  file.path(output_folder, "NZ_Unemployment_Forecast.png")
)

forecast_results <- data.frame(
  Quarter = paste0(
    floor(time(future$mean)),
    " Q",
    cycle(future$mean)
  ),
  Forecast = as.numeric(future$mean),
  Lower_95 = future$lower[, "95%"],
  Upper_95 = future$upper[, "95%"]
)

write.csv(
  forecast_results,
  file.path(output_folder, "Unemployment_Forecast.csv"),
  row.names = FALSE
)

actual_time <- as.numeric(time(unemp_ts))
future_time <- as.numeric(time(future$mean))

actual_values <- as.numeric(unemp_ts)
future_values <- as.numeric(future$mean)

all_time <- c(actual_time, future_time)

years <- floor(all_time)
months <- (round((all_time - years) * 4) + 1) * 3

quarter_labels <- sprintf(
  "%d.%02d",
  as.integer(years),
  as.integer(months)
)


mtext(
  paste(
    "Model:", future$method,
    "| Test MAE: 0.4625",
    "| Test RMSE: 0.5012"
  ),
  side = 3,
  line = 0.5,
  cex = 0.8
)

mtext(
  "Source: Stats NZ HLFS, seasonally adjusted | Forecast: Dec 2026–Sep 2027",
  side = 1,
  line = 5.5,
  cex = 0.8
)

dev.off()




graphics.off()

create_forecast_chart <- function() {
  
  actual_time <- as.numeric(time(unemp_ts))
  future_time <- as.numeric(time(future$mean))
  
  all_time <- c(actual_time, future_time)
  
  years <- floor(all_time)
  months <- (round((all_time - years) * 4) + 1) * 3
  
  labels <- sprintf(
    "%d.%02d",
    as.integer(years),
    as.integer(months)
  )
  
  png(
    file.path(output_folder, "NZ_Forecast_Final.png"),
    width = 2400,
    height = 1200,
    res = 130
  )
  
  on.exit(dev.off())
  
  par(mar = c(7, 5, 4, 2))
  
  plot(
    future,
    xaxt = "n",
    yaxt = "n",
    xlab = "",
    ylab = "Unemployment Rate (%)",
    main = "New Zealand Unemployment Forecast 2015–2027",
    ylim = c(3, 7.5)
  )
  
  axis(
    1,
    at = all_time,
    labels = labels,
    las = 2,
    cex.axis = 0.75
  )
  
  axis(
    2,
    at = seq(3, 7.5, by = 0.5),
    las = 1
  )
  
  points(
    future_time,
    as.numeric(future$mean),
    col = "darkorange",
    pch = 19
  )
  
  text(
    future_time,
    as.numeric(future$mean),
    labels = sprintf("%.1f%%", future$mean),
    pos = 3
  )
  
  title(
    sub = paste(
      "Source: Stats NZ HLFS",
      "| Model:", future$method,
      "| MAE: 0.4625 | RMSE: 0.5012"
    ),
    line = 5.5,
    cex.sub = 0.8
  )
}

create_forecast_chart()


shell.exec(
  file.path(output_folder, "NZ_Forecast_Final.png")
)
######################################################################


gender_rates <- subset(
  labour_clean,
  Sex %in% c("Male", "Female") &
    Unit == "Percent"
)

dim(gender_rates)

table(gender_rates$Metric, gender_rates$Sex)

male <- subset(
  gender_rates,
  Sex == "Male",
  select = c(Quarter, Metric, Value)
)

female <- subset(
  gender_rates,
  Sex == "Female",
  select = c(Quarter, Metric, Value)
)

names(male)[3] <- "Male_Rate"

names(female)[3] <- "Female_Rate"


gender_comparison <- merge(
  male,
  female,
  by = c("Quarter", "Metric"),
  all = TRUE
)

ls()

exists("hlfs_focus")
exists("hlfs")
exists("labour_clean")

saveRDS(
  labour_clean,
  "D:/R CODES/NZ_Labour_Market_Intelligence/outputs/labour_clean.rds"
)

hlfs <- read.csv(
  hlfs_path,
  colClasses = c(Period = "character")
)


hlfs_path <- "D:/R CODES/Labour_Market_Raw/labour-market-statistics-september-2026/hlfs-sep26qtr-csv.csv"

file.exists(hlfs_path)

hlfs <- read.csv(
  hlfs_path,
  colClasses = c(Period = "character")
)

selected_groups <- c(
  "Labour Force Status by Sex: Seasonally Adjusted",
  "Underutilisation by Sex: Seasonally Adjusted"
)

hlfs_focus <- subset(
  hlfs,
  Group %in% selected_groups &
    Period >= "2015.03" &
    Period <= "2026.09" &
    Sex %in% c("Male", "Female", "Total Both Sexes")
)

metric_col <- grep(
  "Persons.Employed.*Unemployed.*Not.in.Labour.Force",
  names(hlfs_focus),
  value = TRUE
)

hlfs_focus$Metric <- ifelse(
  is.na(hlfs_focus[[metric_col]]),
  hlfs_focus$Underutilisation,
  hlfs_focus[[metric_col]]
)

labour_clean <- data.frame(
  Series_ID = hlfs_focus$Series_reference,
  Quarter = hlfs_focus$Period,
  Sex = hlfs_focus$Sex,
  Metric = hlfs_focus$Metric,
  Value = hlfs_focus$Data_value,
  Unit = hlfs_focus$UNITS,
  Magnitude = hlfs_focus$MAGNTUDE,
  Status = hlfs_focus$STATUS
)

dim(labour_clean)

saveRDS(
  labour_clean,
  "D:/R CODES/labour_clean.rds"
)

file.exists("D:/R CODES/labour_clean.rds")


########################################################################


gender_rates <- subset(
  labour_clean,
  Sex %in% c("Male", "Female") &
    Unit == "Percent"
)

dim(gender_rates)

male <- subset(
  gender_rates,
  Sex == "Male",
  select = c(Quarter, Metric, Value)
)

female <- subset(
  gender_rates,
  Sex == "Female",
  select = c(Quarter, Metric, Value)
)

names(male)[3] <- "Male_Rate"
names(female)[3] <- "Female_Rate"

gender_comparison <- merge(
  male,
  female,
  by = c("Quarter", "Metric"),
  all = TRUE
)

gender_comparison$Gap_PP <- round(
  gender_comparison$Female_Rate -
    gender_comparison$Male_Rate,
  2
)

subset(
  gender_comparison,
  Quarter == "2026.09"
)

gender_comparison$Quarter_Date <- as.Date(
  paste0(
    sub("\\.", "-", gender_comparison$Quarter),
    "-01"
  )
)

output_folder <- "D:/R CODES/NZ_Labour_Market_Intelligence/outputs"

dir.create(
  output_folder,
  recursive = TRUE,
  showWarnings = FALSE
)

create_gender_charts <- function() {
  
  png(
    file.path(output_folder, "Labour_Market_Sex_Comparison.png"),
    width = 2200,
    height = 1500,
    res = 130
  )
  
  on.exit(dev.off())
  
  par(mfrow = c(2, 2),
      mar = c(5, 4, 3, 1))
  
  metrics <- unique(gender_comparison$Metric)
  
  for (metric in metrics) {
    
    d <- subset(gender_comparison, Metric == metric)
    
    d <- d[order(d$Quarter_Date), ]
    
    plot(
      d$Quarter_Date,
      d$Male_Rate,
      type = "l",
      col = "steelblue",
      lwd = 2,
      ylim = range(
        c(d$Male_Rate, d$Female_Rate),
        na.rm = TRUE
      ),
      xaxt = "n",
      main = metric,
      xlab = "Year",
      ylab = "Rate (%)"
    )
    
    axis.Date(
      1,
      at = seq(
        as.Date("2015-03-01"),
        as.Date("2026-03-01"),
        by = "year"
      ),
      format = "%Y",
      las = 2
    )
    
    lines(
      d$Quarter_Date,
      d$Female_Rate,
      col = "darkorange",
      lwd = 2
    )
    
    legend(
      "topright",
      legend = c("Male", "Female"),
      col = c("steelblue", "darkorange"),
      lwd = 2,
      bty = "n"
    )
  }
}

create_gender_charts()

shell.exec(
  file.path(output_folder, "Labour_Market_Sex_Comparison.png")
)

latest_gender <- subset(
  gender_comparison,
  Quarter == "2026.09"
)

bar_data <- rbind(
  Male = latest_gender$Male_Rate,
  Female = latest_gender$Female_Rate
)

colnames(bar_data) <- c(
  "Employment",
  "Participation",
  "Underutilisation",
  "Unemployment"
)

png(
  file.path(output_folder, "Male_Female_Comparison.png"),
  width = 1500,
  height = 900,
  res = 120
)

par(mar = c(5, 5, 4, 2))

positions <- barplot(
  bar_data,
  beside = TRUE,
  col = c("steelblue", "darkorange"),
  ylim = c(0, 85),
  ylab = "Rate (%)",
  main = "NZ Male vs Female Labour Market Rates – September 2026",
  legend.text = TRUE,
  args.legend = list(
    x = "topright",
    bty = "n"
  )
)

text(
  positions,
  bar_data,
  labels = sprintf("%.1f%%", bar_data),
  pos = 3,
  cex = 0.9
)

dev.off()

shell.exec(
  file.path(output_folder, "Male_Female_Comparison.png")
)


create_historical_charts <- function() {
  
  png(
    file.path(output_folder, "Male_Female_Historical_Trends.png"),
    width = 2400,
    height = 1600,
    res = 140
  )
  
  on.exit(dev.off())
  
  par(
    mfrow = c(2, 2),
    mar = c(5, 5, 3, 1),
    oma = c(2, 0, 3, 0)
  )
  
  metrics <- c(
    "Employment Rate",
    "Labour Force Participation Rate",
    "Underutilisation rate",
    "Unemployment Rate"
  )
  
  for (metric in metrics) {
    
    # Select one indicator
    d <- subset(gender_comparison, Metric == metric)
    
    # Sort chronologically
    d <- d[order(d$Quarter), ]
    
    # Convert quarter labels into dates
    d$Date <- as.Date(
      paste0(sub("\\.", "-", d$Quarter), "-01")
    )
    
    # Calculate the Y-axis range
    limits <- range(
      c(d$Male_Rate, d$Female_Rate),
      na.rm = TRUE
    )
    
    padding <- max(diff(limits) * 0.15, 0.5)
    
    # Create the historical chart
    plot(
      d$Date,
      d$Male_Rate,
      type = "l",
      col = "steelblue",
      lwd = 3,
      ylim = limits + c(-padding, padding),
      xaxt = "n",
      xlab = "Quarter",
      ylab = "Rate (%)",
      main = metric
    )
    
    # Display yearly intervals
    axis.Date(
      1,
      at = seq(
        as.Date("2015-03-01"),
        as.Date("2026-03-01"),
        by = "year"
      ),
      format = "%Y.%m",
      las = 2,
      cex.axis = 0.8
    )
    
    # Add female trend
    lines(
      d$Date,
      d$Female_Rate,
      col = "darkorange",
      lwd = 3
    )
    
    # Display latest values in legend
    legend(
      "topright",
      legend = c(
        paste("Male:", tail(d$Male_Rate, 1), "%"),
        paste("Female:", tail(d$Female_Rate, 1), "%")
      ),
      col = c("steelblue", "darkorange"),
      lwd = 3,
      bty = "n"
    )
  }
  
  mtext(
    "New Zealand Labour Market Trends by Sex (2015–2026)",
    outer = TRUE,
    side = 3,
    font = 2,
    cex = 1.4
  )
  
  mtext(
    "Source: Stats NZ HLFS | Seasonally adjusted quarterly data | Latest: September 2026",
    outer = TRUE,
    side = 1,
    cex = 0.8
  )
}

create_historical_charts()

shell.exec(
  file.path(
    output_folder,
    "Male_Female_Historical_Trends.png"
  )
)


create_gap_chart <- function() {
  
  png(
    file.path(output_folder, "Male_Female_Rate_Gap.png"),
    width = 1800,
    height = 1000,
    res = 130
  )
  
  on.exit(dev.off())
  
  par(mar = c(6, 5, 4, 2))
  
  gender_comparison$Date <- as.Date(
    paste0(
      sub("\\.", "-", gender_comparison$Quarter),
      "-01"
    )
  )
  
  metrics <- c(
    "Employment Rate",
    "Labour Force Participation Rate",
    "Underutilisation rate",
    "Unemployment Rate"
  )
  
  colours <- c(
    "steelblue",
    "darkgreen",
    "darkorange",
    "purple"
  )
  
  # Create an empty chart
  plot(
    gender_comparison$Date,
    gender_comparison$Gap_PP,
    type = "n",
    xaxt = "n",
    ylim = range(
      c(0, gender_comparison$Gap_PP),
      na.rm = TRUE
    ) + c(-1, 2),
    xlab = "Quarter",
    ylab = "Female minus Male (Percentage Points)",
    main = "NZ Labour Market Rate Gaps by Sex (2015–2026)"
  )
  
  # Custom X-axis
  axis.Date(
    1,
    at = seq(
      as.Date("2015-03-01"),
      as.Date("2026-03-01"),
      by = "year"
    ),
    format = "%Y.%m",
    las = 2
  )
  
  # Zero-gap reference line
  abline(
    h = 0,
    col = "grey40",
    lty = 2,
    lwd = 2
  )
  
  # Draw all four indicators
  for (i in seq_along(metrics)) {
    
    d <- subset(
      gender_comparison,
      Metric == metrics[i]
    )
    
    d <- d[order(d$Date), ]
    
    lines(
      d$Date,
      d$Gap_PP,
      col = colours[i],
      lwd = 3
    )
  }
  
  legend(
    "top",
    legend = metrics,
    col = colours,
    lwd = 3,
    bty = "n",
    ncol = 2
  )
  
  mtext(
    "Source: Stats NZ HLFS | Seasonally adjusted quarterly observations",
    side = 1,
    line = 4.5,
    cex = 0.8
  )
}
##################################################################
create_gap_chart <- function() {
  
  png(
    file.path(output_folder, "Male_Female_Rate_Gap.png"),
    width = 1800,
    height = 1000,
    res = 130
  )
  
  on.exit(dev.off())
  
  par(mar = c(6, 5, 4, 2))
  
  gender_comparison$Date <- as.Date(
    paste0(
      sub("\\.", "-", gender_comparison$Quarter),
      "-01"
    )
  )
  
  metrics <- c(
    "Employment Rate",
    "Labour Force Participation Rate",
    "Underutilisation rate",
    "Unemployment Rate"
  )
  
  colours <- c(
    "steelblue",
    "darkgreen",
    "darkorange",
    "purple"
  )
  
  # Create an empty chart
  plot(
    gender_comparison$Date,
    gender_comparison$Gap_PP,
    type = "n",
    xaxt = "n",
    ylim = range(
      c(0, gender_comparison$Gap_PP),
      na.rm = TRUE
    ) + c(-1, 2),
    xlab = "",
    ylab = "Female minus Male (Percentage Points)",
    main = "NZ Labour Market Rate Gaps by Sex (2015–2026)"
  )
  
  # Custom X-axis
  axis.Date(
    1,
    at = seq(
      as.Date("2015-03-01"),
      as.Date("2026-03-01"),
      by = "year"
    ),
    format = "%Y.%m",
    las = 2
  )
  
  # Zero-gap reference line
  abline(
    h = 0,
    col = "grey40",
    lty = 2,
    lwd = 2
  )
  
  # Draw all four indicators
  for (i in seq_along(metrics)) {
    
    d <- subset(
      gender_comparison,
      Metric == metrics[i]
    )
    
    d <- d[order(d$Date), ]
    
    lines(
      d$Date,
      d$Gap_PP,
      col = colours[i],
      lwd = 3
    )
  }
  
  legend(
    "top",
    legend = metrics,
    col = colours,
    lwd = 3,
    bty = "n",
    ncol = 2
  )
  
  mtext(
    "Source: Stats NZ HLFS | Seasonally adjusted quarterly observations",
    side = 1,
    line = 4.5,
    cex = 0.8
  )
}


create_gap_chart()

shell.exec(
  file.path(output_folder, "Male_Female_Rate_Gap.png")
)

#######################################

start_gap <- subset(
  gender_comparison,
  Quarter == "2015.03",
  select = c(Metric, Gap_PP)
)

end_gap <- subset(
  gender_comparison,
  Quarter == "2026.09",
  select = c(Metric, Gap_PP)
)

names(start_gap)[2] <- "Gap_2015"
names(end_gap)[2] <- "Gap_2026"

gap_summary <- merge(
  start_gap,
  end_gap,
  by = "Metric"
)

gap_summary$Gap_Reduction_PP <- round(
  abs(gap_summary$Gap_2015) -
    abs(gap_summary$Gap_2026),
  2
)

print(gap_summary, row.names = FALSE)

write.csv(
  labour_clean,
  file.path(output_folder, "Labour_Market_Clean.csv"),
  row.names = FALSE
)

write.csv(
  gender_comparison,
  file.path(output_folder, "Male_Female_Comparison.csv"),
  row.names = FALSE
)

write.csv(
  gap_summary,
  file.path(output_folder, "Labour_Market_Gap_Summary.csv"),
  row.names = FALSE
)

write.csv(
  latest_gender,
  file.path(output_folder, "Latest_Male_Female_Rates.csv"),
  row.names = FALSE
)

list.files(output_folder)

labour_clean <- readRDS("D:/R CODES/labour_clean.rds")

dim(labour_clean)
install.packages("writexl")

library(writexl)

write_xlsx(
  labour_clean,
  "D:/R CODES/Labour_Market_Clean.xlsx"
)
write.csv(
  labour_clean,
  "D:/R CODES/Labour_Market_Clean.csv",
  row.names = FALSE
)





labour_clean <- readRDS(
  "D:/R CODES/labour_clean.rds"
)

library(forecast)

unemp <- subset(
  labour_clean,
  Metric == "Unemployment Rate" &
    Sex == "Total Both Sexes"
)

unemp <- unemp[order(unemp$Quarter), ]

unemp_ts <- ts(
  unemp$Value,
  start = c(2015, 1),
  frequency = 4
)

future <- naive(unemp_ts, h = 4)

print(future)



historical_dates <- as.Date(
  paste0(gsub("\\.", "-", unemp$Quarter), "-01")
)

future_dates <- seq(
  max(historical_dates),
  by = "3 months",
  length.out = 5
)[-1]

forecast_data <- data.frame(
  QuarterDate = c(historical_dates, future_dates),
  
  ActualRate = c(unemp$Value, rep(NA, 4)),
  
  ForecastRate = c(
    rep(NA, nrow(unemp) - 1),
    tail(unemp$Value, 1),
    as.numeric(future$mean)
  ),
  
  Lower95 = c(
    rep(NA, nrow(unemp)),
    future$lower[, "95%"]
  ),
  
  Upper95 = c(
    rep(NA, nrow(unemp)),
    future$upper[, "95%"]
  )
)

write.csv(
  forecast_data,
  "D:/R CODES/Unemployment_Forecast_PBI.csv",
  row.names = FALSE,
  na = ""
)

dim(forecast_data)
tail(forecast_data, 6)

file.exists("D:/R CODES/Unemployment_Forecast_PBI.csv")