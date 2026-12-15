Developer Documentation\

Project Overview\
Word Woven is a 2D roguelike word game developed using the Godot 4.7 engine software with\
GDscript. During monster encounters, the player will use letter tiles to create words, including\
adverbs, adjectives, nouns, and verbs. Words that are entered will be used to deal damage toward\
the monster and will be implemented into a victory story of their tale.\
Wordnet is used for validating user words and semantic analysis. If a word is not found in the\
lexicon, it will be denied and the user will be notified. Words that counter enemies'\
characteristics deal extra damage to the monster.\

Development Environment\
This project utilizes the following:\
● JSON – Storage of relic and enemy data.\
● Git/GitHub - Version control for team collaboration.\
● Godot 4.7 - Engine software.\
● GDScript – Programming language.\
● WordNet – Word validation.\

Game Architecture\
Word Woven is structured by several systems. The NLP system handles WordNet, story\
generation, and semantic scoring. The word system manages validation of words entered by user\
and letter tiles. The combat system handles the progression of turns, damage calculations, and\
enemies. A tavern system enables players to dismiss or purchase letters, to heal, and get ready\
for monster encounters going forward. Game data is stored in JSON files separately.\

Core Gameplay Loop\
Gameplay follows the loop below:\
Begin game -> Monster encounter -> Create words with letters -> Word validated -> Damage\
dealt -> Enemy retaliates -> Enemy defeated -> Reward is received -> Player goes to Tavern ->\
Player selects next monster battle -> Repeat until end boss -> Boss is defeated -> Game is won\

Testing and Debugging\
The project includes tests for the functionality of WordNet, word validation, letter leveling, tale\
generation, combat, tavern functionality, and player rewards. A developer overlay accessed by\
(F12, mac fn + F12) provides tools for testing damage, letters, gold, healing, and enemy tags.\

Running and Version Control\
This project must utilize Godot 4.7 or later versions. Developers may import game files directly\
into Godot to build and run the game. Team members use GitHub for collaborating where\
developers create branches for each feature, commit and push changes, and merge final changes\
into the main branch.\

Future Ideas\
● Add more biomes and with them new gameplay mechanics similar to the letters freezing\
in the tundra\
● Continue to build out gameplay mechanics revolving around strategy by utilizing the\
forge and dropped items\
● Add permanent upgrades as the player progresses through the game, and also add ways\
for difficulty to match the players progression\
● Integrate an online leaderboard\
● Have the ability to connect to friends list and look at their runs\

Developer Contact Information\
Kyle Thompson - lordmumford@gmail.com\
Brandon Liu - emailbrandonwl@gmail.com\
Tristen Baker - tristen.r.baker@gmail.com\
ZB Bishop - zbbtex@gmail.com
