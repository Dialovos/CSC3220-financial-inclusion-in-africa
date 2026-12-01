# Predict has_account (1 = yes, 0 = no) from 10 col survey using logistic regression.

# Same 1 & 0 column as in clean_data.R
raw_data <- read.csv("financial-inclusion-in-africa-data/Train.csv", na.strings = c("", "NA"))
raw_data$has_account <- ifelse(raw_data$bank_account == "Yes", 1, 0)

# Split: 80% train and 20% test
# - set.seed() keep the split the same (same seed as the linear model so both
#   models are tested on the exact same rows)
set.seed(1)
train_rows <- sample(nrow(raw_data), size = round(0.8 * nrow(raw_data)))
train <- raw_data[train_rows, ]
test <- raw_data[-train_rows, ]

# Fit the model
# - glm() with family = binomial is logistic regression
# - It predicts the log-odds of having an account, so the output is a chance
#   between 0 and 1 instead of a straight line that can go below 0 or above 1
# - Not included: uniqueid (only a label) & year (same as country and print NA if
# included with country)
model <- glm(has_account ~ country + location_type + cellphone_access + household_size +
               age_of_respondent + gender_of_respondent + relationship_with_head +
               marital_status + education_level + job_type,
             data = train, family = binomial)
print(summary(model))

# Odds ratios: exp() of a coefficient is how much the odds of having an account
# get multiplied by when that col goes up by 1 (above 1 = more likely,
# below 1 = less likely)
print(round(exp(coef(model)), 3))

# Use the model on the test rows.
# - type = "response" gives the chance (0 to 1) instead of the log-odds
test$predicted <- predict(model, newdata = test, type = "response")

# Find the RMSE and compare the model to a baseline.
rmse_model <- sqrt(mean((test$has_account - test$predicted)^2))
rmse_baseline <- sqrt(mean((test$has_account - mean(train$has_account))^2))
cat("RMSE model:", round(rmse_model, 4), "\n")
cat("RMSE baseline:", round(rmse_baseline, 4), "\n")

# Turn pred into yes or no with 0.5 or more as yes and compare it to a baseline
# with a default as no account.
test$predicted_yes <- ifelse(test$predicted >= 0.5, 1, 0)
cat("Account prediction:", sum(test$predicted_yes), "\n")
cat("Model:", round(100 * mean(test$predicted_yes == test$has_account), 1), "\n")
cat("Baseline:", round(100 * mean(test$has_account == 0), 1), "\n")

# Sum the right and wrong pred
# - Only about 14% have an account, so a 0.5 cutoff may miss a lot of them.
#   Try a lower cutoff (like 0.3) above to see if more of the yes get caught.
counts_pred <- table(predicted = test$predicted_yes, actual = test$has_account)
print(counts_pred)
print(round(100 * prop.table(counts_pred), 1))
# Each column adds up to 100%: of the people who really had / didn't have an account
print(round(100 * prop.table(counts_pred, margin = 2), 1))
