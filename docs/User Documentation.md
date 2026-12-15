# Word Woven — User Documentation

Cast words to defeat monsters and recover the Ember Word from the Frost Wyrm.

## Match the part of speech

Check the prompt **every turn**. Type a matching word and press **Enter** or click **Cast**.

| Noun | Verb (base form) | Adjective | Adverb |
| --- | --- | --- | --- |
| flame | melt | warm | quickly |

**Word rejected?** Try another word without losing a turn. Use at least two letters (A–Z) and avoid repeating a word in the same fight.

## Explore the map

On **Chart Your Course**, click an available route. Use the legend to spot unexplored paths and look for **Side Quests** along the way to the boss.

## Use Heat in the Tundra

In **Frostveil Expanse**, letters can freeze and block a word. Cast other valid words to earn **Heat**. Once you have enough, **click the frozen letter** to melt the ice and use it again.

[Setup](#launch-the-game-from-github) · [Start a journey](#start-a-journey) · [Combat](#cast-your-first-word) · [Tavern](#after-a-victory) · [Controls](#controls-and-settings) · [Troubleshooting](#troubleshooting)

## Launch the game from GitHub

You’ll need a keyboard, a mouse or trackpad, and the standard edition of [Godot 4.7](https://godotengine.org/download/). The repository includes the English dictionary used during play.

1. On the GitHub repository page, select **Code → Download ZIP**. Extract the entire ZIP to a folder on your computer.
2. Open Godot’s Project Manager, select **Import**, and choose the extracted folder’s `project.godot` file.
3. Open the project and wait for Godot to finish importing the game assets.
4. Press **F5** or click **Run Project**. When the main menu appears, wait for **Consulting the lexicon...** to disappear.

On later visits, open the project from Godot’s project list and press **F5**.

## Start a journey

1. Select **Begin the Tale**. Choose **Story Mode** for a six-encounter journey with branching routes, side events, and a final boss.
2. Select **Frostveil Expanse**, then **Begin Journey**. Regions marked **Coming Soon** are unavailable.
3. Click through the introduction. When the bag appears, click it to draw your starting letters. Follow the prompts to pack them and begin.
4. On **Chart Your Course**, select an available route. Follow the map legend to distinguish open paths from hidden or cleared encounters.
5. In your first battle, use **Next** to step through the tutorial or **Skip** to start playing.

For a continuous challenge, choose **Endless Mode**. You face randomized opponents, gain powers faster, and visit the tavern every five waves. Try to survive as many waves as possible.

## Cast your first word

Read the prompt above the word entry area. Type a matching English word, then press **Enter** or click **Cast**. You can use letters outside your hand. Drawn letters are stronger.

| Prompt | What to type | Examples |
| --- | --- | --- |
| Noun | A person, place, thing, or idea | river, flame |
| Verb | An action in its base form | melt, run |
| Adjective | A word that describes a noun | warm, bright |
| Adverb | A word that describes how something happens | quickly, softly |

**Example turn.** Suppose the enemy has the trait *fiery* and the prompt asks for a noun. Try **water**. It matches the prompt and counters the enemy’s trait. Even if your hand lacks a W, you can still type it. If the prompt asks for a verb, try **cool** instead.

An accepted word deals damage. If the enemy survives, it can retaliate. Watch your health and check the next prompt before typing again. A rejected word costs no turn. Read the message, edit the word, and try again.

### Make each turn count

- **Use your hand.** Each drawn tile you use gains a level after the word resolves. Duplicate copies level separately. An undrawn letter contributes 20% of its base power and gains no level.
- **Check two kinds of weakness.** A word’s meaning can counter an enemy trait. Separately, the elements on your drawn letters interact with enemy weaknesses and resistances. A valid word can still damage the enemy without a counter.
- **Watch Quick-cast.** The displayed multiplier shows the damage bonus for casting quickly.
- **Manage the cold.** If a frozen letter blocks your word, try a synonym while you [build up Heat](#use-heat-in-the-tundra).

## After a victory

Read the story woven from your words and choose a free power when offered. Powers stack, so check which elements appear often in your party before choosing. For example, a Fire bonus is most useful if you regularly cast words with Fire tiles.

At **The Inkwell Tavern**, check your health and gold before spending. Use the arrows to look around.

| If you want to… | What to do |
| --- | --- |
| Recover health | Visit the bartender and choose a meal. Check its cost and healing before buying. |
| Add a useful letter | Visit the letter dealer, inspect the available recruits, and select one you can afford. |
| Combine letter tiles | Visit the **Forge** and look for eligible tiles of the same level. |
| Play a side game | Select **Minigames** and follow the instructions for the activity you choose. |
| Continue the journey | Return to the tavern hall and select **Leave Tavern**. Choose an available path when the map appears. |

If your health reaches zero, the run ends. Start another tale to try a different route or combination of letters and powers.

## Controls and settings

| Control | Action |
| --- | --- |
| Mouse or trackpad | Select menu options, routes, tiles, and rewards |
| A–Z | Type your word during combat |
| Backspace | Correct a typing mistake |
| Enter or **Cast** | Submit the word |
| Esc | Open the pause menu during play |

Choose **Settings** from the main menu or pause menu to change the display mode and adjust master, music, and sound effect volumes. Choose **Resume** to return to play. From the main menu, **Extras** opens achievements, the leaderboard, and cosmetics.

## Troubleshooting

| Message or problem | What to try |
| --- | --- |
| **Too short** or **Letters only** | Enter at least two letters, A–Z. Remove spaces, hyphens, apostrophes, and numbers. |
| **Already played this fight** | Choose a different word. You can reuse the original in a later encounter. |
| **Not in the lexicon** | Check the spelling or try a common synonym. The game checks words against its built-in WordNet dictionary. |
| **Use a base-form verb** | Try **run** instead of **ran** or **running**. |
| **Cast** is unavailable | Finish or skip the tutorial, then wait for your turn. Click the word entry area if typing does nothing. |
| **Lexicon failed to load** | Check that you extracted the full project, including `assets/wordnet/dict`. Reopen the project, let the import finish, and press **F5** again. |
