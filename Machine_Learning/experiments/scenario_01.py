from Machine_Learning.agents.customer import Customer
from Machine_Learning.inventory.product import available_products
from Machine_Learning.agents.customer_behavior import DefaultCustomerBehavior
from Machine_Learning.inventory.product import available_products
from Machine_Learning.inventory.market import Market

market = Market(available_products)

# Create customer
customer = Customer(name="Zorg", customer_id=1, budget=30, preferences=["food", "drinks"], mood="curious")

customer.enter_market()
print(f"{customer.name} is now {customer.state}.")

# Observe environment
observation = customer.observe(available_products)

print("\nCustomer Observation:")
print(observation)

# Make decision
behavior = DefaultCustomerBehavior()
decision = behavior.select_product(observation)

print("\nCustomer Decision:")
print(decision)

needs_help = behavior.ask_employee(observation)

print("\nCustomer Needs Assistance:")
print(needs_help)

if decision is not None:
    print("\n--- Checkout ---")
    market.purchase(decision["name"], customer)
else:
    print("\nNo suitable products available.")

customer.leave_market()
print(f"{customer.name} is now {customer.state}.")