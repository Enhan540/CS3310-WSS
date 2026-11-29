class Difficulty():

    def __init__(self, level):

        if(level == 1):
            self.multiplier = 0.6
        elif(level == 2):
            self.multiplier = 1.0
        elif(level == 3):
            self.multiplier = 1.3
        else:
            self.multiplier = 1.7

        