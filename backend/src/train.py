import os
import pandas as pd
import numpy as np
import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Dense, Input, Dropout
from tensorflow.keras.regularizers import l2
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report
import matplotlib.pyplot as plt

from srq20_rules import rule_based_symptoms

# --- IMPORT CONFIG ---
try:
    from config import DATA_FILE_PATH, MODEL_SAVE_PATH
except ImportError:
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
    DATA_FILE_PATH = os.path.join(BASE_DIR, '../data/data_ann_5symptom.csv') # Gunakan CSV baru
    MODEL_SAVE_PATH = os.path.join(BASE_DIR, '../ml_model/model.h5')

REPORT_DIR = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "reports"))

def clean_binary(val):
    """
    Fungsi cerdas (Robust) untuk mengatasi Typo (seperti 'Tidal', 'TIdak', dll).
    Jika huruf depannya 'y' (Ya), jadikan 1. Jika selain itu, jadikan 0.
    """
    val_str = str(val).lower().strip()
    if val_str.startswith('y'):
        return 1
    else:
        return 0

def train_model():
    print(f"Mencari dataset di: {DATA_FILE_PATH}")
    if not os.path.exists(DATA_FILE_PATH):
        print("Error: File dataset tidak ditemukan!")
        return

    # 1. LOAD DATA
    df = pd.read_csv(DATA_FILE_PATH)
    print(f"Data dimuat. Total baris responden: {len(df)}")

    # 2. PREPROCESSING INPUT (X)
    X_raw = df.iloc[:, 5:25].copy()
    
    print("Membersihkan data dari typo (Tidal, TIdak, dll)...")
    for col in X_raw.columns:
        X_raw[col] = X_raw[col].apply(clean_binary)
    X = X_raw.astype(float) # Pastikan semua float agar model bisa membaca

    # Rule-Based Check: Menghitung skor total & Distres
    skor_total = X.sum(axis=1)
    jumlah_distres = (skor_total >= 6).sum()
    jumlah_normal = (skor_total < 6).sum()
    print(f"Distribusi rule-based: {jumlah_distres} Distres vs {jumlah_normal} Normal")

    # 3. MENGAMBIL TARGET DARI DATA CSV (y)
    # Target sudah disiapkan sempurna di CSV, kita tinggal ambil 5 kolom terakhir
    target_cols = ['Gejala Somatik', 'Gejala Cemas', 'Gejala Depresi', 'Gejala Kognitif', 'Gejala Penurunan Energi']
    y_csv = df[target_cols].copy().astype(int)

    label_source = os.getenv('LABEL_SOURCE', 'rule').strip().lower()
    if label_source not in ('rule', 'csv'):
        label_source = 'rule'

    if label_source == 'rule':
        x_int = X_raw.astype(int).to_numpy()
        rule_rows = []
        for row in x_int:
            rb = rule_based_symptoms(row.tolist())
            rule_rows.append([
                int(rb['somatik']),
                int(rb['cemas']),
                int(rb['depresi']),
                int(rb['kognitif']),
                int(rb['penurunan_energi']),
            ])
        y = np.array(rule_rows, dtype=int)
        y = pd.DataFrame(y, columns=target_cols)
        agree_exact = float(np.mean(np.all(y_csv.to_numpy(dtype=int) == y.to_numpy(dtype=int), axis=1)))
        print(f"Label source: RULE (balanced subscales). Agreement vs CSV exact-match: {agree_exact:.4f}")
    else:
        y = y_csv
        print("Label source: CSV (original columns)")

    # 4. SPLIT DATA
    X_train, X_test, y_train, y_test = train_test_split(
        X.to_numpy(dtype=float),
        y.to_numpy(dtype=int),
        test_size=0.2,
        random_state=42
    )

    pos_counts = y_train.sum(axis=0).astype(float)
    neg_counts = (y_train.shape[0] - pos_counts).astype(float)
    pos_weight = np.where(pos_counts > 0, neg_counts / pos_counts, 1.0).astype(np.float32)
    print(f"Pos rate per label (train): {(pos_counts / y_train.shape[0]).round(4).tolist()}")
    print(f"Pos weight per label       : {pos_weight.round(4).tolist()}")

    pos_weight_tf = tf.constant(pos_weight, dtype=tf.float32)

    def weighted_binary_crossentropy(y_true, y_pred):
        y_true = tf.cast(y_true, tf.float32)
        y_pred = tf.cast(y_pred, tf.float32)
        eps = tf.keras.backend.epsilon()
        y_pred = tf.clip_by_value(y_pred, eps, 1.0 - eps)
        loss_pos = -pos_weight_tf * y_true * tf.math.log(y_pred)
        loss_neg = -(1.0 - y_true) * tf.math.log(1.0 - y_pred)
        loss = loss_pos + loss_neg
        return tf.reduce_mean(loss)

    # 5. ARSITEKTUR MODEL ANN (Backpropagation)
    print("Membangun Model Jaringan Saraf Tiruan...")
    model = Sequential([
        Input(shape=(20,)), 
        Dense(64, activation='relu', kernel_regularizer=l2(1e-4)),
        Dropout(0.25),
        Dense(32, activation='relu', kernel_regularizer=l2(1e-4)),
        Dropout(0.2),
        Dense(5, activation='sigmoid') # Sigmoid karena user bisa mengalami >1 gejala sekaligus
    ])

    optimizer = tf.keras.optimizers.Adam(learning_rate=1e-3)
    model.compile(
        loss=weighted_binary_crossentropy,
        optimizer=optimizer,
        metrics=[tf.keras.metrics.BinaryAccuracy(threshold=0.5, name='binary_accuracy')]
    )

    # 6. TRAINING MODEL
    callbacks = [
        tf.keras.callbacks.EarlyStopping(monitor='val_loss', patience=8, restore_best_weights=True),
        tf.keras.callbacks.ReduceLROnPlateau(monitor='val_loss', patience=3, factor=0.5, min_lr=1e-5),
    ]

    print("Melatih model (max 120 Epoch, early stopping)...")
    history = model.fit(
        X_train, y_train, 
        epochs=120, 
        batch_size=16, 
        validation_data=(X_test, y_test), 
        verbose=0,
        callbacks=callbacks
    )

    # 7. EVALUASI AWAL
    loss, bin_acc = model.evaluate(X_test, y_test, verbose=0)
    y_prob = model.predict(X_test, verbose=0)
    y_pred = (y_prob >= 0.5).astype(int)
    exact_match_acc = float(np.mean(np.all(y_test == y_pred, axis=1)))
    
    print("\n" + "="*40)
    print(f"Binary Accuracy (Per Label): {bin_acc*100:.2f}%")
    print(f"Exact Match Accuracy       : {exact_match_acc*100:.2f}%")
    print(f"Final Loss Function        : {loss:.4f}")
    print("="*40)

    # 8. METRIK LANJUTAN (Presisi, Recall, F1-Score)
    print("\nCLASSIFICATION REPORT:")
    print(classification_report(y_test, y_pred, target_names=target_cols, zero_division=0))

    history_plot_path = os.path.join(REPORT_DIR, 'train_history_loss.png')
    os.makedirs(REPORT_DIR, exist_ok=True)
    plt.figure(figsize=(8, 4))
    plt.plot(history.history.get('loss', []), label='train_loss')
    plt.plot(history.history.get('val_loss', []), label='val_loss')
    plt.legend()
    plt.title('Training vs Validation Loss')
    plt.xlabel('Epoch')
    plt.ylabel('Loss')
    plt.tight_layout()
    plt.savefig(history_plot_path, dpi=180)
    plt.close()
    print(f"Plot loss tersimpan di: {os.path.abspath(history_plot_path)}")

    # 9. SIMPAN MODEL
    os.makedirs(os.path.dirname(MODEL_SAVE_PATH), exist_ok=True)
    model.save(MODEL_SAVE_PATH, include_optimizer=False)
    print(f"\nModel disimpan di: {MODEL_SAVE_PATH}")

if __name__ == "__main__":
    train_model()
