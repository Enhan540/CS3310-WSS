import math

class Item():

    def __init__(self, difficulty, repeating):

        self.repeating = repeating
        self.difficulty = difficulty

        # This is to run the bonus one time
        # when repeating is false
        self.one_time = True

class Trader(Item):

    pass

class Water(Item):

    def __init__(self, difficulty, water_bonus, repeating):
        
        super().__init__(difficulty, repeating)

        # Check if the decimal value of the bonus is
        # greater than 0.5. If so, then use ceil.
        # Otherwise, use floor
        water_bonus = water_bonus / difficulty.multiplier
        
        # % cuts the left integers. // cuts
        # the right integers based on the tenths
        # position
        if(water_bonus % 1 >= 0.5):
            self.water_bonus = math.ceil(water_bonus)
        else:
             self.water_bonus = math.floor(water_bonus)

    def add_water_bonus(self, player):

        # If repeating is true, then continue
        if(self.repeating):
            pass

        # else if it is not repeating, but not yet
        # one time, then continue one time
        elif(self.one_time):
            self.one_time = False
        
        # else if it is not repeating and already
        # spent the one time, then return
        else:
            return

        # Assure that it can't get over its 
        # max stat
        if(player.current_water + self.water_bonus > player.max_water):
            player.current_water = player.max_water
            return

        # Otherwise, add the value as per usual
        player.current_water += self.water_bonus


class Food(Item):

    def __init__(self, difficulty, food_bonus, repeating):
        
        super().__init__(difficulty, repeating)

        food_bonus = food_bonus / difficulty.multiplier

        if(food_bonus % 1 >= 0.5):
            self.food_bonus = math.ceil(food_bonus)
        else:
            self.food_bonus = math.floor(food_bonus)

    def add_food_bonus(self, player):

        # If repeating is true, then continue
        if(self.repeating):
            pass

        # else if it is not repeating, but not yet
        # one time, then continue one time
        elif(self.one_time):
            self.one_time = False
        
        # else if it is not repeating and already
        # spent the one time, then return
        else:
            return
        
        # Assure that it can't get over its 
        # max stat
        if(player.current_food + self.food_bonus > player.max_food):
            player.current_food = player.max_food
            return
        
        # Otherwise, add the value as per usual
        player.current_food += self.food_bonus

class Gold(Item):

    def __init__(self, difficulty, gold_bonus, repeating=False):
        
        super().__init__(difficulty, repeating)

        gold_bonus = gold_bonus / difficulty.multiplier

        if(gold_bonus % 1 >= 0.5):
            self.gold_bonus = math.ceil(gold_bonus)
        else:
            self.gold_bonus = math.floor(gold_bonus)

    def add_gold_bonus(self, player):

        # If repeating is true, then continue
        if(self.repeating):
            pass

        # else if it is not repeating, but not yet
        # one time, then continue one time
        elif(self.one_time):
            self.one_time = False
        
        # else if it is not repeating and already
        # spent the one time, then return
        else:
            return
        
        # Gold does not have a limit
        player.current_gold += self.gold_bonus