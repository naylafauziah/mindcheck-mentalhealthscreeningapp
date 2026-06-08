import tensorflow as tf
from tensorflow.keras import layers, models
import os

def create_dummy_model(save_path):
    model = models.Sequential([
        layers.Input(shape=(20,)),
        layers.Dense(16, activation='relu'),
        layers.Dense(8, activation='relu'),
        layers.Dense(5, activation='sigmoid')
    ])
    
    model.compile(optimizer='adam', loss='binary_crossentropy', metrics=['accuracy'])
    
    # Save the model
    os.makedirs(os.path.dirname(save_path), exist_ok=True)
    model.save(save_path)
    print(f"Dummy model saved at {save_path}")

if __name__ == "__main__":
    model_path = os.path.join(os.path.dirname(__file__), 'ml_model', 'model.h5')
    if not os.path.exists(model_path):
        create_dummy_model(model_path)
    else:
        print("Model already exists.")
