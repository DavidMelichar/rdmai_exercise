# analysis/answer.R
# Q2: Average amount in euros per completed rental for student vs. professional renters

# Load raw data (never modified)
users <- read.csv("data/raw/users.csv", stringsAsFactors = FALSE)
rentals <- read.csv("data/raw/rentals.csv", stringsAsFactors = FALSE)

cat("Initial rentals rows:", nrow(rentals), "\n")
cat("Initial users rows:", nrow(users), "\n")

# Convention 2: Revenue questions use status == "completed"
completed_rentals <- rentals[rentals$status == "completed", ]
cat("Rows after filtering completed rentals:", nrow(completed_rentals), "\n")

# Convention 6: Join to users only (do not join to listings, so deleted listings remain)
merged <- merge(completed_rentals, users, by.x = "renter_id", by.y = "user_id")
cat("Rows after merging with users:", nrow(merged), "\n")

# Convention 5: Leave out empty/missing renter types
valid_renters <- merged[merged$type %in% c("student", "professional"), ]
cat("Rows after filtering student/professional renter types:", nrow(valid_renters), "\n")

# Convention 1: Convert amount from cents to euros
valid_renters$amount_eur <- valid_renters$amount / 100

# Compute averages per renter type
avg_by_type <- aggregate(amount_eur ~ type, data = valid_renters, FUN = mean)
print(avg_by_type)

prof_avg <- avg_by_type$amount_eur[avg_by_type$type == "professional"]
stud_avg <- avg_by_type$amount_eur[avg_by_type$type == "student"]

# Prepare output in key,value format required by check.R
dir.create("outputs", showWarnings = FALSE, recursive = TRUE)
out <- data.frame(
  key = c("question", "produced_by", "professional", "student"),
  value = c(
    "Q2",
    "analysis/answer.R",
    sprintf("%.2f", prof_avg),
    sprintf("%.2f", stud_avg)
  ),
  stringsAsFactors = FALSE
)

write.csv(out, "outputs/answer.csv", row.names = FALSE, quote = FALSE)