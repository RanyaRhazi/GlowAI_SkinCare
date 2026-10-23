# Skincare Recommendation System API

## Overview

The **Skincare Recommendation System API** is a Flask-based application that recommends skincare products based on user-defined conditions and preferences. It dynamically processes product and ingredient data to generate personalized recommendations for users.

---

## Features

- **Personalized Recommendations**: Suggests products based on the user's skin conditions and preferences.
- **Ingredient Filtering**: Avoids products with ingredients or conditions specified by the user.
- **Relevance Score**: Products are ranked based on how well they address the user's needs.
- **Efficient Data Processing**: Preloaded and preprocessed datasets ensure fast responses.

---

## Installation

### Prerequisites

- Python 3.8+
- Pip (Python package manager)

### Steps

1. Clone this repository:

   ```bash
   git clone https://github.com/YourGlowAI/recommendation
   cd recommendation
   ```

2. Install dependencies:

   ```bash
   pip install -r requirements.txt
   ```

3. Place the required datasets (`product_info.csv` and `ingredientsList.csv`) in the root directory.

4. Run the Flask application:

   ```bash
   python skincare_recommender.py
   ```

5. The API will be accessible at:

   ```
   http://127.0.0.1:5000
   ```

---

## Usage

### API Endpoint

#### **POST /recommend**

- **Description**: Generates skincare product recommendations based on user input.

#### Request Body

Send a JSON payload with the following fields:

```json
{
  "desired_conditions": ["Acne", "Oily"],
  "avoid_conditions": ["Sensitive", "Pregnancy"],
  "max_results": 5
}
```

- `desired_conditions` (list): Skin conditions the user wants to address (e.g., Acne, Oily).
- `avoid_conditions` (list): Conditions or ingredients the user wants to avoid (e.g., Sensitive, Pregnancy).
- `max_results` (int, optional): Maximum number of recommendations to return (default: 10).

#### Response

A JSON object containing the recommended products:

```json
{
  "total_recommendations": 3,
  "products": [
    {
      "id": "P500256",
      "name": "Mineral Sunscreen SPF 30",
      "rating": 5.0,
      "price": 28.0,
      "good_for": ["Acne", "Oily", "Blackheads", "Redness"],
      "avoid": ["Related Allergy"],
      "relevance_score": 3
    }
  ]
}
```

- `total_recommendations`: Total number of recommendations returned.
- `products`: List of recommended products sorted by relevance and rating.
  - `id`: Product ID.
  - `name`: Product name.
  - `rating`: Product rating.
  - `price`: Product price in USD.
  - `good_for`: Skin conditions the product is suitable for.
  - `avoid`: Conditions or ingredients to avoid.
  - `relevance_score`: Score indicating how well the product matches the user's desired conditions.

---

## Code Structure

### Key Components

- **`load_data`**:
  Loads product and ingredient data from CSV files.

- **`filter_skincare_products`**:
  Filters products categorized as "skincare."

- **`apply_cleaning_to_ingredients`**:
  Cleans and standardizes the ingredients column in the product dataset.

- **`apply_cleaning_to_ingredients_df`**:
  Cleans ingredient benefits and contraindications columns in the ingredient dataset.

- **`generate_recommendations`**:
  Processes the data and calculates relevance scores for each product based on user input.

- **Flask Endpoint**:

  - `/recommend`: Handles POST requests and returns recommendations.

---

## Example Workflow

1. **User Input**:

   - Desired conditions: `Acne`, `Oily`
   - Avoid conditions: `Sensitive`, `Pregnancy`

2. **API Request**:

   ```json
   {
     "desired_conditions": ["Acne", "Oily"],
     "avoid_conditions": ["Sensitive", "Pregnancy"],
     "max_results": 3
   }
   ```

3. **API Response**:

   ```json
   {
     "total_recommendations": 3,
     "products": [
       {
         "id": "P500256",
         "name": "Mineral Sunscreen SPF 30",
         "rating": 5.0,
         "price": 28.0,
         "good_for": ["Acne", "Oily", "Blackheads", "Redness"],
         "avoid": ["Related Allergy"],
         "relevance_score": 3
       }
     ]
   }
   ```

---

## Future Improvements

- **Dynamic Dataset Updates**: Add support for live dataset updates.
- **Caching**: Cache cleaned datasets to improve performance.
- **Advanced Scoring**: Incorporate machine learning for more precise recommendations.
- **Frontend Integration**: Build a user interface for easier interaction.

---

## License

This project is owned by **GlowAI.ca** and is protected under applicable copyright laws. All rights reserved.

