
from fastapi.testclient import TestClient

from app.main import app
from app.routes.customers import customers

client = TestClient(app)


def setup_function():
    customers.clear()
    customers.extend([
        {"id": 1, "name": "Space Explorer", "budget": 500},
        {"id": 2, "name": "Galaxy Traveler", "budget": 300}
    ])


def test_get_customers():
    response = client.get("/customers")

    assert response.status_code == 200
    assert len(response.json()) == 2


def test_get_customer():
    response = client.get("/customers/1")

    assert response.status_code == 200
    assert response.json()["name"] == "Space Explorer"


def test_create_customer():
    response = client.post(
        "/customers",
        json={
            "name": "Moon Explorer",
            "budget": 700
        }
    )

    assert response.status_code == 201
    assert response.json()["name"] == "Moon Explorer"


def test_create_customer_with_invalid_budget():
    response = client.post(
        "/customers",
        json={
            "name": "Moon Explorer",
            "budget": -100
        }
    )

    assert response.status_code == 422


def test_update_customer():
    response = client.put(
        "/customers/1",
        json={
            "name": "Super Explorer",
            "budget": 800
        }
    )

    assert response.status_code == 200
    assert response.json()["name"] == "Super Explorer"


def test_delete_customer():
    response = client.delete("/customers/1")

    assert response.status_code == 200
    assert len(customers) == 1


def test_get_nonexistent_customer():
    response = client.get("/customers/999")

    assert response.status_code == 404
