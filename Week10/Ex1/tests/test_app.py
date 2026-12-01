from app import app


def test_healthz():
    with app.test_client() as client:
        response = client.get("/healthz")

        assert response.status_code == 200
        assert response.get_json() == {
            "status": "ok"
        }