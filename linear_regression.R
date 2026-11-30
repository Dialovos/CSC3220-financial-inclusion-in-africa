library(caret)

data <- read.csv("financial-inclusion-in-africa-data/Train.csv", na.strings = c("", "NA"))

# Turn yes/no into 1/0 for the model
data$has_account <- ifelse(data$bank_account == "Yes", 1, 0)

data$uniqueid <- NULL # only a label
data$year <- NULL # same grouping as country and not needed
data$bank_account <- NULL # what we are predicting

# 80% train and 20% test
set.seed(1)
train_rows <- sample(nrow(data), size = round(0.8 * nrow(data)))
train <- data[train_rows, ]
test <- data[-train_rows, ]

# Training the model
model <- lm(has_account ~ ., data = train)
print(summary(model))

# Use the model on the test rows.
test$predicted <- predict(model, newdata = test)

# Turn the pred into 1/0, with 0.5 >= as 1
test$predicted_yes <- ifelse(test$predicted >= 0.5, 1, 0)

# Sum the right and wrong pred
# 84% + 3.8% = 87.8% as the pred and got 26.3% who have a bank account and missed 73.7% 
pred <- factor(test$predicted_yes, levels = c(0, 1))
actual <- factor(test$has_account, levels = c(0, 1))
print(confusionMatrix(pred, actual, positive = "1", mode = "everything"))
cat("MAE:", MAE(test$predicted_yes, test$has_account))
