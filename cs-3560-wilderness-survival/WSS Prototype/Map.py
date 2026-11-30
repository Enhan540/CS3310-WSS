import random
import math
from Position import Position
from Player import Player
class Map():

    def __init__(self, width, height, brain=None, vision=None, ter_list=None):

        # Width and height must not be negative
        self.width = width
        self.height = height

        # The map knows where the player is. Assign random values
        # for the max stats from 75 to 200
        start_value = 75
        end_value = 200

        max_strength = random.randint(start_value,end_value)
        max_water = random.randint(start_value,end_value)
        max_food = random.randint(start_value,end_value)

        # Assign random values for the current stats from 50
        # to max stats
        start_value = 50

        current_strength = random.randint(start_value,max_strength)
        current_water = random.randint(start_value,max_water)
        current_food = random.randint(start_value,max_food)

        # Assign the player's position to be in the leftmost
        # column of the map and calculate the middle of the
        # height
        middle = math.floor(self.height / 2)
        player_position = Position(0, middle)
            
        # Create the player and assign its position in
        # the map
        self.player = Player(max_strength, max_water, max_food,
                             current_strength, current_water,
                             current_food, player_position,
                             brain=brain, vision=vision)

        # Connect the player to the brain
        brain.player = self.player

        # Connect the player to the vision
        vision.player = self.player

        # The map is going to contain a list of
        # terrains
        self.ter_list = []

        if ter_list != None:
            self.ter_list = ter_list

    # Generate the map and the player's position
    def generate_map(self):

        for i in range(self.height):

            for j in range(self.width):

                # Print out the terrain's 
                # appearance
                self.ter_list[i][j].render()

                # Print out a dash
                print(" - ", end="")

                # If the player is in this
                # position, then render it.
                # Otherwise, print "N" as in
                # None
                if(self.player.position.x == j and self.player.position.y == i):
                    self.player.render()
                    print("| ", end="")
                else:
                    print("N | ", end="")

            # Print the next line
            print()

    # This is a method to check whether the player's
    # position has reached the rightmost column of
    # the map
    def check_win_condition(self):

        # We have width - 1 because we start from
        # index 0
        if(self.player.position.x == (self.width - 1)):

            # If the player made it to the end,
            # then return true
            return True
