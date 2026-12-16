from app import app


def client():
    app.config["TESTING"] = True
    return app.test_client()


def test_home_page_loads():
    res = client().get("/")
    assert res.status_code == 200
    assert b"DevOps Portfolio App" in res.data


def test_health_check():
    res = client().get("/health")
    assert res.status_code == 200
    assert res.get_json()["status"] == "ok"
