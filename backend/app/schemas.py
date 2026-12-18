from pydantic import BaseModel, ConfigDict, EmailStr, Field


class RegisterRequest(BaseModel):
    email: EmailStr
    full_name: str = Field(min_length=2, max_length=120)
    password: str = Field(min_length=12, max_length=128)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int


class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    email: EmailStr
    full_name: str


class DestinationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    slug: str
    name: str
    name_km: str | None
    province: str
    description: str


class TripResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    destination_id: int
    title: str
    description: str
    price_usd_cents: int
    duration_days: int
    max_group_size: int


class BookingCreate(BaseModel):
    trip_id: int
    travellers: int = Field(ge=1, le=20)
    contact_name: str = Field(min_length=2, max_length=120)
    contact_email: EmailStr
    special_requests: str = Field(default="", max_length=2000)


class BookingResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    reference: str
    trip_id: int
    travellers: int
    status: str
    payment_status: str
