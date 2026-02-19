from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.orm import Session

from .config import settings
from .database import get_db
from .models import User
from .routers import customers, inventory, labor, quotes, service_orders, vehicles, webhooks
from .security import create_access_token, verify_password

app = FastAPI(title=settings.app_name)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(customers.router, tags=["Customers"])
app.include_router(vehicles.router, tags=["Vehicles"])
app.include_router(inventory.router, tags=["Inventory"])
app.include_router(labor.router, tags=["Labor Services"])
app.include_router(service_orders.router, tags=["Service Orders"])
app.include_router(quotes.router, tags=["Quotes"])
app.include_router(webhooks.router, tags=["Webhooks"])


class LoginRequest(BaseModel):
    email: str
    password: str


class LoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "environment": settings.environment}


@app.post("/login", response_model=LoginResponse)
def login(payload: LoginRequest, db: Annotated[Session, Depends(get_db)]) -> LoginResponse:
    user = db.scalar(select(User).where(User.email == payload.email))

    if user is None or not verify_password(payload.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )

    token = create_access_token(user_id=user.id, tenant_id=user.tenant_id, role=user.role.value)
    return LoginResponse(access_token=token)
