import pytest
from app import app


def test_index():
    tester = app.test_client()
    response = tester.get('/')
    assert response.status_code == 200
    assert b"Goodbye, World!" in response.data  # deliberately wrong to test the failure e-mail
