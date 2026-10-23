from flask import Flask, request, jsonify, send_file
from flask_cors import CORS 
import os
import torch
from ultralytics import YOLO
from PIL import Image, ImageDraw
from io import BytesIO
import json

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes. You can customize allowed origins if needed.

# 1. Set the device to GPU if available, else CPU
device = "cuda" if torch.cuda.is_available() else "cpu"

# 2. Load your YOLOv8 model
model_path = os.path.join(os.getcwd(), "best.pt")
model = YOLO(model_path)
model.to(device)

# ------------------------------------------------------------------------------
# Root endpoint
# ------------------------------------------------------------------------------
@app.route("/")
def home():
    return "Skin condition detection API is up and running!"

# ------------------------------------------------------------------------------
# Demo HTML endpoint
# ------------------------------------------------------------------------------
@app.route("/demo")
def demo():
    """
    Returns a very basic HTML page.
    """
    html_content = """
    <html>
      <head><title>YOLOv8 Skin Condition Demo</title></head>
      <body>
        <h1>Welcome to the YOLOv8 Skin Condition Demo</h1>
        <p>This is a simple demonstration of the Flask app with multiple endpoints.</p>
      </body>
    </html>
    """
    return html_content

# ------------------------------------------------------------------------------
# 1) /predict endpoint
# ------------------------------------------------------------------------------
@app.route("/predict", methods=["POST"])
def predict():
    """
    Expects an image file via multipart/form-data (key: 'image').
    Returns ONLY the JSON with detections:
      {
        "detections": [
          {
            "bbox": [x1, y1, x2, y2],
            "confidence": float,
            "class_id": int,
            "class_name": str
          },
          ...
        ]
      }
    """
    if "image" not in request.files:
        return jsonify({"error": "No image part in the request"}), 400
    
    file = request.files["image"]
    if file.filename == "":
        return jsonify({"error": "No file selected"}), 400

    try:
        # Read image into PIL
        image_bytes = file.read()
        pil_image = Image.open(BytesIO(image_bytes)).convert("RGB")
        
        # Run YOLOv8 inference
        results = model.predict(pil_image, device=device)
        prediction = results[0]  # single image -> single result

        # Parse detections
        detections = []
        for box in prediction.boxes:
            coords = box.xyxy[0].tolist()  # [x1, y1, x2, y2]
            x1, y1, x2, y2 = coords
            conf  = float(box.conf[0])
            cls   = int(box.cls[0])
            class_name = model.names[cls]

            detections.append({
                "bbox": [x1, y1, x2, y2],
                "confidence": conf,
                "class_id": cls,
                "class_name": class_name
            })

        return jsonify({"detections": detections})

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ------------------------------------------------------------------------------
# 2) /draw endpoint
# ------------------------------------------------------------------------------
@app.route("/draw", methods=["POST"])
def draw_boxes():
    """
    Expects multipart/form-data with:
      - 'image': a file (the same or a new image)
      - 'detections': a text field containing JSON (the same format returned by /predict)

    Returns the annotated image (JPEG) with bounding boxes drawn.
    """
    # Check for the uploaded image
    if "image" not in request.files:
        return jsonify({"error": "No image file in the request"}), 400

    image_file = request.files["image"]
    if image_file.filename == "":
        return jsonify({"error": "No file selected"}), 400

    # Check for 'detections' text field
    if "detections" not in request.form:
        return jsonify({"error": "No 'detections' field in the form data"}), 400

    try:
        # Parse the JSON string from the form field 'detections'
        detections_str = request.form["detections"]  # raw string
        data = json.loads(detections_str)            # convert to dict
        if "detections" not in data:
            return jsonify({"error": "JSON must contain 'detections' key"}), 400

        detections = data["detections"]  # list of detection objects

        # Load the image
        image_bytes = image_file.read()
        pil_image = Image.open(BytesIO(image_bytes)).convert("RGB")

        # Draw bounding boxes
        draw = ImageDraw.Draw(pil_image)
        for det in detections:
            bbox = det["bbox"]
            x1, y1, x2, y2 = bbox
            draw.rectangle([x1, y1, x2, y2], outline="red", width=3)

        # Convert to bytes for returning
        img_bytes = BytesIO()
        pil_image.save(img_bytes, format="JPEG")
        img_bytes.seek(0)

        return send_file(img_bytes, mimetype="image/jpeg")

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ------------------------------------------------------------------------------
# Run the Flask app
# ------------------------------------------------------------------------------
if __name__ == "__main__":
    # The backend expects this service on port 8000 by default (NGROK_URL).
    app.run(debug=False, host="0.0.0.0", port=int(os.environ.get("PORT", 8000)))
