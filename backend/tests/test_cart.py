
from fastapi.testclient import TestClient

from app.main import app
from app.routes.products import products
from app.routes.customers import customers
from app.services.cart import carts

client = TestClient(app)


def setup_function():
    products.clear()
    products.extend([
        {"id": 1, "name": "Space Burger", "price": 50, "stock": 20},
        {"id": 2, "name": "Galaxy Juice", "price": 30, "stock": 35}
    ])

    customers.clear()
    customers.extend([
        {"id": 1, "name": "Space Explorer", "budget": 500}
    ])

    carts.clear()


def test_add_item_to_cart():
    response = client.post(
        "/cart/items",
        json={
            "customer_id": 1,
            "product_id": 1,
            "quantity": 2
        }
    )

    assert response.status_code == 200
    assert response.json()["items"][0]["quantity"] == 2


def test_add_same_product_twice():
    client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 2}
    )

    response = client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 3}
    )

    assert response.status_code == 200
    assert response.json()["items"][0]["quantity"] == 5


def test_get_cart_summary():
    client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 2}
    )

    response = client.get("/cart/1")

    assert response.status_code == 200
    assert response.json()["total"] == 100


def test_add_item_with_insufficient_stock():
    response = client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 100}
    )

    assert response.status_code == 400


def test_add_item_for_nonexistent_customer():
    response = client.post(
        "/cart/items",
        json={"customer_id": 999, "product_id": 1, "quantity": 1}
    )

    assert response.status_code == 400


def test_get_nonexistent_cart():
    response = client.get("/cart/999")

    assert response.status_code == 404

def test_adding_more_than_available_stock():
    client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 15}
    )

    response = client.post(
        "/cart/items",
        json={"customer_id": 1, "product_id": 1, "quantity": 10}
    )

    assert response.status_code == 400
