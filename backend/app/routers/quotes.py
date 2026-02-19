import secrets
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from .. import models, schemas
from ..database import get_db
from ..security import get_current_tenant_id

router = APIRouter()


@router.post("/quotes/generate/{order_id}", response_model=schemas.QuoteShareLinkResponse)
def generate_quote_link(
    order_id: UUID,
    db: Annotated[Session, Depends(get_db)],
    tenant_id: Annotated[UUID, Depends(get_current_tenant_id)],
) -> schemas.QuoteShareLinkResponse:
    service_order = db.get(models.ServiceOrder, order_id)
    if service_order is None or service_order.tenant_id != tenant_id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Service order not found")

    quote_link = models.QuoteShareLink(
        tenant_id=tenant_id,
        service_order_id=order_id,
        token=secrets.token_urlsafe(32),
    )
    db.add(quote_link)
    db.commit()
    db.refresh(quote_link)
    return quote_link


@router.get("/quotes/public/{token}", response_model=schemas.PublicQuoteResponse)
def get_public_quote(token: str, db: Annotated[Session, Depends(get_db)]) -> schemas.PublicQuoteResponse:
    quote_link = db.scalar(select(models.QuoteShareLink).where(models.QuoteShareLink.token == token))
    if quote_link is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Quote link not found")

    service_order = quote_link.service_order
    public_items: list[schemas.PublicQuoteItem] = []
    for item in service_order.items:
        if item.part is not None:
            description = item.part.name
        elif item.labor is not None:
            description = item.labor.name
        else:
            description = "Item"

        public_items.append(
            schemas.PublicQuoteItem(
                description=description,
                quantity=item.quantity,
                unit_price=item.unit_price,
                line_total=item.quantity * item.unit_price,
            )
        )

    return schemas.PublicQuoteResponse(
        status=quote_link.status.value,
        total_amount=service_order.total_amount,
        items=public_items,
    )


@router.post("/quotes/public/{token}/reply", response_model=schemas.QuoteShareLinkResponse)
def reply_public_quote(
    token: str,
    payload: schemas.QuoteAction,
    db: Annotated[Session, Depends(get_db)],
) -> schemas.QuoteShareLinkResponse:
    quote_link = db.scalar(select(models.QuoteShareLink).where(models.QuoteShareLink.token == token))
    if quote_link is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Quote link not found")

    quote_link.status = models.QuoteStatus(payload.action)

    if payload.action == "APPROVED":
        quote_link.service_order.status = models.ServiceOrderStatus.EM_EXECUCAO

    db.commit()
    db.refresh(quote_link)
    return quote_link
