import os

from flask import Flask, jsonify, request
from joblib import load

app = Flask(__name__)

# Load the trained model (created by train_model.py). joblib files are
# pickles: only ever load model files you produced yourself.
model = load(os.environ.get('MODEL_PATH', 'model.joblib'))
N_FEATURES = getattr(model, 'n_features_in_', None)


@app.route('/predict', methods=['POST'])
def predict():
    data = request.get_json(silent=True)
    features = data.get('features') if isinstance(data, dict) else None
    if not isinstance(features, list) or not all(
        isinstance(x, (int, float)) and not isinstance(x, bool) for x in features
    ):
        return jsonify(error='"features" must be a list of numbers'), 400
    if N_FEATURES is not None and len(features) != N_FEATURES:
        return jsonify(error=f'expected {N_FEATURES} features, got {len(features)}'), 400
    prediction = model.predict([features])
    # numpy scalars are not JSON serialisable; convert to a Python value
    value = prediction[0].item() if hasattr(prediction[0], 'item') else prediction[0]
    return jsonify(prediction=value)


@app.route('/health', methods=['GET'])
def health():
    return jsonify(status='ok')


if __name__ == '__main__':
    # Debug stays off: the Werkzeug debugger allows code execution.
    app.run(host=os.environ.get('HOST', '127.0.0.1'), port=int(os.environ.get('PORT', '8080')))
