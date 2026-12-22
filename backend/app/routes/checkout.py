
from fastapi import APIRouter, HTTPException
from app.services.checkout import checkout_customer

router = APIRouter()


@router.post("/checkout/{customer_id}")
def checkout(customer_id: int):
    try:
        return checkout_customer(customer_id)

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )
