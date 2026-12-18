import asyncio
import contextlib
import logging
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from .config import get_settings
from .emergency import escalate_due
from .routes import admin, guardian, responder, user
from .store import get_store

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
log = logging.getLogger("gpvc")


async def _escalation_loop(interval: int, retention_days: int):
    ticks = 0
    while True:
        await asyncio.sleep(interval)
        try:
            store = get_store()
            ids = await asyncio.to_thread(escalate_due, store)
            if ids:
                log.info("escalated %d alerts", len(ids))
            ticks += 1
            if ticks % 120 == 0:
                await asyncio.to_thread(store.purge_old_locations, retention_days)
        except Exception:
            log.exception("escalation loop error")


@contextlib.asynccontextmanager
async def lifespan(app: FastAPI):
    s = get_settings()
    task = asyncio.create_task(
        _escalation_loop(s.escalation_check_interval_seconds, s.location_retention_days))
    yield
    task.cancel()


def create_app() -> FastAPI:
    s = get_settings()
    app = FastAPI(title="GPVC API", version="0.1.0", lifespan=lifespan)
    app.add_middleware(CORSMiddleware, allow_origins=s.cors_origins.split(","),
                       allow_methods=["*"], allow_headers=["*"])
    app.include_router(user.router)
    app.include_router(admin.router)
    app.include_router(guardian.router)
    app.include_router(responder.router)
    static = Path(__file__).parent / "static"
    app.mount("/admin", StaticFiles(directory=static, html=True), name="admin")

    @app.get("/healthz")
    def healthz():
        return {"ok": True}

    return app


app = create_app()
