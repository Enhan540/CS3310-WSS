from Position import Position


# empty path and total costs
class Path:
    def __init__(self):
        self.moves = []
        self.positions = []
        self.movement_cost = 0
        self.water_cost = 0
        self.food_cost = 0


	# adding new move to path
    def add_step(self, current_pos, next_pos, terrain):
        dx = next_pos.x - current_pos.x
        dy = next_pos.y - current_pos.y

		# direction
        directions = {
            (0, -1): "MoveNorth",
            (0, 1): "MoveSouth",
            (1, 0): "MoveEast",
            (-1, 0): "MoveWest",
            (1, -1): "MoveNorthEast",
            (-1, -1): "MoveNorthWest",
            (1, 1): "MoveSouthEast",
            (-1, 1): "MoveSouthWest"
        }

	# sentry
        if (dx, dy) not in directions: # if not 
            raise ValueError("Invalid move")

		# save direction/position
        self.moves.append(directions[(dx, dy)])
        self.positions.append(Position(next_pos.x, next_pos.y))

        # add costs of new terrain square that we're moving into, water + food + movement
        self.movement_cost += terrain.movement_cost
        self.water_cost += terrain.water_cost
        self.food_cost += terrain.food_cost




	
    def get_path(self):
        return self.moves.copy()

    def get_next_move(self):
        if len(self.moves) == 0:
            return None
        return self.moves[0]

    def get_destination(self):
        if len(self.positions) == 0:
            return None
        return self.positions[-1]

    def get_movement_cost(self):
        return self.movement_cost

    def get_water_cost(self):
        return self.water_cost

    def get_food_cost(self):
        return self.food_cost

    def __len__(self):
        return len(self.moves)
