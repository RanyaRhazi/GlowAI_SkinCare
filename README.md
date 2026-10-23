# GlowAI: Skin Analysis and Skincare Recommendations

GlowAI lets a user take a photo of their face and get back the skin conditions it detects, marked on the photo, plus suggested products and a routine. It won **2nd place and $1,000 CAD at the Seneca Polytechnic Startup Competition (December 2024)**.

This repository holds the whole system: a Flutter mobile app, a Node.js backend, a YOLOv8 detection service, an ingredient-based product recommender and a landing page.

## Team

GlowAI was built by a team of three from Seneca Polytechnic's AI graduate certificate program:

- **Ranya Rhazi**: founder and CEO
- **Farhad Mammadov**: developer
- **Omar Alomari**: operations and development

## Architecture

```mermaid
flowchart LR
    A[Flutter mobile app] -->|photo + JWT| B[Node.js / Express backend]
    B -->|users, auth| M[(MongoDB)]
    B -->|image| C[Detection API<br/>Flask + YOLOv8n]
    C -->|boxes, classes, confidence| B
    B -->|detected conditions| D[DeepSeek LLM<br/>products and routine]
    B -->|annotated image + advice| A
    R[Recommendation API<br/>Flask, ingredient rules]
```

| Folder | What it is | Stack |
|---|---|---|
| [`mobile-app/`](mobile-app) | iOS/Android app: sign-up and login, photo analysis, analysis history, plans, profile | Flutter |
| [`backend/`](backend) | REST API: JWT auth, password reset by emailed one-time code, image upload (including HEIC), calls the detection service and the LLM. Swagger docs. | Node.js, Express, MongoDB, Docker |
| [`detection-api/`](detection-api) | Skin-condition detector. `POST /predict` returns bounding boxes; `POST /draw` returns the image with boxes drawn. | Flask, Ultralytics YOLOv8 |
| [`recommendation/`](recommendation) | Ranks skincare products by how many of the user's target conditions their ingredients address, filtering out ingredients the user should avoid. Standalone service; the backend currently uses the LLM for product advice instead. | Flask, pandas |
| [`landing-page/`](landing-page) | Marketing site | Angular, nginx, Docker |

## Skin-condition detection model

A YOLOv8n model fine-tuned on public skin-condition image datasets. Training settings are in [`detection-api/training_run/args.yaml`](detection-api/training_run/args.yaml): 100 epochs, 640 px images, batch size 64, mosaic and flip augmentation. The weights the API serves are `detection-api/best.pt`.

The training labels cover 6 conditions: acne, blackheads, dark circles, eye bags, hyperpigmentation and wrinkles. Each appears under two class names (for example `acne` and `acne2`), which makes 12 classes and about 27,000 labeled boxes in total; see [`labels.jpg`](detection-api/training_run/labels.jpg).

### Validation results

From [`training_run/results.csv`](detection-api/training_run/results.csv):

| Checkpoint | Precision | Recall | mAP@50 | mAP@50–95 |
|---|---|---|---|---|
| Best (epoch 78, the served weights) | 0.936 | 0.524 | 0.636 | 0.550 |
| Final (epoch 100) | 0.620 | 0.619 | 0.657 | 0.515 |

**Read these with care.** The validation split holds only 22 labeled boxes, from 2 of the 12 classes: 21 blackheads and 1 acne (see the [confusion matrix](detection-api/training_run/confusion_matrix.png)). The numbers above therefore describe blackhead detection on a handful of images, not the model's accuracy across all six conditions. At the confusion-matrix threshold, 17 of the 21 blackheads were missed. Small, low-contrast spots like blackheads are the hardest case for a 640 px detector.

### Next steps for the model

- Re-split the data so every class has validation and test examples, and report per-class metrics.
- Merge the duplicate classes (`acne` and `acne2`, and so on) into 6.
- Try a larger model (YOLOv8s/m) or higher input resolution for small lesions like blackheads.

## Running it locally

Each service runs on its own. To run the full analysis flow, start the detection API, then the backend, then point the app at the backend.

### Detection API

```bash
cd detection-api
pip install -r requirements.txt
python app.py                       # http://localhost:8000
curl -F "image=@face.jpg" http://localhost:8000/predict
```

### Backend

```bash
cd backend
cp .env.example .env                # fill in MongoDB, JWT, DeepSeek and SMTP settings
npm install
npm run dev                         # http://localhost:5000, API docs at /api-docs
```

Or use `docker compose up` with the same `.env` file.

### Recommendation API

```bash
cd recommendation
pip install -r requirements.txt
python skincare_recommendation.py   # http://localhost:5000
```

See [`recommendation/README.md`](recommendation/README.md) for the request format. It ranks the 2,420 skincare products in an open-source Sephora product dataset (`product_info.csv`, 8,494 products in total), an ingredient list that records what each ingredient is good for and who should avoid it (`ingredientsList.csv`).

### Mobile app

```bash
cd mobile-app
flutter pub get
flutter run
```

The app's API base URL is set at the top of `lib/services/auth_service.dart`, `lib/screens/home_screen.dart` and `lib/screens/analysis_screen.dart`.

## Limitations

- The detection metrics come from a very small validation set (see above).
- The app gives cosmetic skincare suggestions, not medical diagnoses, and the model hasn't been validated across skin tones.
- Product advice in the app comes from an LLM prompt, so it isn't grounded in the recommendation service's product data.
- There are no automated tests.
