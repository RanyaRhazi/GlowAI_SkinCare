from flask import Flask, request, jsonify
import pandas as pd
import ast
import re

app = Flask(__name__)

# Load datasets
def load_data(product_info_path, ingredients_list_path):
    product_info_df = pd.read_csv(product_info_path)
    ingredients_df = pd.read_csv(ingredients_list_path)
    return product_info_df, ingredients_df

# Filter for skincare products
def filter_skincare_products(product_info_df):
    return product_info_df[
        product_info_df['primary_category'].str.contains("skincare", case=False, na=False)
    ].copy()

# Clean ingredients column
def clean_ingredient_list(ingredients_column):
    try:
        ingredient_list = ast.literal_eval(ingredients_column)
        cleaned_list = [
            re.sub(r"\([^)]*\)|\d+%|[\[\]{}*]", "", ingredient).strip().lower()
            for ingredient in ingredient_list
            if isinstance(ingredient, str)
        ]
        return [ingredient.split()[0] for ingredient in cleaned_list if ingredient]
    except (ValueError, SyntaxError):
        return []

# Apply cleaning to a DataFrame column
def apply_cleaning_to_ingredients(skincare_products_df):
    skincare_products_df['ingredients_cleaned'] = skincare_products_df['ingredients'].fillna("[]").apply(clean_ingredient_list)
    return skincare_products_df

# Clean list columns
def clean_list_column(column):
    try:
        return ast.literal_eval(column) if pd.notna(column) else []
    except (ValueError, SyntaxError):
        return []

# Apply cleaning to ingredient DataFrame columns
def apply_cleaning_to_ingredients_df(ingredients_df):
    ingredients_df['who_is_it_good_for_cleaned'] = ingredients_df['who_is_it_good_for'].apply(clean_list_column)
    ingredients_df['who_should_avoid_cleaned'] = ingredients_df['who_should_avoid'].apply(clean_list_column)
    return ingredients_df

# Calculate relevance score and prepare recommendations
def generate_recommendations(desired_conditions, avoid_conditions, skincare_products_df, ingredients_df):
    recommendations = []
    ingredient_names_cleaned = ingredients_df['name'].str.lower().str.strip().tolist()

    for _, product in skincare_products_df.iterrows():
        product_ingredients = product['ingredients_cleaned']
        product_good_for = set()
        product_should_avoid = set()

        for ingredient in product_ingredients:
            if ingredient in ingredient_names_cleaned:
                ingredient_match = ingredients_df[ingredients_df['name'].str.lower() == ingredient]
                if not ingredient_match.empty:
                    for _, ingredient_row in ingredient_match.iterrows():
                        product_good_for.update(ingredient_row['who_is_it_good_for_cleaned'])
                        product_should_avoid.update(ingredient_row['who_should_avoid_cleaned'])

        relevance_score = len(set(desired_conditions) & product_good_for)

        if relevance_score > 0:
            if avoid_conditions:
                if not any(cond in product_should_avoid for cond in avoid_conditions):
                    recommendations.append({
                        "id": product['product_id'],
                        "name": product['product_name'],
                        "rating": product['rating'] if pd.notna(product['rating']) else 0,
                        "price": product['price_usd'] if pd.notna(product['price_usd']) else 0,
                        "good_for": [item for item in product_good_for if item.strip()],
                        "avoid": [item for item in product_should_avoid if item.strip()],
                        "relevance_score": relevance_score
                    })
            else:
                recommendations.append({
                    "id": product['product_id'],
                    "name": product['product_name'],
                    "rating": product['rating'] if pd.notna(product['rating']) else 0,
                    "price": product['price_usd'] if pd.notna(product['price_usd']) else 0,
                    "good_for": [item for item in product_good_for if item.strip()],
                    "avoid": [item for item in product_should_avoid if item.strip()],
                    "relevance_score": relevance_score
                })

    sorted_recommendations = sorted(
        recommendations,
        key=lambda x: (x['relevance_score'], x['rating']),
        reverse=True
    )
    return {
        "total_recommendations": len(sorted_recommendations),
        "products": sorted_recommendations
    }

# Load and preprocess data
product_info_df, ingredients_df = load_data(r'product_info.csv', r'ingredientsList.csv')
skincare_products_df = filter_skincare_products(product_info_df)
skincare_products_df = apply_cleaning_to_ingredients(skincare_products_df)
ingredients_df = apply_cleaning_to_ingredients_df(ingredients_df)

# routes:
@app.route('/recommend', methods=['POST'])
def get_recommendations():
    data = request.get_json()
    desired_conditions = data.get('desired_conditions', [])
    avoid_conditions = data.get('avoid_conditions', [])
    max_results = data.get('max_results', 10)

    recommendations = generate_recommendations(
        desired_conditions=desired_conditions,
        avoid_conditions=avoid_conditions,
        skincare_products_df=skincare_products_df,
        ingredients_df=ingredients_df
    )

    recommendations["products"] = recommendations["products"][:max_results]
    return jsonify(recommendations)

if __name__ == '__main__':
    app.run(debug=True)
