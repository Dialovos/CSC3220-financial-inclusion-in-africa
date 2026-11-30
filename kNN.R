suppressPackageStartupMessages(library(tidyverse))
suppressPackageStartupMessages(library(tidymodels))

dataset <- read.csv("financial-inclusion-in-africa/Train.csv")

set.seed(1)

data_split <- sample(nrow(dataset), size = round(0.8 * nrow(dataset)))
train_data <- dataset[data_split, ]
test_data <- dataset[-data_split, ]

datasetKNN <- nearest_neighbor(mode='classification', neighbors=5)     

datasetRecipe <- recipe(bank_account ~ location_type+cellphone_access+household_size+age_of_respondent+gender_of_respondent+relationship_with_head+marital_status+education_level+job_type,
                          data = train_data) |>
  step_normalize(all_numeric_predictors())


datasetWflow <- workflow() |>
  add_recipe(datasetRecipe) |>
  add_model(datasetKNN)


datasetFit <- datasetWflow |>
  fit(data = train_data)


testPred <- augment(datasetFit, test_data)


testPred |> mutate(bank_account = as.factor(bank_account)) |> accuracy(truth=bank_account, .pred_class)
confusionMatrix <- testPred |> mutate(bank_account = as.factor(bank_account)) |> conf_mat(bank_account, .pred_class) 
confusionMatrix 
