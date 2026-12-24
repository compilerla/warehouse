"""Tests for secrets resolution."""

import os
from unittest.mock import patch

from ingestion.base import secrets


class TestGetSecret:
    def test_returns_value_when_env_var_set(self):
        """Test that get_secret returns the env var value."""
        with patch.dict(os.environ, {"TOGGL_API_TOKEN": "secret123"}):
            result = secrets.get_secret("TOGGL_API_TOKEN")
        assert result == "secret123"

    def test_returns_none_when_env_var_not_set(self):
        """Test that get_secret returns None for missing secrets."""
        with patch.dict(os.environ, {}, clear=True):
            result = secrets.get_secret("MISSING_SECRET")
        assert result is None
