
from app.database import SessionLocal
from app.models.product import Product
from app.models.customer import Customer
from app.models.cart import Cart
from app.models.transaction import Transaction
from app.services.cart import get_cart_summary


def checkout_customer(customer_id: int):
    summary = get_cart_summary(customer_id)

    if not summary["items"]:
        raise ValueError("Cart is empty")

    total = summary["total"]

    with SessionLocal() as db:
        customer = db.query(Customer).filter(
            Customer.id == customer_id
        ).first()

        if customer is None:
            raise ValueError("Customer not found")

        if customer.budget < total:
            raise ValueError("Not enough credits")

        cart = db.query(Cart).filter(
            Cart.customer_id == customer_id
        ).first()

        if cart is None:
            raise ValueError("Cart not found")

        # Validate stock
        for item in cart.items:
            product = db.query(Product).filter(
                Product.id == item.product_id
            ).first()

            if product is None:
                raise ValueError("Product no longer exists")

            if product.stock < item.quantity:
                raise ValueError(f"Not enough stock for {product.name}")

        # Deduct stock
        for item in cart.items:
            product = db.query(Product).filter(
                Product.id == item.product_id
            ).first()

            product.stock -= item.quantity

        # Deduct budget
        customer.budget -= total

        # Save transaction
        new_transaction = Transaction(
            customer_id=customer_id,
            items=summary["items"],
            total=total
        )

        db.add(new_transaction)

        # Clear cart items
        cart.items.clear()

        db.commit()
        db.refresh(new_transaction)

        transaction_data = {
            "id": new_transaction.id,
            "customer_id": new_transaction.customer_id,
            "items": new_transaction.items,
            "total": new_transaction.total
        }

        remaining_budget = customer.budget

    return {
        "message": "Checkout successful",
        "transaction": transaction_data,
        "remaining_budget": remaining_budget
    }
