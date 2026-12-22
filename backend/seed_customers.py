from app.database import SessionLocal
from app.models.customer import Customer


with SessionLocal() as db:

    existing_customer = db.query(Customer).first()

    if existing_customer is None:
        customers = [
            Customer(name="Space Explorer", budget=500),
            Customer(name="Galaxy Traveler", budget=300)
        ]

        db.add_all(customers)
        db.commit()

        print("Customers inserted successfully!")

    else:
        print("Customers already exist. Skipping insertion.")