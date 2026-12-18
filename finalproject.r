download.file(
  "https://raw.githubusercontent.com/void040214-afk/nhanes-diabetes-2021-2023/main/data/nhanes_diabetes_2021_2023.csv",
  "nhanes_diabetes_2021_2023.csv"
)

diabetes <- read.csv("nhanes_diabetes_2021_2023.csv")

head(diabetes)
dim(diabetes)
str(diabetes)
names(diabetes)

colSums(is.na(diabetes))

table(diabetes$diabetes)
prop.table(table(diabetes$diabetes))


data <- diabetes[, c(
  "diabetes",
  "age_years",
  "sex",
  "bmi_kg_m2",
  "waist_circumference_cm",
  "avg_systolic_bp_mmhg",
  "avg_diastolic_bp_mmhg",
  "hdl_cholesterol_mg_dl",
  "total_cholesterol_mg_dl",
  "total_ltp_met_minutes_week",
  "sedentary_minutes_day",
  "smoking_status",
  "sleep_hours_weekday"
)]

dim(data)
colSums(is.na(data))

sum(!complete.cases(data))

mean(!complete.cases(data)) * 100

table(data$diabetes, complete.cases(data))

data$diabetes <- as.factor(data$diabetes)
data$sex <- as.factor(data$sex)
data$smoking_status <- as.factor(data$smoking_status)

str(data)


table(data$smoking_status)

data$smoking_status[data$smoking_status == ""] <- NA

data$smoking_status <- droplevels(data$smoking_status)

table(data$smoking_status, useNA = "always")

colSums(is.na(data))

sum(duplicated(diabetes$participant_id))

summary(data)

set.seed(4052)

class0 <- which(data$diabetes == "0")
class1 <- which(data$diabetes == "1")

train0 <- sample(class0, floor(0.8 * length(class0)))
train1 <- sample(class1, floor(0.8 * length(class1)))

train_index <- c(train0, train1)

train <- data[train_index, ]
test <- data[-train_index, ]

dim(train)
dim(test)

table(train$diabetes)
table(test$diabetes)

prop.table(table(train$diabetes))
prop.table(table(test$diabetes))


colSums(is.na(train))
colSums(is.na(test))

numeric_cols <- names(train)[sapply(train, is.numeric)]

for (col in numeric_cols) {
  med <- median(train[[col]], na.rm = TRUE)
  
  train[[col]][is.na(train[[col]])] <- med
  test[[col]][is.na(test[[col]])] <- med
  
  print(paste(col, med))
}

smoking_mode <- names(which.max(table(train$smoking_status)))

smoking_mode

train$smoking_status[is.na(train$smoking_status)] <- smoking_mode

test$smoking_status[is.na(test$smoking_status)] <- smoking_mode

colSums(is.na(train))
colSums(is.na(test))

sum(is.na(train))
sum(is.na(test))

dim(train)
dim(test)


barplot(table(train$diabetes),
        names.arg = c("No Diabetes", "Diabetes"),
        col = c("steelblue", "tomato"),
        main = "Diabetes Distribution",
        ylab = "Number of Participants")

aggregate(train[, numeric_cols],
          by = list(Diabetes = train$diabetes),
          FUN = median)

par(mfrow = c(2, 3))

boxplot(age_years ~ diabetes, data = train,
        main = "Age", xlab = "Diabetes",
        ylab = "Years")

boxplot(bmi_kg_m2 ~ diabetes, data = train,
        main = "BMI", xlab = "Diabetes",
        ylab = "BMI")

boxplot(waist_circumference_cm ~ diabetes, data = train,
        main = "Waist Circumference", xlab = "Diabetes",
        ylab = "cm")

boxplot(avg_systolic_bp_mmhg ~ diabetes, data = train,
        main = "Systolic Blood Pressure", xlab = "Diabetes",
        ylab = "mmHg")

boxplot(hdl_cholesterol_mg_dl ~ diabetes, data = train,
        main = "HDL Cholesterol", xlab = "Diabetes",
        ylab = "mg/dL")

