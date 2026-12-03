import math
import random

class Brain():

    def __init__(self, vision, player=None):

        self.vision = vision
        self.player = player
    
    # Check if selected move is valid based on stats
    def move_check(self, move):
        
        x = self.player.position.x
        y = self.player.position.y      # gets current tile location

        # adjusts location based on move
        if move == "East":
            x += 1
        elif move == "North":
            y -= 1
        elif move == "South":
            y += 1
        elif move == "NorthEast":        # adding for the visionclasses
            x += 1
            y -= 1
        elif move == "SouthEast":        # adding for the visionclasses
            x += 1
            y += 1
        else:
            return False

        # check first if next position is inside the map
        if not (0 <= y < len(self.vision.ter_list) and 0 <= x < len(self.vision.ter_list[y])):
            return False
        # terrain = self.vision.ter_list[x][y] # get terrain of next square
        # terrian stored as [r][col] so I think its actually [y][x] instead of [x][y]
        terrain = self.vision.ter_list[y][x]


        # checks stats with movement costs
        return (self.player.current_strength >= terrain.movement_cost
                and self.player.current_food >= terrain.food_cost
                and self.player.current_water >= terrain.water_cost)

    # The Brain will change the current
    # position of the player
    def move_player(self, move):

        # The move is east, then
        # move east
        if(move == "East"):

           self.player.position.x += 1
        
        # If move is north, then 
        # move north
        elif(move == "North"):

            self.player.position.y -= 1

        # If move is south, then
        # move south
        elif(move == "South"):

            self.player.position.y += 1

        elif move == "NorthEast":
            self.player.position.x += 1
            self.player.position.y -= 1

        elif move == "SouthEast":
            self.player.position.x += 1
            self.player.position.y += 1

        # As it enters the square
        # reduce the cost
        new_terrain = self.vision.ter_list[self.player.position.y][self.player.position.x]

        self.player.deduct_cost(new_terrain)

        # Also, as player enters, add the
        # bonuses of the terrain to
        # the player

        # Add food bonus
        new_terrain.item_bonus[0].add_food_bonus(self.player)

        # Add water bonus
        new_terrain.item_bonus[1].add_water_bonus(self.player)

        # Add gold bonus
        new_terrain.item_bonus[2].add_gold_bonus(self.player)

class Survival(Brain):

    def __init__(self, vision):

        super().__init__(vision)

    def make_move(self):

        # Right now, take the
        # easiest path
        
        best_move = self.vision.easiest_path()

        # try going east if possible
        if self.move_check("East"):
            best_move = "East"

        print(best_move)

        # Assign low stat
        low_stat = 15

        # Check if low on food
        if(self.player.current_food < low_stat):

            # Find the closest food
            best_move = self.vision.closest_food()

            # The best move is "None". Find the
            # the second best
            if(best_move == "None"):
                best_move = self.vision.second_closest_food()

            # If still None, then return "East"
            if(best_move == "None"):
                best_move = "East"

        # Check if low on water and is lower than food
        # originally overwritten lower food if water was also low
        if(self.player.current_water < low_stat and self.player.current_water < self.player.current_food):

            best_move = self.vision.closest_water()

            if(best_move == "None"):
                best_move = self.vision.second_closest_water()
            
            if(best_move == "None"):
                best_move = "East"

        
        # try another square if selected move is invalid
        if not self.move_check(best_move):
            for terrain, move in self.vision.field_vision:
                if self.move_check(move):
                    best_move = move
                    break

        
        # Check if low on strength or the best
        # move is to rest
        if(self.player.current_strength < low_stat or best_move == "Rest" or not self.move_check(best_move)):

            # Then rest in the current square
            print("Player rested!")

            # Reduce water and and food based on
            # current position of the terrain
            self.player.current_food -= max(1, self.vision.ter_list[self.player.position.y][self.player.position.x].food_cost // 2)

            if(self.player.current_food < 0):
                self.player.current_food = 0

            self.player.current_water -= max(1, self.vision.ter_list[self.player.position.y][self.player.position.x].water_cost // 2)
            
            if(self.player.current_water < 0):
                self.player.current_water = 0

            # Gain strength; adjust however you want
            strength = 2

            self.player.current_strength += strength

            if(self.player.current_strength > self.player.max_strength):
                self.player.current_strength = self.player.max_strength

            return

        self.move_player(best_move)
        return




# greedy brain (looks for gold)
class Greedy(Brain):
    def make_move(self):
        
        move = self.vision.closest_gold()

        if self.move_check(move):
            self.move_player(move)
        else:
            Survival.make_move(self)


# random brain (picks any random valid move)
class Random(Brain):
    def make_move(self):
        
        moves = []

        for terrain, move in self.vision.field_vision:
            if move not in moves and self.move_check(move):
                moves.append(move)
        
        # allow east even if vision cannot see it
        if self.move_check("East") and "East" not in moves:
            moves.append("East")


        if moves:
            self.move_player(random.choice(moves))
        else:
            Survival.make_move(self)

