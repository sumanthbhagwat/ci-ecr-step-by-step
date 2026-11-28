from fastapi.testclient import TestClient
from app import app

client = TestClient(app)

def test_home():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "Hello from CI/CD practice!"}

def test_add_numbers():
    response = client.get("/add/5/7")
    assert response.status_code == 200
    assert response.json() == {"result": 12}
