def _register_and_login(client, email="alice@example.com", password="password123", full_name="Alice"):
    res = client.post(
        "/auth/register",
        json={"email": email, "password": password, "full_name": full_name},
    )
    assert res.status_code == 201, res.text
    data = res.json()
    return {"Authorization": f"Bearer {data['access_token']}"}, data["user"]


def test_health_and_auth_flow(client):
    health = client.get("/health")
    assert health.status_code == 200
    assert health.json()["status"] == "ok"

    # Register
    reg = client.post(
        "/auth/register",
        json={"email": "User@Example.com", "password": "secret123", "full_name": "Test User"},
    )
    assert reg.status_code == 201
    reg_body = reg.json()
    assert reg_body["user"]["email"] == "user@example.com"
    assert reg_body["token_type"] == "bearer"

    # Duplicate register
    dup = client.post(
        "/auth/register",
        json={"email": "user@example.com", "password": "secret123"},
    )
    assert dup.status_code == 409
    assert "detail" in dup.json()

    # Invalid login
    bad_login = client.post(
        "/auth/login",
        json={"email": "user@example.com", "password": "wrongpassword"},
    )
    assert bad_login.status_code == 401

    # Valid login
    good_login = client.post(
        "/auth/login",
        json={"email": "user@example.com", "password": "secret123"},
    )
    assert good_login.status_code == 200
    token = good_login.json()["access_token"]

    me = client.get("/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    assert me.json()["email"] == "user@example.com"


def test_protected_routes_require_auth(client):
    assert client.get("/transactions").status_code == 401
    assert client.get("/summary?month=2026-12").status_code == 401
    assert client.get("/budget?month=2026-12").status_code == 401


def test_transactions_crud_filtering_and_isolation(client):
    headers_a, _ = _register_and_login(client, "a@example.com")
    headers_b, _ = _register_and_login(client, "b@example.com")

    # Create transactions for user A
    t1 = client.post(
        "/transactions",
        headers=headers_a,
        json={
            "title": "Salary",
            "amount": 4500.00,
            "type": "income",
            "category": "Salary",
            "occurred_at": "2026-12-01",
            "notes": "Monthly paycheck",
        },
    )
    assert t1.status_code == 201
    t1_id = t1.json()["id"]

    t2 = client.post(
        "/transactions",
        headers=headers_a,
        json={
            "title": "Groceries",
            "amount": 120.50,
            "type": "expense",
            "category": "Food",
            "occurred_at": "2026-12-05",
        },
    )
    assert t2.status_code == 201
    t2_id = t2.json()["id"]

    t3 = client.post(
        "/transactions",
        headers=headers_a,
        json={
            "title": "November Rent",
            "amount": 1500.00,
            "type": "expense",
            "category": "Housing",
            "occurred_at": "2026-11-01",
        },
    )
    assert t3.status_code == 201

    # Validation check: amount <= 0
    bad_tx = client.post(
        "/transactions",
        headers=headers_a,
        json={
            "title": "Freebie",
            "amount": 0,
            "type": "expense",
            "category": "Food",
            "occurred_at": "2026-12-05",
        },
    )
    assert bad_tx.status_code == 422
    assert "detail" in bad_tx.json()

    # Filter by month
    dec_list = client.get("/transactions?month=2026-12", headers=headers_a)
    assert dec_list.status_code == 200
    assert len(dec_list.json()) == 2

    # Filter by month + category + type
    food_exp = client.get(
        "/transactions?month=2026-12&category=food&type=expense",
        headers=headers_a,
    )
    assert food_exp.status_code == 200
    assert len(food_exp.json()) == 1
    assert food_exp.json()[0]["title"] == "Groceries"

    # User B cannot see or mutate User A's transactions
    b_list = client.get("/transactions?month=2026-12", headers=headers_b)
    assert b_list.status_code == 200
    assert b_list.json() == []

    b_patch = client.patch(
        f"/transactions/{t2_id}",
        headers=headers_b,
        json={"amount": 99.0},
    )
    assert b_patch.status_code == 404

    b_delete = client.delete(f"/transactions/{t2_id}", headers=headers_b)
    assert b_delete.status_code == 404

    # User A updates and deletes
    patch_res = client.patch(
        f"/transactions/{t2_id}",
        headers=headers_a,
        json={"amount": 150.25, "notes": "Weekly groceries"},
    )
    assert patch_res.status_code == 200
    assert patch_res.json()["amount"] == 150.25
    assert patch_res.json()["notes"] == "Weekly groceries"

    # Summary check before delete
    summary = client.get("/summary?month=2026-12", headers=headers_a)
    assert summary.status_code == 200
    s_data = summary.json()
    assert s_data["month"] == "2026-12"
    assert s_data["total_income"] == 4500.0
    assert s_data["total_expense"] == 150.25
    assert s_data["balance"] == 4349.75
    assert len(s_data["by_category"]) == 2

    # Delete transaction
    del_res = client.delete(f"/transactions/{t1_id}", headers=headers_a)
    assert del_res.status_code == 204


def test_budget_get_and_upsert(client):
    headers, _ = _register_and_login(client, "budget@example.com")

    # Initially unset
    initial = client.get("/budget?month=2026-12", headers=headers)
    assert initial.status_code == 200
    assert initial.json()["month"] == "2026-12"
    assert initial.json()["limit_amount"] is None

    # Invalid budget limit
    bad_put = client.put(
        "/budget",
        headers=headers,
        json={"month": "2026-12", "limit_amount": -100},
    )
    assert bad_put.status_code == 422

    # Create budget
    created = client.put(
        "/budget",
        headers=headers,
        json={"month": "2026-12", "limit_amount": 2000.0},
    )
    assert created.status_code == 200
    assert created.json()["limit_amount"] == 2000.0
    budget_id = created.json()["id"]

    # Update existing budget
    updated = client.put(
        "/budget",
        headers=headers,
        json={"month": "2026-12", "limit_amount": 2500.5},
    )
    assert updated.status_code == 200
    assert updated.json()["id"] == budget_id
    assert updated.json()["limit_amount"] == 2500.5

    fetched = client.get("/budget?month=2026-12", headers=headers)
    assert fetched.status_code == 200
    assert fetched.json()["limit_amount"] == 2500.5
