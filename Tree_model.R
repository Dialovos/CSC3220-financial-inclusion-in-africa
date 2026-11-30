
# Load packages
library(rpart)      #packages used for tree models 
library(rpart.plot)
library(caret)
library(dplyr)
library(tidyr)

                       # Set a seed for reproductability
set.seed(1)

split <- createDataPartition(       #splitting the data 
  model_data$bank_account,
  p = 0.80,
  list = FALSE
)

train_data <- model_data[split, ]
test_data <- model_data[-split, ]

                  # Building the decision tree
tree_model <- rpart(
  bank_account ~ .,
  data = train_data,
  method = "class",
  control = rpart.control(
    cp = 0.001,
    maxdepth = 5,
    minsplit = 20
  )
)

                   # Displaying the decision tree
rpart.plot(
  tree_model,
  type = 2,
  extra = 104,
  fallen.leaves = TRUE,
  main = "Decision Tree: Bank Account Prediction"
  
)

predictions <- predict(      #predicting the test data 
  tree_model,
  newdata = test_data,
  type = "class"
)

confusionMatrix(       #testing the model against data and getting accuracy
  predictions,
  test_data$bank_account,
  positive = "Yes"
)
