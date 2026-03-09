from flask import Flask, request, render_template, jsonify
import pickle
import numpy as np

app = Flask(__name__)

# Load the trained model and scaler
try:
    with open('model.pkl', 'rb') as model_file:
        model = pickle.load(model_file)
    with open('scaler.pkl', 'rb') as scaler_file:
        scaler = pickle.load(scaler_file)
except Exception as e:
    print(f"Error loading model/scaler. Did you run train.py? Error: {e}")
    model = None
    scaler = None

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/predict', methods=['POST'])
def predict():
    if model is None or scaler is None:
        return "Model not trained yet. Please contact administrator.", 500

    try:
        # Extract inputs from the form
        age = float(request.form['Age'])
        estimated_salary = float(request.form['EstimatedSalary'])

        # Create a feature array
        features = np.array([[age, estimated_salary]])

        # Scale the features
        features_scaled = scaler.transform(features)

        # Make prediction
        prediction = model.predict(features_scaled)[0]

        # Determine result text
        result = "Purchased" if prediction == 1 else "Not Purchased"

        return render_template('index.html', prediction_text=f'Prediction: Customer will {"BUY" if prediction == 1 else "NOT BUY"} the product (Result: {result})')
    except ValueError:
        return render_template('index.html', prediction_text='Error: Please enter valid numbers.')
    except Exception as e:
         return render_template('index.html', prediction_text=f'An error occurred: {e}')

if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5003, debug=True)
