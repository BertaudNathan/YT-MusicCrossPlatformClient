"""Routes publiques de l'API v1."""

from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel, ConfigDict
from pydantic.alias_generators import to_camel

from ytmusic_server.application.get_service_info import GetServiceInfo

router = APIRouter(prefix="/v1")


class HealthResponse(BaseModel):
    status: Literal["ok"]


class InfoResponse(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    version: str
    api_version: str


def get_service_info(request: Request) -> GetServiceInfo:
    use_case: GetServiceInfo = request.app.state.get_service_info
    return use_case


@router.get("/health")
def health() -> HealthResponse:
    return HealthResponse(status="ok")


@router.get("/info", response_model_by_alias=True)
def info(use_case: Annotated[GetServiceInfo, Depends(get_service_info)]) -> InfoResponse:
    service_info = use_case()
    return InfoResponse(version=str(service_info.version), api_version=service_info.api_version)
