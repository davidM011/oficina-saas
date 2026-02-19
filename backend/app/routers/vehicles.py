from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/vehicles", response_model=schemas.VehicleResponse)
def create_vehicle(
    payload: schemas.VehicleCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.VehicleResponse:
    customer = db.get(models.Customer, payload.customer_id)
    if customer is None or customer.tenant_id != tenant_id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Customer not found")

    vehicle = models.Vehicle(
        tenant_id=tenant_id,
        customer_id=payload.customer_id,
        plate=payload.plate,
        model=payload.model,
        year=payload.year,
    )
    db.add(vehicle)
    db.commit()
    db.refresh(vehicle)
    return vehicle


@router.get("/vehicles", response_model=list[schemas.VehicleResponse])
def list_vehicles(
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> list[schemas.VehicleResponse]:
    stmt = select(models.Vehicle).filter(models.Vehicle.tenant_id == tenant_id).order_by(models.Vehicle.created_at.desc())
    return list(db.scalars(stmt).all())
