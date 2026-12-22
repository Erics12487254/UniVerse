
from fastapi.testclient import TestClient

from app.main import app
from app.routes.products import products

client = TestClient(app)


def setup_function():
    products.clear()
    products.extend([
        {"id": 1, "name": "Space Burger", "price": 50, "stock": 20},
        {"id": 2, "name": "Galaxy Juice", "price": 30, "stock": 35},
        {"id": 3, "name": "Cosmic Pizza", "price": 80, "stock": 10}
    ])


def test_get_products():
    response = client.get("/products")

    assert response.status_code == 200
    assert len(response.json()) == 3


def test_get_product():
    response = client.get("/products/1")

    assert response.status_code == 200
    assert response.json()["name"] == "Space Burger"


def test_create_product():
    response = client.post(
        "/products",
        json={
            "name": "Moon Cake",
            "price": 40,
            "stock": 15
        }
    )

    assert response.status_code == 200
    assert response.json()["name"] == "Moon Cake"


def test_create_product_with_invalid_price():
    response = client.post(
        "/products",
        json={
            "name": "Moon Cake",
            "price": 0,
            "stock": 15
        }
    )

    assert response.status_code == 422


def test_update_product():
    response = client.put(
        "/products/1",
        json={
            "name": "Super Burger",
            "price": 60,
            "stock": 25
        }
    )

    assert response.status_code == 200
    assert response.json()["name"] == "Super Burger"


def test_delete_product():
    response = client.delete("/products/1")

    assert response.status_code == 200
    assert len(products) == 2


def test_get_nonexistent_product():
    response = client.get("/products/999")

    assert response.status_code == 404