boxplot(sleep_hours_weekday ~ diabetes, data = train,
        main = "Sleep Duration", xlab = "Diabetes",
        ylab = "Hours")

par(mfrow = c(1, 1))

prop.table(table(train$sex, train$diabetes), margin = 1)

prop.table(table(train$smoking_status, train$diabetes),
           margin = 1)

cor_matrix <- cor(train[, numeric_cols])

round(cor_matrix, 2)

which(abs(cor_matrix) > 0.8 &
        abs(cor_matrix) < 1,
      arr.ind = TRUE)

max(prop.table(table(train$diabetes)))

train$waist_circumference_cm <- NULL
test$waist_circumference_cm <- NULL

numeric_cols <- names(train)[sapply(train, is.numeric)]

dim(train)
dim(test)


log_model <- glm(diabetes ~ .,
                 data = train,
                 family = binomial)

summary(log_model)

exp(coef(log_model))

log_model$null.deviance
log_model$deviance
AIC(log_model)

anova(log_model, test = "Chisq")

1 - log_model$deviance / log_model$null.deviance

LR <- log_model$null.deviance - log_model$deviance

df <- log_model$df.null - log_model$df.residual

LR
df
pchisq(LR, df, lower.tail = FALSE)

library(MASS)

lda_model <- lda(diabetes ~ ., data = train)

lda_model

lda_model$prior
lda_model$means
lda_model$scaling
lda_train <- predict(lda_model, train)

par(mfrow = c(1, 1))
par(mar = c(5, 4, 4, 2))

boxplot(lda_train$x[, 1] ~ train$diabetes,
        names = c("No Diabetes", "Diabetes"),
        col = c("steelblue", "tomato"),
        main = "LDA Discriminant Scores",
        xlab = "Diabetes Status",
        ylab = "LD1")


library(randomForest)

set.seed(4052)

rf_basic <- randomForest(diabetes ~ .,
                         data = train,
                         ntree = 500,
                         importance = TRUE)

rf_basic

plot(rf_basic,
     main = "Random Forest OOB Error")

legend("topright",
       legend = colnames(rf_basic$err.rate),
       col = 1:3,
       lty = 1:3,
       cex = 0.8)

importance(rf_basic)

par(mfrow = c(1, 1))
par(mar = c(5, 12, 4, 2))

varImpPlot(rf_basic,
           type = 1,
           main = "Mean Decrease Accuracy",
           cex = 0.7)

varImpPlot(rf_basic,
           type = 2,
           main = "Mean Decrease Gini",
           cex = 0.7)

par(mar = c(5, 4, 4, 2))

rf_basic$confusion

tail(rf_basic$err.rate, 1)

cv_data <- data[train_index, ]

cv_data$waist_circumference_cm <- NULL

dim(cv_data)

library(caret)

set.seed(4052)

folds <- createFolds(cv_data$diabetes, k = 5)

rf_results <- data.frame(
  mtry = 1:11,
  AUC = NA_real_
)

library(pROC)

set.seed(4052)

for (m in 1:11) {
  
  auc_values <- numeric(5)
  
  for (k in 1:5) {
    
    cv_train <- cv_data[-folds[[k]], ]
    cv_val <- cv_data[folds[[k]], ]
    
    for (col in numeric_cols) {
      med <- median(cv_train[[col]], na.rm = TRUE)
      
      cv_train[[col]][is.na(cv_train[[col]])] <- med
      cv_val[[col]][is.na(cv_val[[col]])] <- med
    }
    
    mode <- names(which.max(table(cv_train$smoking_status)))
    
    cv_train$smoking_status[is.na(cv_train$smoking_status)] <- mode
    cv_val$smoking_status[is.na(cv_val$smoking_status)] <- mode
    
    rf_cv <- randomForest(diabetes ~ .,
                          data = cv_train,
                          ntree = 500,
                          mtry = m)
    
    probs <- predict(rf_cv, cv_val, type = "prob")[, "1"]
    
    auc_values[k] <- as.numeric(
      auc(roc(cv_val$diabetes, probs,
              levels = c("0", "1"),
              direction = "<",
              quiet = TRUE))
    )
  }
  
  rf_results$AUC[m] <- mean(auc_values)
}

