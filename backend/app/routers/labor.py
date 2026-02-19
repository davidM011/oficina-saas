from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/labor", response_model=schemas.LaborServiceResponse)
def create_labor_service(
    payload: schemas.LaborServiceCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.LaborServiceResponse:
    labor_service = models.LaborService(
        tenant_id=tenant_id,
        name=payload.name,
        price=payload.price,
        estimated_time_minutes=payload.estimated_time_minutes,
    )
    db.add(labor_service)
    db.commit()
    db.refresh(labor_service)
    return labor_service


@router.get("/labor", response_model=list[schemas.LaborServiceResponse])
def list_labor_services(
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> list[schemas.LaborServiceResponse]:
    stmt = (
        select(models.LaborService)
        .filter(models.LaborService.tenant_id == tenant_id)
        .order_by(models.LaborService.created_at.desc())
    )
    return list(db.scalars(stmt).all())
