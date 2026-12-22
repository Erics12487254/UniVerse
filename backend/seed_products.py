
from app.database import SessionLocal
from app.models.product import Product


with SessionLocal() as db:

    # Check whether products already exist
    existing_product = db.query(Product).first()

    if existing_product is None:
        products = [
            Product(name="Space Burger", price=50, stock=20),
            Product(name="Galaxy Juice", price=30, stock=35),
            Product(name="Cosmic Pizza", price=80, stock=10)
        ]

        db.add_all(products)
        db.commit()

        print("Products inserted successfully!")

    else:
        print("Products already exist. Skipping insertion.")