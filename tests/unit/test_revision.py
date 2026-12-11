import importlib
import version


def test_health_metadata_reports_image_revision(monkeypatch):
    with monkeypatch.context() as env:
        env.setenv("APP_REVISION", "test-revision")
        assert importlib.reload(version).response["revision"] == "test-revision"
    importlib.reload(version)
