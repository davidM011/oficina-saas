from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/inventory", response_model=schemas.InventoryPartResponse)
def create_inventory_part(
    payload: schemas.InventoryPartCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.InventoryPartResponse:
    part = models.InventoryPart(
        tenant_id=tenant_id,
        name=payload.name,
        cost_price=payload.cost_price,
        selling_price=payload.selling_price,
        quantity=payload.quantity,
        min_quantity=payload.min_quantity,
    )
    db.add(part)
    db.commit()
    db.refresh(part)
    return part


@router.get("/inventory", response_model=list[schemas.InventoryPartResponse])
def list_inventory_parts(
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> list[schemas.InventoryPartResponse]:
    stmt = (
        select(models.InventoryPart)
        .filter(models.InventoryPart.tenant_id == tenant_id)
        .order_by(models.InventoryPart.created_at.desc())
    )
    return list(db.scalars(stmt).all())
