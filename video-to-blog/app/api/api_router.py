"""
OmniScribe Studio — API Router Aggregator
Combines all API v1 endpoints into a unified router.
"""

from fastapi import APIRouter
from app.api.endpoints import health, generate, refine, cover

api_router = APIRouter()

api_router.include_router(health.router, tags=["Health"])
api_router.include_router(generate.router, tags=["Generation"])
api_router.include_router(refine.router, tags=["Refiner"])
api_router.include_router(cover.router, tags=["Cover Art"])
