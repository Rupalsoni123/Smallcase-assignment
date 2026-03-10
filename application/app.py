import random
from flask import Flask, jsonify

app = Flask(__name__)

STRINGS = ["Investments", "Smallcase", "Stocks", "buy-the-dip", "TickerTape"]

@app.route('/api/v1', methods=['GET'])
def get_random_string():
    """Return a random string from the predefined list."""
    return jsonify({"value": random.choice(STRINGS)})

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors for invalid routes."""
    return jsonify({"error": "Not Found"}), 404

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8081)
