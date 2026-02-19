from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from ..database import get_db
from ..models import Tenant

router = APIRouter()


class GatewayWebhookPayload(BaseModel):
    tenant_id: UUID
    event: str


@router.post("/webhooks/payment")
def payment_webhook(
    payload: GatewayWebhookPayload,
    db: Annotated[Session, Depends(get_db)],
) -> dict[str, str | bool]:
    tenant = db.get(Tenant, payload.tenant_id)
    if tenant is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Tenant not found")

    if payload.event == "PAYMENT_CONFIRMED":
        tenant.is_active = True
    elif payload.event == "PAYMENT_OVERDUE":
        tenant.is_active = False

    db.commit()

    return {"success": True, "tenant_id": str(payload.tenant_id), "event": payload.event}
