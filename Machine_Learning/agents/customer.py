class Customer:
    def __init__(self, name, customer_id, budget, preferences=None, mood="neutral"):

        # Identity
        self.name = name
        self.customer_id = customer_id

        # Personal characteristics
        self.budget = budget
        self.preferences = preferences or []
        self.mood = mood

        # Internal state
        self.state = "outside"
        self.current_action = None
        self.purchase_history = []

    def enter_market(self):
        self.state = "shopping"
        print(f"{self.name} entered the market.")

    def observe(self, available_products):
        observation = {
            "budget": self.budget,
            "preferences": self.preferences,
            "mood": self.mood,
            "available_products": available_products
        }

        return observation

        
    def leave_market(self):
        self.state = "left"
        print(f"{self.name} left the market.")