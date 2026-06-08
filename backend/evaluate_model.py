import os
import json
import numpy as np
import pandas as pd
import tensorflow as tf

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "2")

import matplotlib
matplotlib.use("Agg")

from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, multilabel_confusion_matrix, precision_recall_fscore_support
import matplotlib.pyplot as plt

from app.utils.srq20_rules import rule_based_symptoms, total_score


BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_FILE_PATH = os.path.join(BASE_DIR, "data", "data_ann_5symptom.csv")
MODEL_PATH = os.path.join(BASE_DIR, "ml_model", "model.h5")
REPORT_DIR = os.path.join(BASE_DIR, "reports")


TARGET_COLS = [
    "Gejala Somatik",
    "Gejala Cemas",
    "Gejala Depresi",
    "Gejala Kognitif",
    "Gejala Penurunan Energi",
]


def clean_binary(val) -> int:
    val_str = str(val).lower().strip()
    return 1 if val_str.startswith("y") else 0


def load_dataset():
    if not os.path.exists(DATA_FILE_PATH):
        raise FileNotFoundError(f"Dataset not found: {DATA_FILE_PATH}")

    df = pd.read_csv(DATA_FILE_PATH)

    x_raw = df.iloc[:, 5:25].copy()
    for col in x_raw.columns:
        x_raw[col] = x_raw[col].apply(clean_binary)
    x = x_raw.astype(float).to_numpy()

    y_csv = df[TARGET_COLS].copy().astype(int).to_numpy()
    return x, y_csv, df


def load_model():
    if not os.path.exists(MODEL_PATH):
        raise FileNotFoundError(f"Model not found: {MODEL_PATH}")

    model = tf.keras.models.load_model(MODEL_PATH, compile=False)
    model.compile(
        optimizer="adam",
        loss=tf.keras.losses.BinaryCrossentropy(),
        metrics=[tf.keras.metrics.BinaryAccuracy(threshold=0.5, name="binary_accuracy")],
    )
    return model


def plot_confusion_matrices(mcm, labels, out_path):
    cols = 3
    rows = int(np.ceil(len(labels) / cols))
    fig, axes = plt.subplots(rows, cols, figsize=(cols * 5, rows * 4))
    if rows == 1:
        axes = np.array(axes).reshape(1, -1)

    for idx, label in enumerate(labels):
        r = idx // cols
        c = idx % cols
        ax = axes[r][c]
        tn, fp, fn, tp = mcm[idx].ravel()
        mat = np.array([[tn, fp], [fn, tp]])
        ax.imshow(mat, cmap="Blues")
        ax.set_title(label)
        ax.set_xticks([0, 1], ["Pred 0", "Pred 1"])
        ax.set_yticks([0, 1], ["True 0", "True 1"])
        for i in range(2):
            for j in range(2):
                ax.text(j, i, str(mat[i, j]), ha="center", va="center", color="black", fontsize=12)
        ax.set_xlabel("Prediction")
        ax.set_ylabel("Ground Truth")

    for idx in range(len(labels), rows * cols):
        r = idx // cols
        c = idx % cols
        axes[r][c].axis("off")

    fig.tight_layout()
    fig.savefig(out_path, dpi=180)
    plt.close(fig)


def plot_prf_bars(precision, recall, f1, labels, out_path):
    x = np.arange(len(labels))
    width = 0.25

    fig, ax = plt.subplots(figsize=(10, 5))
    ax.bar(x - width, precision, width, label="Precision")
    ax.bar(x, recall, width, label="Recall")
    ax.bar(x + width, f1, width, label="F1")

    ax.set_ylim(0, 1)
    ax.set_xticks(x, labels, rotation=20, ha="right")
    ax.set_ylabel("Score")
    ax.set_title("Precision / Recall / F1 per Label (threshold 0.5)")
    ax.legend()

    fig.tight_layout()
    fig.savefig(out_path, dpi=180)
    plt.close(fig)

