
import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.routes.products import products
from app.routes.customers import customers
from app.services.cart import carts
from app.services.checkout import transactions

client = TestClient(app)


@pytest.fixture(autouse=True)
def reset_data():
    # Reset products
    products.clear()
    products.extend([
        {"id": 1, "name": "Space Burger", "price": 50, "stock": 20},
        {"id": 2, "name": "Galaxy Juice", "price": 30, "stock": 35},
        {"id": 3, "name": "Cosmic Pizza", "price": 80, "stock": 10}
    ])

    # Reset customers
    customers.clear()
    customers.extend([
        {"id": 1, "name": "Space Explorer", "budget": 500},
        {"id": 2, "name": "Galaxy Traveler", "budget": 300}
    ])

    # Reset carts and transactions
    carts.clear()
    transactions.clear()


def test_successful_checkout():
    # Add 2 burgers to cart
    response = client.post(
        "/cart/items",
        json={
            "customer_id": 1,
            "product_id": 1,
            "quantity": 2
        }
    )
    assert response.status_code == 200

    # Checkout
    response = client.post("/checkout/1")

    assert response.status_code == 200
    assert response.json()["remaining_budget"] == 400

    # Check stock
    assert products[0]["stock"] == 18

    # Check transaction
    assert len(transactions) == 1
    assert transactions[0]["total"] == 100


def test_checkout_with_insufficient_budget():
    customers[0]["budget"] = 50

    client.post(
        "/cart/items",
        json={
            "customer_id": 1,
            "product_id": 1,
            "quantity": 2
        }
    )

    response = client.post("/checkout/1")

    assert response.status_code == 400
    assert response.json()["detail"] == "Not enough credits"

    # Nothing should be deducted
    assert customers[0]["budget"] == 50
    assert products[0]["stock"] == 20
    assert len(transactions) == 0


def test_checkout_with_insufficient_stock():
    client.post(
        "/cart/items",
        json={
            "customer_id": 1,
            "product_id": 1,
            "quantity": 2
        }
    )

    # Simulate stock changing after the item entered the cart
    products[0]["stock"] = 1

    response = client.post("/checkout/1")

    assert response.status_code == 400
    assert "Not enough stock" in response.json()["detail"]

    # Nothing should be deducted
    assert customers[0]["budget"] == 500
    assert products[0]["stock"] == 1
    assert len(transactions) == 0


def test_checkout_with_empty_cart():
    response = client.post("/checkout/1")

    assert response.status_code == 400
    assert response.json()["detail"] == "Cart is empty"
