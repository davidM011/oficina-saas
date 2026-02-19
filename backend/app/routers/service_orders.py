from decimal import Decimal
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/service-orders", response_model=schemas.ServiceOrderResponse)
def create_service_order(
    payload: schemas.ServiceOrderCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.ServiceOrderResponse:
    vehicle = db.get(models.Vehicle, payload.vehicle_id)
    if vehicle is None or vehicle.tenant_id != tenant_id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Vehicle not found")

    service_order = models.ServiceOrder(
        tenant_id=tenant_id,
        vehicle_id=payload.vehicle_id,
    )
    db.add(service_order)
    db.commit()
    db.refresh(service_order)
    return service_order


@router.get("/service-orders", response_model=list[schemas.ServiceOrderResponse])
def list_service_orders(
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> list[schemas.ServiceOrderResponse]:
    stmt = (
        select(models.ServiceOrder)
        .filter(models.ServiceOrder.tenant_id == tenant_id)
        .order_by(models.ServiceOrder.created_at.desc())
    )
    return list(db.scalars(stmt).all())


@router.post("/service-orders/{order_id}/items", response_model=schemas.ServiceOrderItemResponse)
def add_service_order_item(
    order_id: UUID,
    payload: schemas.ServiceOrderItemCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.ServiceOrderItemResponse:
    service_order = db.get(models.ServiceOrder, order_id)
    if service_order is None or service_order.tenant_id != tenant_id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Service order not found")

    item = models.ServiceOrderItem(
        tenant_id=tenant_id,
        service_order_id=order_id,
        part_id=payload.part_id,
        labor_id=payload.labor_id,
        quantity=payload.quantity,
        unit_price=payload.unit_price,
    )
    db.add(item)

    item_total = Decimal(payload.quantity) * Decimal(payload.unit_price)
    service_order.total_amount = Decimal(service_order.total_amount) + item_total

    db.commit()
    db.refresh(item)
    return item
