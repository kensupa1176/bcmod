from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, field_validator
from typing import List, Optional
import httpx
import logging

logging.basicConfig(level=logging.INFO)
log = logging.getLogger("daiko-api")

app = FastAPI(title="DaikoSync API", version="1.0.0")

VALID_KEYS = {
    "catfood", "xp", "nyankovitamin",
    "rare_ticket", "platinum_ticket", "silver_ticket",
    "rank",
}


class EditItem(BaseModel):
    key: str
    value: int

    @field_validator("key")
    @classmethod
    def key_must_be_valid(cls, v: str) -> str:
        if v not in VALID_KEYS:
            raise ValueError(f"unknown key: {v}. valid: {sorted(VALID_KEYS)}")
        return v

    @field_validator("value")
    @classmethod
    def value_must_be_positive(cls, v: int) -> int:
        if v < 0:
            raise ValueError("value must be >= 0")
        return v


class TransferRequest(BaseModel):
    transfer_code: str
    confirm_code: str
    country: str = "jp"  # "jp" or "en"
    edits: List[EditItem]

    @field_validator("country")
    @classmethod
    def country_must_be_valid(cls, v: str) -> str:
        if v not in ("jp", "en"):
            raise ValueError("country must be 'jp' or 'en'")
        return v


class TransferResponse(BaseModel):
    success: bool
    new_transfer_code: Optional[str] = None
    new_confirm_code: Optional[str] = None
    message: str


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.post("/transfer", response_model=TransferResponse)
async def process_transfer(req: TransferRequest):
    log.info("transfer request: country=%s edits=%s", req.country, [e.key for e in req.edits])

    # ---------- PONOS API integration (requires reverse-engineered endpoints) ----------
    # Step 1: POST transfer code to PONOS download endpoint to get save blob
    # Step 2: Decrypt save blob (PONOS-specific cipher, to be implemented)
    # Step 3: Patch the edit values into the decrypted save
    # Step 4: Re-encrypt
    # Step 5: POST to PONOS upload endpoint to get new transfer+confirm codes
    # ---------------------------------------------------------------------------------

    # Until the above is implemented, return a clear error.
    raise HTTPException(
        status_code=501,
        detail=(
            "PONOS API integration is not yet implemented. "
            "Implement steps 1-5 in main.py once you have the API details."
        ),
    )
