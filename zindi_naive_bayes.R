# Naive Bayes on Zindi Financial Inclusion in Africa
# Structure follows the GeeksforGeeks "Naive Bayes Classifier in R" tutorial


library(e1071)    # naiveBayes()
library(caTools)  # sample.split()
library(caret)    # confusionMatrix()


df <- read.csv("C:/Users/haliv/Fundementals/Train.csv", stringsAsFactors = TRUE)  
head(df)
str(df)

#prep columns to work with model  
df$uniqueid <- NULL                      
df$year     <- as.factor(df$year)         
df$bank_account <- factor(df$bank_account, levels = c("No", "Yes"))

#Split the dataset 70:30
set.seed(123)
split <- sample.split(df$bank_account, SplitRatio = 0.7)
train_cl <- subset(df, split == TRUE)
test_cl  <- subset(df, split == FALSE)

#scaling is uneeded because most of our variables are catagorical 
#Train the Naive Bayes model to predict bank_account based on all other variables
classifier_cl <- naiveBayes(bank_account ~ ., data = train_cl)
classifier_cl

#Make predictions 
y_pred <- predict(classifier_cl, newdata = test_cl)

#Evaluate the model, the cm gives us 
cm <- table(Actual = test_cl$bank_account, Predicted = y_pred)
cm

#set the CM to look at "Yes" category, mode = "everything" lets us see the f1 score, precision, and recall
confusionMatrix(cm, positive = "Yes", mode = "everything")

