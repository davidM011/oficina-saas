from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/customers", response_model=schemas.CustomerResponse)
def create_customer(
    payload: schemas.CustomerCreate,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.CustomerResponse:
    customer = models.Customer(
        tenant_id=tenant_id,
        name=payload.name,
        phone=payload.phone,
        document=payload.document,
    )
    db.add(customer)
    db.commit()
    db.refresh(customer)
    return customer


@router.get("/customers", response_model=list[schemas.CustomerResponse])
def list_customers(
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> list[schemas.CustomerResponse]:
    stmt = select(models.Customer).filter(models.Customer.tenant_id == tenant_id).order_by(models.Customer.created_at.desc())
    return list(db.scalars(stmt).all())
