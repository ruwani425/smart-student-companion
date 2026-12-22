"""
Trains on-device ML models for Smart Student Companion using the real Kaggle
university/college student dataset `ml/Exam_Score_Prediction.csv` (20,000 rows).

Models trained (80/20 train/test split = 16,000 train / 4,000 test):
1. Logistic Regression classifier: Exam Pass/Readiness probability (exam_score >= 60.0)
2. Linear Regression regressor: Predicted Exam Score (0..100)

Pure Python standard-library gradient descent is used for full reproducibility.
"""

import csv
import json
import math
import os
import random


DIFFICULTY_MAP = {
    "easy": 0.0,
    "moderate": 1.0,
    "hard": 2.0,
}


def load_university_dataset(csv_path: str):
    rows = []
    with open(csv_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            study_hours = float(row["study_hours"])
            class_attendance = float(row["class_attendance"])
            sleep_hours = float(row["sleep_hours"])
            difficulty = DIFFICULTY_MAP.get(
                row["exam_difficulty"].strip().lower(), 1.0
            )
            exam_score = float(row["exam_score"])
            is_ready = 1 if exam_score >= 60.0 else 0
            rows.append(
                (
                    [study_hours, class_attendance, sleep_hours, difficulty],
                    is_ready,
                    exam_score,
                )
            )
    return rows


def compute_scaler(features):
    n = len(features)
    dims = len(features[0])
    means = [sum(row[j] for row in features) / n for j in range(dims)]
    stds = []
    for j in range(dims):
        var = sum((row[j] - means[j]) ** 2 for row in features) / n
        stds.append(math.sqrt(var) if var > 1e-9 else 1.0)
    return means, stds


def standardize(features, means, stds):
    return [
        [(row[j] - means[j]) / stds[j] for j in range(len(row))]
        for row in features
    ]


def train_logistic_regression(x_train, y_train, lr=0.15, epochs=400):
    dims = len(x_train[0])
    w = [0.0] * dims
    b = 0.0
    n = len(x_train)

    for _ in range(epochs):
        dw = [0.0] * dims
        db = 0.0
        for xi, yi in zip(x_train, y_train):
            z = sum(wj * xij for wj, xij in zip(w, xi)) + b
            pred = 1.0 / (1.0 + math.exp(-max(-30.0, min(30.0, z))))
            err = pred - yi
            for j in range(dims):
                dw[j] += err * xi[j]
            db += err
        for j in range(dims):
            w[j] -= lr * (dw[j] / n)
        b -= lr * (db / n)
    return w, b


def train_linear_regression(x_train, y_train, lr=0.12, epochs=400):
    dims = len(x_train[0])
    w = [0.0] * dims
    b = 0.0
    n = len(x_train)

    for _ in range(epochs):
        dw = [0.0] * dims
        db = 0.0
        for xi, yi in zip(x_train, y_train):
            pred = sum(wj * xij for wj, xij in zip(w, xi)) + b
            err = pred - yi
            for j in range(dims):
                dw[j] += err * xi[j]
            db += err
        for j in range(dims):
            w[j] -= lr * (dw[j] / n)
        b -= lr * (db / n)
    return w, b


def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    csv_path = os.path.join(base_dir, "Exam_Score_Prediction.csv")
    dataset = load_university_dataset(csv_path)

    rng = random.Random(42)
    rng.shuffle(dataset)

    split = int(len(dataset) * 0.8)
    train_data = dataset[:split]
    test_data = dataset[split:]

    x_train_raw = [r[0] for r in train_data]
    y_cls_train = [r[1] for r in train_data]
    y_reg_train = [r[2] for r in train_data]

    x_test_raw = [r[0] for r in test_data]
    y_cls_test = [r[1] for r in test_data]
    y_reg_test = [r[2] for r in test_data]

    means, stds = compute_scaler(x_train_raw)
    x_train = standardize(x_train_raw, means, stds)
    x_test = standardize(x_test_raw, means, stds)

    cls_w, cls_b = train_logistic_regression(x_train, y_cls_train)
    reg_w, reg_b = train_linear_regression(x_train, y_reg_train)

    correct = 0
    for xi, yi in zip(x_test, y_cls_test):
        z = sum(wj * xij for wj, xij in zip(cls_w, xi)) + cls_b
        prob = 1.0 / (1.0 + math.exp(-max(-30.0, min(30.0, z))))
        if (1 if prob >= 0.5 else 0) == yi:
            correct += 1
    accuracy = correct / len(x_test)

    y_mean = sum(y_reg_test) / len(y_reg_test)
    sq_err = 0.0
    tot_var = 0.0
    for xi, yi in zip(x_test, y_reg_test):
        pred = sum(wj * xij for wj, xij in zip(reg_w, xi)) + reg_b
        sq_err += (pred - yi) ** 2
        tot_var += (yi - y_mean) ** 2
    rmse = math.sqrt(sq_err / len(x_test))
    r2 = 1.0 - (sq_err / tot_var)

    artifact = {
        "dataset": "Exam_Score_Prediction.csv",
        "totalRows": len(dataset),
        "trainRows": len(train_data),
        "testRows": len(test_data),
        "featureNames": [
            "studyHoursPerDay",
            "attendanceAndEngagementPct",
            "sleepHours",
            "examDifficultyLevel",
        ],
        "scalerMeans": [round(v, 6) for v in means],
        "scalerStds": [round(v, 6) for v in stds],
        "readinessLogistic": {
            "weights": [round(v, 6) for v in cls_w],
            "bias": round(cls_b, 6),
            "testAccuracy": round(accuracy, 4),
        },
        "examScoreLinear": {
            "weights": [round(v, 6) for v in reg_w],
            "bias": round(reg_b, 6),
            "testRmseScore": round(rmse, 3),
            "testR2": round(r2, 4),
        },
    }

    weights_path = os.path.join(base_dir, "model_weights.json")
    with open(weights_path, mode="w", encoding="utf-8") as out:
        json.dump(artifact, out, indent=2)

    print(json.dumps(artifact, indent=2))


if __name__ == "__main__":
    main()
