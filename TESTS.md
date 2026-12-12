# Tests to run

Everything here needs the mod loaded in a real game, so none of it has been tested yet. For anything that mentions log.txt, turn debug on in MCM first. If something doesn't behave the way it says here, that's a bug.

The console snippets go in the Script Extender console, on the server side.

## Open questions

These came up while going through the code, but only playing can settle them.

- The Absolute troops (Creche, round 3 of the Death Shepherd fight) and Bogsnap (Wildlands, round 2 of the fight with Buthir) both run in, then join the fight once they arrive. That last step sits on a timer, and nothing picks it up again after a load. Save while they're running in, reload, and see whether they still join.
- Nothing stops BODE from going off more than once. Read it, close it, then run this. If it prints 0, every close spawns another pair of demons.

  ```lua
  _P(IsDestroyed("803e4140-5d5d-45d1-bc01-af309f8d94ee"))
  ```

- When a Team Trajectile member goes down and gets back up, do they actually run to their escape spot, or teleport there? If they teleport, the run-off may need to go through `Patrols.MoveTo` like the other scripted moves.

## Everywhere

- The Gondola and Gish'ra spotting lines still show over the player's head, and the console stays free of `has no property named 'Name'` lines.
- With debug on, log.txt keeps filling up, and new lines land in it within about half a second.
- Team Trajectile still bark when they run off.
- Load a level with Team Trajectile turned off, then tick it on: the trio should turn up straight away. Check the Creche level and every level after it. The mountain goblins in the Creche level and the toilet guy in Act 2 should do the same, and the chicken should get kicked once a second, not twice. Unticking any of them mid-level should still hide them.
- Patrols pick up where they left off after a load. The minotaur and the duergar patrol are the easiest to watch.

## Encounter items

Turn the encounter off and load its level. The item should be gone, and the log should say it hid 1. Tick the encounter back on and the item comes back.

- Voyeur barrel (Wildlands 21)
- Red dragon tombstone (Wildlands 33)
- Cave-in rock (Wildlands 37)
- Grym tombstone (Wildlands 43)
- BODE (Rivington 6)

If BODE can be picked up, there's one more: take it without reading it while 6 is on, untick 6, reload, and see where the book ends up. Hiding an item that's sitting in someone's inventory hasn't been tried.

## Team Trajectile

- Down one of them, let them finish running off, then reload. The other two should still be there, and once all three are down, the next act's trio should turn up.
- Save while one of them is running off, then reload. They should stand there for about two seconds, sprint off and poof. If the save came after their bark, they bark again. Then, in the Wildlands, load that same save with Team Trajectile turned off and tick it back on: the one who was running off should stay gone.
- In the Lower City, start the fight and kill one of them outright before any of them starts a turn under 50 HP. All three should still end up in the cell. This kills Adam:

  ```lua
  Die("6d0c7554-12aa-4f16-bb96-78dff9ca6709", 0, GetHostCharacter(), 0, 1, 500)
  ```

## Act 1

- The goblin scout ambush, the drow assassins, the chicken run and the backdoor gnolls all start when someone gets spotted. Each should still go off the way it always has.
- Turn encounter 31 off and start the front-door fight with the Flind. The log should say `Saved HiddenEncounters.WLD_31: nil`, and ticking 31 back on afterwards should leave the backdoor gnolls gone. With 31 on, the fight should play out as before.
- Oof still joins Zevlor's fight after Za'krug blows his horn.
- After the fireballs, the Servants of Lolth still go for the closest party member.

## Act 1b

- Everyone within 30 m of the gondola lever gets the Perception roll when the gondola comes up. If nobody's in range, nobody rolls. It used to be the host every time.
- Get the Dawnmaster to 200 HP or less while the whole party is more than 30 m away. On each of his turns, the log should say nobody's in range. Walk within 30 m and the rolls and his blessing should happen, with the strike coming on his next turn. This sets his HP to 200 once the fight's on:

  ```lua
  SetHitpoints("e4c919df-5e52-4a68-ab65-4d550debfcdb", 200)
  ```

- Start a fight at the checkpoint and the gith prisoners should break out and join in, same as before. Fights anywhere else on the level shouldn't set it off.
- Turn encounter 10 off, start the checkpoint fight, then tick 10 back on while it's still going. The prisoners should break out as soon as you tick it.

## Act 2

- Attack Balthazar during his first appearance in town. The attacker's turn should end on the spot and their concentration should break. Their next turn comes as normal.
