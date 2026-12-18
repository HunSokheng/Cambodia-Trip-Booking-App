from contextlib import asynccontextmanager
from uuid import uuid4
from fastapi import Depends, FastAPI, Header, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session
from .config import get_settings
from .database import Base, engine, get_db
from . import models, schemas
from .security import create_access_token, decode_access_token, hash_password, verify_password

settings = get_settings()


@asynccontextmanager
async def lifespan(_: FastAPI):
    # Migrations are run by Render's pre-deploy command; never create production
    # tables implicitly at application startup.
    if settings.environment != "production":
        Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(\n    title=settings.app_name,\n    version="0.1.0",\n    lifespan=lifespan,\n    docs_url=None if settings.environment == "production" else "/docs",\n    redoc_url=None if settings.environment == "production" else "/redoc",\n    openapi_url=None if settings.environment == "production" else "/openapi.json",\n)
if settings.cors_origin_list:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=False,
        allow_methods=["GET", "POST", "PATCH", "DELETE"],
        allow_headers=["Authorization", "Content-Type", "Idempotency-Key"],
    )


@app.get("/health/live", tags=["health"])
def live():
    return {"status": "alive"}


@app.get("/health/ready", tags=["health"])
def ready(db: Session = Depends(get_db)):
    db.execute(text("SELECT 1"))
    return {"status": "ready"}


def current_user(authorization: str | None = Header(default=None), db: Session = Depends(get_db)):
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    subject = decode_access_token(authorization[7:])
    if subject is None or not subject.isdigit():
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    user = db.get(models.User, int(subject))
    if user is None or not user.is_active:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
    return user


@app.post("/v1/auth/register", response_model=schemas.UserResponse, status_code=201, tags=["auth"])
def register(payload: schemas.RegisterRequest, db: Session = Depends(get_db)):
    email = str(payload.email).lower()
    if db.query(models.User).filter(models.User.email == email).first():
        raise HTTPException(status_code=409, detail="Unable to create account with these details")
    user = models.User(email=email, full_name=payload.full_name.strip(), password_hash=hash_password(payload.password))
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@app.post("/v1/auth/login", response_model=schemas.TokenResponse, tags=["auth"])
def login(payload: schemas.LoginRequest, db: Session = Depends(get_db)):
    user = db.query(models.User).filter(models.User.email == str(payload.email).lower()).first()
    if user is None or not user.is_active or not verify_password(payload.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    token, expires = create_access_token(str(user.id))
    return schemas.TokenResponse(access_token=token, expires_in=expires)


@app.get("/v1/me", response_model=schemas.UserResponse, tags=["auth"])
def me(user: models.User = Depends(current_user)):
    return user


@app.get("/v1/destinations", response_model=list[schemas.DestinationResponse], tags=["catalog"])
def destinations(db: Session = Depends(get_db)):
    return db.query(models.Destination).filter(models.Destination.is_published.is_(True)).order_by(models.Destination.name).all()


@app.get("/v1/trips", response_model=list[schemas.TripResponse], tags=["catalog"])
def trips(db: Session = Depends(get_db)):
    return db.query(models.Trip).join(models.Destination).filter(
        models.Trip.is_published.is_(True), models.Destination.is_published.is_(True)
    ).order_by(models.Trip.id).all()


@app.post("/v1/bookings", response_model=schemas.BookingResponse, status_code=201, tags=["bookings"])
def create_booking(
    payload: schemas.BookingCreate,
    idempotency_key: str = Header(alias="Idempotency-Key", min_length=8, max_length=100),
    user: models.User = Depends(current_user),
    db: Session = Depends(get_db),
):
    existing = db.query(models.Booking).filter_by(user_id=user.id, idempotency_key=idempotency_key).first()
    if existing:
        return existing
    trip = db.get(models.Trip, payload.trip_id)
    if trip is None or not trip.is_published:
        raise HTTPException(status_code=404, detail="Trip not found")
    if payload.travellers > trip.max_group_size:
        raise HTTPException(status_code=422, detail="Traveller count exceeds group limit")
    booking = models.Booking(
        reference=f"REQ-{uuid4().hex[:12].upper()}",
        user_id=user.id,
        trip_id=trip.id,
        travellers=payload.travellers,
        contact_name=payload.contact_name.strip(),
        contact_email=str(payload.contact_email).lower(),
        special_requests=payload.special_requests.strip(),
        status="requested",
        payment_status="unpaid",
        idempotency_key=idempotency_key,
    )
    db.add(booking)
    db.commit()
    db.refresh(booking)
    return booking


@app.get("/v1/bookings", response_model=list[schemas.BookingResponse], tags=["bookings"])
def my_bookings(user: models.User = Depends(current_user), db: Session = Depends(get_db)):
    return db.query(models.Booking).filter_by(user_id=user.id).order_by(models.Booking.created_at.desc()).all()


@app.post("/v1/bookings/{booking_id}/cancel", response_model=schemas.BookingResponse, tags=["bookings"])
def cancel_booking(booking_id: int, user: models.User = Depends(current_user), db: Session = Depends(get_db)):
    booking = db.query(models.Booking).filter_by(id=booking_id, user_id=user.id).first()
    if booking is None:
        raise HTTPException(status_code=404, detail="Booking not found")
    if booking.status != "requested":
        raise HTTPException(status_code=409, detail="Booking cannot be cancelled in its current state")
    booking.status = "cancelled"
    db.commit()
    db.refresh(booking)
    return booking
