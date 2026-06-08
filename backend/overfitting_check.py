import os
import json
import numpy as np
import pandas as pd
import tensorflow as tf

import matplotlib.pyplot as plt
from sklearn.model_selection import KFold, train_test_split
from sklearn.metrics import precision_recall_fscore_support


BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_FILE_PATH = os.path.join(BASE_DIR, "data", "data_ann_5symptom.csv")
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

    y = df[TARGET_COLS].copy().astype(int).to_numpy()
    return x, y


def build_model():
    model = tf.keras.Sequential(
        [
            tf.keras.layers.Input(shape=(20,)),
            tf.keras.layers.Dense(24, activation="relu"),
            tf.keras.layers.Dense(12, activation="relu"),
            tf.keras.layers.Dense(5, activation="sigmoid"),
        ]
    )
    model.compile(
        optimizer="adam",
        loss="binary_crossentropy",
        metrics=["binary_accuracy"],
    )
    return model


def plot_learning_curves(history, out_path):
    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.plot(history.history.get("loss", []), label="Training Loss")
    ax.plot(history.history.get("val_loss", []), label="Validation Loss")
    ax.set_title("Learning Curves (Loss)")
    ax.set_xlabel("Epoch")
    ax.set_ylabel("Loss")
    ax.legend()
    fig.tight_layout()
    fig.savefig(out_path, dpi=180)
    plt.close(fig)


def exact_match_accuracy(y_true, y_pred) -> float:
    return float(np.mean(np.all(y_true == y_pred, axis=1)))


def cross_validate(x, y, n_splits=5, epochs=25, batch_size=16):
    kf = KFold(n_splits=n_splits, shuffle=True, random_state=42)
    fold_summaries = []

    for fold, (train_idx, val_idx) in enumerate(kf.split(x), start=1):
        x_train, x_val = x[train_idx], x[val_idx]
        y_train, y_val = y[train_idx], y[val_idx]

        model = build_model()
        callbacks = [
            tf.keras.callbacks.EarlyStopping(
                monitor="val_loss", patience=4, restore_best_weights=True
            )
        ]

        history = model.fit(
            x_train,
            y_train,
            validation_data=(x_val, y_val),
            epochs=epochs,
            batch_size=batch_size,
            verbose=0,
            callbacks=callbacks,
        )

        y_prob = model.predict(x_val, verbose=0)
        y_pred = (y_prob >= 0.5).astype(int)

        precision, recall, f1, _ = precision_recall_fscore_support(
            y_val, y_pred, average=None, zero_division=0
        )

        summary = {
            "fold": fold,
            "val_loss_best": float(np.min(history.history.get("val_loss", [np.nan]))),
            "val_binary_accuracy_best": float(np.max(history.history.get("val_binary_accuracy", [np.nan]))),
            "val_exact_match_accuracy": exact_match_accuracy(y_val, y_pred),
            "per_label": {
                TARGET_COLS[i]: {
                    "precision": float(precision[i]),
                    "recall": float(recall[i]),
                    "f1": float(f1[i]),
                }
                for i in range(len(TARGET_COLS))
            },
        }
        fold_summaries.append(summary)

    val_exact = [f["val_exact_match_accuracy"] for f in fold_summaries]
    val_loss = [f["val_loss_best"] for f in fold_summaries]
    val_bin = [f["val_binary_accuracy_best"] for f in fold_summaries]

    overall = {
        "n_splits": n_splits,
        "epochs": epochs,
        "batch_size": batch_size,
        "mean_val_loss_best": float(np.mean(val_loss)),
        "std_val_loss_best": float(np.std(val_loss)),
        "mean_val_binary_accuracy_best": float(np.mean(val_bin)),
        "std_val_binary_accuracy_best": float(np.std(val_bin)),
        "mean_val_exact_match_accuracy": float(np.mean(val_exact)),
        "std_val_exact_match_accuracy": float(np.std(val_exact)),
        "folds": fold_summaries,
    }
    return overall


def real_user_input_test(model, out_csv, out_hist):
    rng = np.random.default_rng(42)

    candidates = []
    while len(candidates) < 20:
        vec = (rng.random(20) < 0.25).astype(int)
        s = int(vec.sum())
        if 0 < s < 20:
            candidates.append(vec)

    x_new = np.stack(candidates, axis=0).astype(float)
    prob = model.predict(x_new, verbose=0)
    pred = (prob >= 0.5).astype(int)

    df_out = pd.DataFrame(x_new.astype(int), columns=[f"q{i+1}" for i in range(20)])
    for i, col in enumerate(TARGET_COLS):
        df_out[f"prob_{col}"] = prob[:, i]
        df_out[f"pred_{col}"] = pred[:, i]

    df_out.to_csv(out_csv, index=False)

    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.hist(prob.flatten(), bins=20, color="#3E8EDE", alpha=0.85)
    ax.set_title("Distribution of Predicted Probabilities (20 synthetic cases)")
    ax.set_xlabel("Sigmoid output")
    ax.set_ylabel("Count")
    fig.tight_layout()
    fig.savefig(out_hist, dpi=180)
    plt.close(fig)


def main():
    os.makedirs(REPORT_DIR, exist_ok=True)
    x, y = load_dataset()

    x_train, x_val, y_train, y_val = train_test_split(
        x, y, test_size=0.2, random_state=42
    )

    model = build_model()
    callbacks = [
        tf.keras.callbacks.EarlyStopping(
            monitor="val_loss", patience=6, restore_best_weights=True
        )
    ]
    history = model.fit(
        x_train,
        y_train,
        validation_data=(x_val, y_val),
        epochs=50,
        batch_size=16,
        verbose=0,
        callbacks=callbacks,
    )

    learning_curve_path = os.path.join(REPORT_DIR, "learning_curves_loss.png")
    plot_learning_curves(history, learning_curve_path)

    cv_summary = cross_validate(x, y, n_splits=5, epochs=25, batch_size=16)
    cv_path = os.path.join(REPORT_DIR, "cross_validation_summary.json")
    with open(cv_path, "w", encoding="utf-8") as f:
        json.dump(cv_summary, f, ensure_ascii=False, indent=2)

    real_user_csv = os.path.join(REPORT_DIR, "real_user_predictions.csv")
    real_user_hist = os.path.join(REPORT_DIR, "real_user_prob_hist.png")
    real_user_input_test(model, real_user_csv, real_user_hist)

    print(
        json.dumps(
            {
                "learning_curves_loss": learning_curve_path,
                "cross_validation_summary": cv_path,
                "real_user_predictions_csv": real_user_csv,
                "real_user_prob_hist": real_user_hist,
            },
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    main()

