from datetime import datetime
from decimal import Decimal
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict


class CustomerCreate(BaseModel):
    name: str
    phone: str | None = None
    document: str | None = None


class CustomerResponse(BaseModel):
    id: UUID
    name: str
    phone: str | None = None
    document: str | None = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class VehicleCreate(BaseModel):
    customer_id: UUID
    plate: str
    model: str
    year: int | None = None


class VehicleResponse(VehicleCreate):
    id: UUID
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class InventoryPartCreate(BaseModel):
    name: str
    cost_price: Decimal
    selling_price: Decimal
    quantity: int
    min_quantity: int


class InventoryPartResponse(InventoryPartCreate):
    id: UUID
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class LaborServiceCreate(BaseModel):
    name: str
    price: Decimal
    estimated_time_minutes: int | None = None


class LaborServiceResponse(LaborServiceCreate):
    id: UUID
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ServiceOrderCreate(BaseModel):
    vehicle_id: UUID


class ServiceOrderResponse(BaseModel):
    id: UUID
    vehicle_id: UUID
    status: str
    total_amount: Decimal
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ServiceOrderItemCreate(BaseModel):
    part_id: UUID | None = None
    labor_id: UUID | None = None
    quantity: Decimal
    unit_price: Decimal


class ServiceOrderItemResponse(ServiceOrderItemCreate):
    id: UUID
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class QuoteShareLinkResponse(BaseModel):
    id: UUID
    token: str
    status: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class QuoteAction(BaseModel):
    action: Literal["APPROVED", "REJECTED"]


class PublicQuoteItem(BaseModel):
    description: str
    quantity: Decimal
    unit_price: Decimal
    line_total: Decimal


class PublicQuoteResponse(BaseModel):
    status: str
    total_amount: Decimal
    items: list[PublicQuoteItem]
