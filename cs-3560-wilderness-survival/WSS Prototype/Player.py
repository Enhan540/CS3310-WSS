class Player():

    def __init__(self, max_strength, max_water, max_food, current_strength,
                 current_water, current_food, position=None, current_gold=0,
                 brain=None, vision=None):
        self.max_strength = max_strength
        self.max_water = max_water
        self.max_food = max_food
        self.current_strength = current_strength
        self.current_water = current_water
        self.current_food = current_food
        self.current_gold = current_gold
        self.position = position
        self.brain = brain
        self.vision = vision

    # Deduct the amount of points based on the current
    # terrain where the player is
    def deduct_cost(self, terrain):

        self.current_strength -= terrain.movement_cost
        if(self.current_strength < 0):
            self.current_strength = 0

        self.current_water -= terrain.water_cost
        if(self.current_water < 0):
            self.current_water = 0

        self.current_food -= terrain.food_cost
        if(self.current_food < 0):
            self.current_food = 0

    # Print out what the player looks like
    def render(self):

        print("Pl", end="")

    # Display its stats
    def status(self):

        print(f"Strength: {self.current_strength} / {self.max_strength}")
        print(f"Water: {self.current_water} / {self.max_water}")
        print(f"Food: {self.current_food} / {self.max_food}")

    # function for ending game if stats drop below 0
    def is_dead(self):
        return self.current_water <= 0 or self.current_food <= 0