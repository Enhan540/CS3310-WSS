from typing import override
import Item
import random

class Terrain():

    # Each terrain has a movement cost, water cost
    # food cost, position, and a bonus item
    def __init__(self, difficulty, movement_cost, water_cost, 
                 food_cost, position=None):

        self.water_cost = water_cost
        self.movement_cost = movement_cost
        self.food_cost = food_cost
        self.difficulty = difficulty
        self.position = position

        self.trader = None

    # Print out what the terrain looks like
    def render(self):
        pass


class Plains(Terrain):

    def __init__(self, difficulty, movement_cost=1, water_cost=1, food_cost=1):

        super().__init__(difficulty, movement_cost, water_cost, food_cost)

        # Set a random probabilty of setting the repeating to each item
        food_bool = random.random() < (0.85 / difficulty.multiplier)  # food has 85% chance of repeating
        water_bool = random.random() < (0.55 / difficulty.multiplier) # water has 55%

        # This terrain is going to provide 4 food, 2 water, 1 gold.
        # Gold has no repeating because gold can never be generated
        # as easily
        self.item_bonus = [Item.Food(difficulty, 4, food_bool),
                           Item.Water(difficulty, 2, water_bool),
                           Item.Gold(difficulty, 1)]

    # Override the render function
    @override
    def render(self):

        print("P", end="")


class Mountain(Terrain):

    def __init__(self, difficulty, movement_cost=4, water_cost=2, food_cost=3):

        super().__init__(difficulty, movement_cost, water_cost, food_cost)

        food_bool = random.random() < 0.20 / difficulty.multiplier 
        water_bool = random.random() < 0.45 / difficulty.multiplier

        self.item_bonus = [Item.Food(difficulty, 1, food_bool),
                           Item.Water(difficulty, 2, water_bool),
                           Item.Gold(difficulty, 4)]
        
    # Override the render function
    @override
    def render(self):

        print("M", end="")

class Desert(Terrain):

    def __init__(self, difficulty, movement_cost=2, water_cost=4, food_cost=2):

        super().__init__(difficulty, movement_cost, water_cost, food_cost)

        food_bool = random.random() < 0.05 / difficulty.multiplier
        water_bool = random.random() < 0.10 / difficulty.multiplier

        self.item_bonus = [Item.Food(difficulty, 1, food_bool),
                           Item.Water(difficulty, 1, water_bool),
                           Item.Gold(difficulty, 3)]

    # Override the render function
    @override
    def render(self):

        print("D", end="")

class Swamp(Terrain):

    def __init__(self, difficulty, movement_cost=3, water_cost=3, food_cost=2):

        super().__init__(difficulty, movement_cost, water_cost, food_cost)

        food_bool = random.random() < 0.65 / difficulty.multiplier 
        water_bool = random.random() < 0.90 / difficulty.multiplier

        self.item_bonus = [Item.Food(difficulty, 2, food_bool),
                           Item.Water(difficulty, 4, water_bool),
                           Item.Gold(difficulty, 1)]

    # Override the render function
    @override
    def render(self):

        print("S", end="")

class Forest(Terrain):

    def __init__(self, difficulty, movement_cost=2, water_cost=2, food_cost=1):

        super().__init__(difficulty, movement_cost, water_cost, food_cost)

        food_bool = random.random() < 0.80 / difficulty.multiplier  
        water_bool = random.random() < 0.70 / difficulty.multiplier

        self.item_bonus = [Item.Food(difficulty, 3, food_bool),
                           Item.Water(difficulty, 3, water_bool),
                           Item.Gold(difficulty, 2)]
        
    # Override the render function
    @override
    def render(self):

        print("F", end="")