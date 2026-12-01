class Difficulty():

    def __init__(self, level):

        if(level == 1):
            self.multiplier = 0.6
            self.max_strength, self.max_water, self.max_food = 150, 120, 110
        elif(level == 2):
            self.multiplier = 1.0
            self.max_strength, self.max_water, self.max_food = 120, 90, 90
        elif(level == 3):
            self.multiplier = 1.3
            self.max_strength, self.max_water, self.max_food = 100, 75, 75
        else:
            self.multiplier = 1.7
            self.max_strength, self.max_water, self.max_food = 80, 60, 60

        