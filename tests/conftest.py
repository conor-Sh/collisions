import pytest

from src.ingest import connect, run_ingest


@pytest.fixture(scope="session")
def db():
    """Connection to the local Docker Postgres, with the data loaded once.

    Running ingest here (it is idempotent) means the tests do not care whether
    the database was empty or already loaded before they started.
    """
    with connect() as conn:
        run_ingest(conn)
        yield conn
