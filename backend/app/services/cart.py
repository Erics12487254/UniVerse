
from app.database import SessionLocal
from app.models.product import Product
from app.models.customer import Customer
from app.models.cart import Cart, CartItem


def add_to_cart(customer_id: int, product_id: int, quantity: int):
    with SessionLocal() as db:
        customer = db.query(Customer).filter(
            Customer.id == customer_id
        ).first()

        if customer is None:
            raise ValueError("Customer not found")

        product = db.query(Product).filter(
            Product.id == product_id
        ).first()

        if product is None:
            raise ValueError("Product not found")

        cart = db.query(Cart).filter(
            Cart.customer_id == customer_id
        ).first()

        if cart is None:
            cart = Cart(customer_id=customer_id)
            db.add(cart)
            db.flush()

        cart_item = db.query(CartItem).filter(
            CartItem.cart_id == cart.id,
            CartItem.product_id == product_id
        ).first()

        current_quantity = cart_item.quantity if cart_item else 0

        if current_quantity + quantity > product.stock:
            raise ValueError("Not enough stock available")

        if cart_item:
            cart_item.quantity += quantity
        else:
            cart_item = CartItem(
                cart_id=cart.id,
                product_id=product_id,
                quantity=quantity
            )
            db.add(cart_item)

        db.commit()

        return {
            "customer_id": customer_id,
            "product_id": product_id,
            "quantity": current_quantity + quantity
        }


def get_cart_summary(customer_id: int):
    with SessionLocal() as db:
        cart = db.query(Cart).filter(
            Cart.customer_id == customer_id
        ).first()

        if cart is None:
            raise ValueError("Cart not found")

        cart_items = []
        total = 0

        for item in cart.items:
            product = db.query(Product).filter(
                Product.id == item.product_id
            ).first()

            if product is None:
                raise ValueError("Product no longer exists")

            subtotal = product.price * item.quantity
            total += subtotal

            cart_items.append({
                "product_id": product.id,
                "product_name": product.name,
                "quantity": item.quantity,
                "unit_price": product.price,
                "subtotal": subtotal
            })

        return {
            "customer_id": customer_id,
            "items": cart_items,
            "total": total
        }
