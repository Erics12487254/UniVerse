import random

class DefaultCustomerBehavior:
    def __init__(self):
        self.state = "idle"

    def select_product(self, observation):

        affordable_products = [
            product
            for product in observation["available_products"]
            if product["price"] <= observation["budget"]
        ]

        preferred_products = [
            product
            for product in affordable_products
            if product["category"] in observation["preferences"]
        ]

        if not preferred_products:
            return None

        return random.choice(preferred_products)

    def ask_employee(self, observation):
        # Simulate asking an employee for help
        if observation["mood"] == "confused":
            return True

        return False
