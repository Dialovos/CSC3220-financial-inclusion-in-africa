library(dplyr)
library(ggplot2)

# The goal of this project is to predict who will most likely to have a
# bank account (bank_account) and our analysis will revolve around that.

# Loading the data and remove any missing or NA data
raw_data <- read.csv("Train.csv", na.strings = c("", "NA"))
str(raw_data)

# Check for duplicate data
# no duplicate row
cat("Duplicate row:", sum(duplicated(raw_data)))

# First we'll see how many people will have a bank account
# - 3312 has a bank account and 20212 don't
table(raw_data$bank_account)

# TO get the percentage of people having it, we'll have to convert bank account respondent
# of the "yes" and "no" into boolen of 1 & 0 and put it in a new column.
# - Only 14.1% have an account
raw_data$has_account <- ifelse(raw_data$bank_account == "Yes", 1, 0)
p <- mean(raw_data$has_account)
cat("Percent with a bank account:", round(100 * p, 1))
cat("Percent without a bank account:", round(100 * (1 - p), 1))

# Checking the only 3 integer type for any useful connection to bank account
# It show that the year range from 2016 - 2018 so year is not useful.
# - House size seem to have an outlier because mean is 3.797 and max is 21.000
# - Age of respondent seem to be the same way mean is 38.81 and max is 100.00
print(summary(raw_data$year))
print(summary(raw_data$household_size))
print(summary(raw_data$age_of_respondent))

# Year doesn't seem to be useful so next is to check for outlier count.
# Get the outlier value list and count their total
# - Age has 241 while household size has 381
# We keep the outliers because old ages and big households are plausible
# - boxplot.stats()$out return the val a boxplot draws as dots (1.5 x IQR)
cat("Age outliers count:", length(boxplot.stats(raw_data$age_of_respondent)$out))
cat("Household size outliers:", length(boxplot.stats(raw_data$household_size)$out))

# Next we'll analyze by country and education level since these can be a big
# indicator if they earn enough money to have a bank account

# By country to see how likely they are to have an account
# based on the new column that was made earlier
# - 25.1% in Kenya to 8.6% in Uganda
# - group_by() splits the rows into one group per ...
# - n() counts the rows in a group
by_country <- raw_data |>
  group_by(country) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1))
print(by_country)

# With education level, ownership increase with education, from 3.9% (no education) to
# 57.0% (Vocational/Specialised training).
# "Other/Dont know/RTA" is only 35 people so it can be ignored.
by_education <- raw_data |>
  group_by(education_level) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1))
print(by_education)

# Plot the education table as a bar chart, to spot trend easier
# - reorder() sorts the bars from lowest to highest percent
# - coord_flip() turns the bars sideways so the long labels don't go out of bound
plot_education <- ggplot(by_education, aes(x = reorder(education_level, percent), y = percent)) +
  geom_col() +
  coord_flip() +
  labs(title = "Bank account ownership by education level",
       x = "education level", y = "% with a bank account")
print(plot_education)

# Next is location type since country since city people tend to have more money on hand
# - Urban is higher; Urban: 17.9% vs rural: 11.7%
by_location <- raw_data |>
  group_by(location_type) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1))
print(by_location)

# Maybe different location in different type of country can earn more in rural area
# Grouping by two columns gives one row for each country and location pair.
# - Kenya, Rwanda and Uganda fit the pattern,
# - but Tanzania is the reverse:rural 20.7% vs urban 4.8%.
# - .groups = "drop" only stops dplyr from printing  about the grouping
by_country_location <- raw_data |>
  group_by(country, location_type) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1), .groups = "drop")
print(by_country_location)

# Plot it so the Tanzania difference stands out.
# - fill = location_type: rural and urban their own color
# - position = "dodge" puts the two bars side by side as oppose to stacking
plot_location <- ggplot(by_country_location, aes(x = country, y = percent, fill = location_type)) +
  geom_col(position = "dodge") +
  labs(title = "Bank account ownership by country and location",
       x = "country", y = "% with a bank account", fill = "location")
print(plot_location)

# Cellphone access might be a indication of have money as well and gender
# because of the pay gap between different people
# - Not much people with cellphone has an account; none: 1.7% vs cellphone: 18.4%
# - Men are also more likely to have an account;  men: 19.0% vs women: 10.7%
by_cellphone <- raw_data |>
  group_by(cellphone_access) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1))
print(by_cellphone)

by_gender <- raw_data |>
  group_by(gender_of_respondent) |>
  summarise(respondents = n(), percent = round(100 * mean(has_account), 1))
print(by_gender)