rf_results

plot(rf_results$mtry, rf_results$AUC,
     type = "b",
     pch = 19,
     col = "steelblue",
     xlab = "mtry",
     ylab = "Mean CV AUC",
     main = "Random Forest Parameter Tuning")

best_mtry <- rf_results$mtry[which.max(rf_results$AUC)]

best_mtry

max(rf_results$AUC)

set.seed(4052)

rf_final <- randomForest(diabetes ~ .,
                         data = train,
                         ntree = 500,
                         mtry = best_mtry,
                         importance = TRUE)

rf_final


log_probs <- predict(log_model, test, type = "response")

log_pred <- ifelse(log_probs >= 0.5, "1", "0")

lda_probs <- predict(lda_model, test)$posterior[, "1"]

lda_pred <- ifelse(lda_probs >= 0.5, "1", "0")

rf_probs <- predict(rf_final, test, type = "prob")[, "1"]

rf_pred <- ifelse(rf_probs >= 0.5, "1", "0")

log_cm <- confusionMatrix(
  factor(log_pred, levels = c("0", "1")),
  test$diabetes, positive = "1"
)

lda_cm <- confusionMatrix(
  factor(lda_pred, levels = c("0", "1")),
  test$diabetes, positive = "1"
)

rf_cm <- confusionMatrix(
  factor(rf_pred, levels = c("0", "1")),
  test$diabetes, positive = "1"
)

log_cm
lda_cm
rf_cm

log_roc <- roc(test$diabetes, log_probs,
               levels = c("0", "1"), direction = "<")

lda_roc <- roc(test$diabetes, lda_probs,
               levels = c("0", "1"), direction = "<")

rf_roc <- roc(test$diabetes, rf_probs,
              levels = c("0", "1"), direction = "<")

auc(log_roc)
auc(lda_roc)
auc(rf_roc)

par(mfrow = c(1, 1))
par(mar = c(5, 4, 4, 2))

plot(log_roc,
     col = "blue",
     lwd = 2,
     legacy.axes = TRUE,
     main = "ROC Curve Comparison",
     ylim = c(0, 1),
     yaxs = "i",
     xaxs = "i")

lines(lda_roc, col = "red", lwd = 2)

lines(rf_roc, col = "darkgreen", lwd = 2)

legend("bottomright",
       legend = c("Logistic Regression", "LDA",
                  "Random Forest"),
       col = c("blue", "red", "darkgreen"),
       lwd = 2,
       cex = 0.8)

results <- data.frame(
  Model = c("Logistic Regression", "LDA", "Random Forest"),
  
  Accuracy = c(log_cm$overall["Accuracy"],
               lda_cm$overall["Accuracy"],
               rf_cm$overall["Accuracy"]),
  
  Sensitivity = c(log_cm$byClass["Sensitivity"],
                  lda_cm$byClass["Sensitivity"],
                  rf_cm$byClass["Sensitivity"]),
  
  Specificity = c(log_cm$byClass["Specificity"],
                  lda_cm$byClass["Specificity"],
                  rf_cm$byClass["Specificity"]),
  
  Precision = c(log_cm$byClass["Precision"],
                lda_cm$byClass["Precision"],
                rf_cm$byClass["Precision"]),
  
  F1 = c(log_cm$byClass["F1"],
         lda_cm$byClass["F1"],
         rf_cm$byClass["F1"]),
  
  Balanced_Accuracy = c(log_cm$byClass["Balanced Accuracy"],
                        lda_cm$byClass["Balanced Accuracy"],
                        rf_cm$byClass["Balanced Accuracy"]),
  
  AUC = c(as.numeric(auc(log_roc)),
          as.numeric(auc(lda_roc)),
          as.numeric(auc(rf_roc)))
)

results[, -1] <- round(results[, -1], 4)

results

max(prop.table(table(test$diabetes)))
