# analysis/answer.R
# Q2: Average amount in euros per completed rental for student vs. professional renters

# 1. Rohdaten laden (data/raw/ wird niemals editiert)
users <- read.csv("data/raw/users.csv", stringsAsFactors = FALSE)
rentals <- read.csv("data/raw/rentals.csv", stringsAsFactors = FALSE)

cat("Initial rentals rows:", nrow(rentals), "\n")
cat("Initial users rows:", nrow(users), "\n")

# 2. Filter 1: Nur abgeschlossene Vermietungen (completed only)
completed_rentals <- rentals[rentals$status == "completed", ]
cat("Rows after filtering completed rentals:", nrow(completed_rentals), "\n")

# 3. Filter 2: Join mit users (renter_id == user_id) - kein Join mit listings (Convention 6)
merged <- merge(completed_rentals, users, by.x = "renter_id", by.y = "user_id")
cat("Rows after merging with users:", nrow(merged), "\n")

# 4. Filter 3: Nur Studierende und Berufstätige (leere Typen ausschließen)
valid_rentals <- merged[merged$type %in% c("student", "professional"), ]
cat("Rows after filtering student/professional renter types:", nrow(valid_rentals), "\n")

# 5. Umrechnung von Cent in Euro (amount / 100)
valid_rentals$amount_eur <- valid_rentals$amount / 100.0

# 6. Durchschnittlichen Betrag pro abgeschlossener Vermietung nach Renter Type berechnen
avg_by_type <- aggregate(amount_eur ~ type, data = valid_rentals, FUN = mean)

prof_avg <- avg_by_type$amount_eur[avg_by_type$type == "professional"]
stud_avg <- avg_by_type$amount_eur[avg_by_type$type == "student"]

# 7. Ausgabe im geforderten Key-Value-Format speichern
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