def plot_manual_cases(prob_matrix, labels, case_names, out_path):
    fig, ax = plt.subplots(figsize=(10, 5))
    x = np.arange(len(labels))
    for idx, name in enumerate(case_names):
        ax.plot(x, prob_matrix[idx], marker="o", linewidth=2, label=name)
    ax.set_xticks(x, labels, rotation=20, ha="right")
    ax.set_ylim(0, 1)
    ax.set_ylabel("Sigmoid output")
    ax.set_title("Manual New Cases (probabilities per label)")
    ax.legend()
    fig.tight_layout()
    fig.savefig(out_path, dpi=180)
    plt.close(fig)

def find_best_thresholds(y_true, y_prob, labels):
    thresholds = np.linspace(0.05, 0.95, 19)
    best = {}
    for i, label in enumerate(labels):
        best_f1 = -1.0
        best_th = 0.5
        for th in thresholds:
            y_pred = (y_prob[:, i] >= th).astype(int)
            p, r, f1, _ = precision_recall_fscore_support(
                y_true[:, i], y_pred, average="binary", zero_division=0
            )
            if f1 > best_f1:
                best_f1 = float(f1)
                best_th = float(th)
        best[label] = {"threshold": best_th, "best_f1": best_f1}
    return best


def main():
    os.makedirs(REPORT_DIR, exist_ok=True)

    x, y_csv, df = load_dataset()

    x_all = df.iloc[:, 5:25].copy()
    for col in x_all.columns:
        x_all[col] = x_all[col].apply(clean_binary)
    answers_all = x_all.astype(int).to_numpy()

    rule_rows = []
    for row in answers_all:
        rb = rule_based_symptoms(row.tolist())
        rule_rows.append(
            [
                int(rb["somatik"]),
                int(rb["cemas"]),
                int(rb["depresi"]),
                int(rb["kognitif"]),
                int(rb["penurunan_energi"]),
            ]
        )
    y_rule = np.array(rule_rows, dtype=int)

    csv_vs_rule_exact = float(np.mean(np.all(y_csv == y_rule, axis=1)))
    csv_vs_rule_per_label = {
        TARGET_COLS[i]: float(np.mean(y_csv[:, i] == y_rule[:, i])) for i in range(len(TARGET_COLS))
    }

    x_train, x_test, y_train, y_test = train_test_split(
        x, y_rule, test_size=0.2, random_state=42
    )

    model = load_model()

    eval_values = model.evaluate(x_test, y_test, verbose=0)
    loss = float(eval_values[0])
    binary_acc = float(eval_values[1]) if len(eval_values) > 1 else None
    keras_accuracy = float(eval_values[2]) if len(eval_values) > 2 else None
    y_prob = model.predict(x_test, verbose=0)
    y_pred = (y_prob >= 0.5).astype(int)

    exact_match_accuracy = float(np.mean(np.all(y_test == y_pred, axis=1)))

    report_dict = classification_report(
        y_test, y_pred, target_names=TARGET_COLS, zero_division=0, output_dict=True
    )
    precision, recall, f1, _ = precision_recall_fscore_support(
        y_test, y_pred, average=None, zero_division=0
    )

    mcm = multilabel_confusion_matrix(y_test, y_pred)

    cm_path = os.path.join(REPORT_DIR, "confusion_matrices.png")
    prf_path = os.path.join(REPORT_DIR, "prf_bars.png")
    plot_confusion_matrices(mcm, TARGET_COLS, cm_path)
    plot_prf_bars(precision, recall, f1, TARGET_COLS, prf_path)

    rule_total = np.array([total_score(row.tolist()) for row in answers_all], dtype=int)
    rule_agree_by_total = {}
    for s in sorted(set(rule_total.tolist())):
        mask = rule_total == s
        if int(mask.sum()) == 0:
            continue
        rule_agree_by_total[int(s)] = float(np.mean(np.all(y_csv[mask] == y_rule[mask], axis=1)))

    best_thresholds = find_best_thresholds(y_test, y_prob, TARGET_COLS)
    best_thresholds_path = os.path.join(REPORT_DIR, "recommended_thresholds.json")
    with open(best_thresholds_path, "w", encoding="utf-8") as f:
        json.dump(best_thresholds, f, ensure_ascii=False, indent=2)

    env_thresholds = {
        "somatik": best_thresholds["Gejala Somatik"]["threshold"],
        "cemas": best_thresholds["Gejala Cemas"]["threshold"],
        "depresi": best_thresholds["Gejala Depresi"]["threshold"],
        "kognitif": best_thresholds["Gejala Kognitif"]["threshold"],
        "penurunan_energi": best_thresholds["Gejala Penurunan Energi"]["threshold"],
    }

    manual_cases = [
        {
            "name": "kasus_umum",
            "input_20": [1 if i % 2 == 0 else 0 for i in range(20)],
            "expected_5": [1, 1, 1, 0, 0],
        },
        {
            "name": "healthy",
            "input_20": [0 for _ in range(20)],
            "expected_5": [0, 0, 0, 0, 0],
        },
        {
            "name": "severe",
            "input_20": [1 for _ in range(20)],
            "expected_5": [1, 1, 1, 1, 1],
        },
    ]

    x_manual = np.array([c["input_20"] for c in manual_cases], dtype=float)
    prob_manual = model.predict(x_manual, verbose=0)
    pred_manual = (prob_manual >= 0.5).astype(int)

    manual_out = []
    for i, c in enumerate(manual_cases):
        expected = np.array(c["expected_5"], dtype=int)
        predicted = pred_manual[i]
        manual_out.append(
            {
                "name": c["name"],
                "input_20": c["input_20"],
                "labels_order": TARGET_COLS,
                "expected_5": c["expected_5"],
                "pred_prob_5": [float(v) for v in prob_manual[i].tolist()],
                "pred_5": [int(v) for v in predicted.tolist()],
                "matches_expected_exact": bool(np.all(expected == predicted)),
            }
        )

    manual_json_path = os.path.join(REPORT_DIR, "manual_new_cases.json")
    with open(manual_json_path, "w", encoding="utf-8") as f:
        json.dump(manual_out, f, ensure_ascii=False, indent=2)

    manual_plot_path = os.path.join(REPORT_DIR, "manual_new_cases_probs.png")
    plot_manual_cases(prob_manual, TARGET_COLS, [c["name"] for c in manual_cases], manual_plot_path)

    loss_fn = getattr(model, "loss", None)
    if callable(loss_fn):
        loss_fn_name = getattr(loss_fn, "__name__", str(loss_fn))
    else:
        loss_fn_name = str(loss_fn)

    summary = {
        "model_path": MODEL_PATH,
        "dataset_path": DATA_FILE_PATH,
        "loss_function": loss_fn_name,
        "ground_truth": "srq20_subscale_balanced_rule",
        "csv_vs_rule_label_agreement": {
            "exact_match": csv_vs_rule_exact,
            "per_label_accuracy": csv_vs_rule_per_label,
            "exact_match_by_total_score": rule_agree_by_total,
        },
        "test_loss": loss,
        "test_binary_accuracy": binary_acc,
        "test_keras_accuracy_metric": keras_accuracy,
        "test_exact_match_accuracy": exact_match_accuracy,
        "keras_metrics_names": [str(n) for n in getattr(model, "metrics_names", [])],
        "classification_report": report_dict,
        "plots": {
            "confusion_matrices": cm_path,
            "precision_recall_f1_bars": prf_path,
            "manual_new_cases_probs": manual_plot_path,
        },
        "manual_new_cases_json": manual_json_path,
        "recommended_thresholds_json": best_thresholds_path,
        "recommended_thresholds_env": env_thresholds,
        "notes": {
            "threshold": 0.5,
            "split": "train_test_split(test_size=0.2, random_state=42)",
            "labels_order_in_training": TARGET_COLS,
            "exact_match_accuracy_definition": "mean(all_5_labels_match_per_sample)",
        },
    }

    out_json = os.path.join(REPORT_DIR, "metrics_summary.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
