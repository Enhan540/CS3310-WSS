from Map import Map
import Terrain
from Difficulty import Difficulty
import random

# Continuously, ask the user for the difficulty
while(True):

    # Ask the user for the difficulty
    difficulty = input("What is the preferred difficulty?\n" \
    "(easy/normal/medium/hard): ").lower()

    # Check if easy, normal, medium, or hard
    if(difficulty == "easy"):
        difficulty = Difficulty(1)
        break
    elif(difficulty == "normal"):
        difficulty = Difficulty(2)
        break
    elif(difficulty == "medium"):
        difficulty = Difficulty(3)
        break
    elif(difficulty == "hard"):
        difficulty = Difficulty(4)
        break

# Ask the user for the width and height of the map
width = int(input("What should the width of the map be?: "))
height = int(input("What should the height of the map be?: "))

# Width tells how many columns and heights tells how
# many rows
ter_list = [[None] * width for _ in range(height)]

# Initiate a random probability of the map. For 
# example, easy should mostly be plains or hard
# should mostly be swamp or desert
for i in range(height):

    for j in range(width):

        # The easier the difficulty, the higher the chance
        # to initiate the topmost terrain
        if(random.random() > 0.55 * difficulty.multiplier):
            ter_list[i][j] = (Terrain.Plains(difficulty))
        elif(random.random() > 0.50 * difficulty.multiplier):
            ter_list[i][j] = (Terrain.Forest(difficulty))
        elif(random.random() > 0.45 * difficulty.multiplier):
            ter_list[i][j] = (Terrain.Desert(difficulty))
        elif(random.random() > 0.40 * difficulty.multiplier):
            ter_list[i][j] = (Terrain.Swamp(difficulty))
        else:
            ter_list[i][j] = (Terrain.Mountain(difficulty))

# Assign the map
wss_map = Map(width, height, ter_list=ter_list)

wss_map.generate_map()

