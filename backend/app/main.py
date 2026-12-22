from fastapi import FastAPI
from app.routes.products import router as products_router
from app.routes.customers import router as customers_router
from app.routes.cart import router as cart_router
from app.routes.checkout import router as checkout_router
from app.routes.transactions import router as transactions_router
from app.database import engine, Base
from app.models.product import Product
from app.models.customer import Customer
from app.models.transaction import Transaction
from app.models.cart import Cart, CartItem

app = FastAPI(
    title="Galactic Mart API",
    description="Backend API for an AI-driven supermarket simulation",
    version="0.1.0"
)

Base.metadata.create_all(bind=engine)

app.include_router(products_router)
app.include_router(customers_router)
app.include_router(cart_router)
app.include_router(checkout_router)
app.include_router(transactions_router)

@app.get("/")
def home():
    return {
        "message": "Welcome to Galactic Mart!",
        "status": "running"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy"
    }