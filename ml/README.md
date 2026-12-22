# On-Device ML Training & Dataset Reference

## Selected Training Dataset
- **Primary Dataset:** [Exam Score Prediction Dataset](https://www.kaggle.com/datasets/kundanbedmutha/exam-score-prediction-dataset) (`Exam_Score_Prediction.csv`, **20,000 records**)
- **Why selected for Smart Student Companion:**
  - Directly covers higher-education / university programs (`b.sc`, `b.tech`, `bca`, `b.com`, `bba`, `ba`, `diploma`).
  - Maps cleanly to the app's live signals: daily `study_hours`, `class_attendance`, `sleep_hours`, and `exam_difficulty` (`easy` / `moderate` / `hard`) -> `exam_score` (`0..100`).

## Other Evaluated Candidate Datasets
- [Student Lifestyle Dataset](https://www.kaggle.com/datasets/steve1215rogg/student-lifestyle-dataset) (`student_lifestyle_dataset.csv`, 2,000 rows — focuses on GPA & stress levels)
- [Student Habits vs Academic Performance](https://www.kaggle.com/datasets/jayaantanaath/student-habits-vs-academic-performance) (`student_habits_performance.csv`, 1,000 rows — lifestyle/social media/sleep habits vs exam score)

## Training Pipeline (`ml/train_study_model.py`)
- **Train / Test Split:** 80% / 20% shuffled (`16,000` train / `4,000` test, `seed = 42`)
- **Standardization:** Zero-mean, unit-variance z-score scaling (`scalerMeans`, `scalerStds` stored in `ml/model_weights.json`)
- **Model 1 — Exam Readiness Logistic Regression (`exam_score >= 60.0`):**
  - Held-out test accuracy: **81.40%** (`0.814`)
- **Model 2 — Exam Score Linear Regression (`0..100`):**
  - Held-out test RMSE: **11.482** marks
  - Held-out test $R^2$: **0.6331**

## Re-running Training
```bash
python ml/train_study_model.py
```
The exported parameters are embedded in `lib/services/study_ml_service.dart` for 100% offline inference on Android, Web, and tests.
