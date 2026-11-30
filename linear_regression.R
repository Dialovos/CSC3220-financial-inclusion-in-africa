# Predict has_account (1 = yes, 0 = no) from 10 col survey.

# Same 1 & 0 column as in clean_data.R
raw_data <- read.csv("financial-inclusion-in-africa-data/Train.csv", na.strings = c("", "NA"))
raw_data$has_account <- ifelse(raw_data$bank_account == "Yes", 1, 0)

# Split: 80% train and 20% test
# - set.seed() keep the split the same
set.seed(1)
train_rows <- sample(nrow(raw_data), size = round(0.8 * nrow(raw_data)))
train <- raw_data[train_rows, ]
test <- raw_data[-train_rows, ]

# Fit the model
# - finds the intercept & a slope for each col
# - Not included: uniqueid (only a label) & year (same as country and print NA if 
# included with country)
model <- lm(has_account ~ country + location_type + cellphone_access + household_size +
              age_of_respondent + gender_of_respondent + relationship_with_head +
              marital_status + education_level + job_type, data = train)
print(summary(model))

# Use the model on the test rows.
test$predicted <- predict(model, newdata = test)

# Find the RMSE and compare the model to a baseline.
rmse_model <- sqrt(mean((test$has_account - test$predicted)^2))
rmse_baseline <- sqrt(mean((test$has_account - mean(train$has_account))^2))
cat("RMSE model:", round(rmse_model, 4))
cat("RMSE baseline:", round(rmse_baseline, 4))

# Turn pred into yes or n with 0.5 or more as yes and compare it to a baseline
# with a default as no account.
test$predicted_yes <- ifelse(test$predicted >= 0.5, 1, 0)
cat("Account prediction:", sum(test$predicted_yes))
cat("Model:", round(100 * mean(test$predicted_yes == test$has_account), 1))
cat("Baseline:", round(100 * mean(test$has_account == 0), 1))

# Sum the right and wrong pred
# 84% + 3.8% = 87.8% as the pred and got 28.6% who have a bank account and missed 71.4% 
counts_pred <- table(predicted = test$predicted_yes, actual = test$has_account)
print(counts_pred)
print(round(100 * prop.table(counts_pred), 1))
print(round(100 * prop.table(counts, margin = 2), 1))
