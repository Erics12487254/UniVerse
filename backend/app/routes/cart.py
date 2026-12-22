
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app.services.cart import add_to_cart, get_cart_summary

router = APIRouter()


class CartItemCreate(BaseModel):
    customer_id: int = Field(gt=0)
    product_id: int = Field(gt=0)
    quantity: int = Field(gt=0)


# Add product to cart
@router.post("/cart/items")
def add_cart_item(item: CartItemCreate):
    try:
        cart = add_to_cart(
            customer_id=item.customer_id,
            product_id=item.product_id,
            quantity=item.quantity
        )

        return cart

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )


# Get cart and calculate total
@router.get("/cart/{customer_id}")
def get_customer_cart(customer_id: int):
    try:
        return get_cart_summary(customer_id)

    except ValueError as error:
        raise HTTPException(
            status_code=404,
            detail=str(error)
        )
