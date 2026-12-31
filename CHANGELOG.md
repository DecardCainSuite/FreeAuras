## Free Auras 1.4.1

- **New icon**: the whole Free suite has new icons, one object per addon in the same colours, easier to tell apart in the AddOns list and in Free Hub.

## Free Auras 1.4.0

- **Free UI layout**: the Rogue pack goes to the place the layout keeps for it, between the swing bars and the cast bar. Every pack keeps its layout place after a reload, a pack update and a change of interface scale or resolution; a pack you move yourself stays where you put it.
- Free UI can open the import of your class pack from its window.
- **Drop-down lists in Free Hub**: clicking a line of an open list works again.

## Free Auras 1.3.1

- **Narrower options**: rows, tabs and the side list are tighter, so the options fit in a much smaller Free Hub window.

## Free Auras 1.3.0

- **Columns after a fight**: a pack layout applied during a fight (login, reload, layout change) is placed as soon as the fight ends.

## Free Auras 1.2.2

- **Packs follow your auras in combat** (all class columns, Rogue and Shaman columns included): what the game hides from addon code in a fight is now drawn by the game's own aura slots, as the Warrior and Shaman packs already do for buffs:
  - **Paladin**: the seal (its icon and gold ring), your Judgement on the target (pink ring) and Seal echo now keep updating in combat.
  - **Procs on the sides** (blades, crescents, wisps, leaves...) light up in combat.
  - **Spells lit by a proc** get a gold border in combat.
  - **Auras, aspects and other buffs to click**: the active one stays outlined in combat.
- Packs: classes 1.0.11, Rogue and Shaman columns 1.0.12 (Update in /fauras).

## Free Auras 1.2.1

- **Every pack runs only on its class**: the auras check your class themselves (the class load setting was not always applied, so a Rogue pack also ran on a Warrior).
- **Your buffs, in combat** (Battle Shout, Lightning Shield, Death Wish, Barkskin, Sweeping Strikes...): shown by ForeverAuras' native aura slot, filled by the game itself, as in the Shaman pack: the real time left, in combat too, and a buff cast again (by you or by someone else) starts again at once. The Battle Shout / shield bar empties as the buff runs out (driven by the game) and turns red only when the buff is really missing.
- **Your debuffs on the target, in combat** (Rend, Hamstring, Demoralizing Shout, stuns, stings...): the same native slot on the icon, following your target.
- **Timer lines, in combat** (Rake, Rip, Serpent Sting, Shadow Word: Pain, Corruption, Slice and Dice, Rupture, Flame Shock...): each line is drained by the game itself over the effect's own duration, with its time written at the end of the line; a refresh starts it again at once. Sunder Armor and Lacerate: their time left is written by the game too.
- **Overpower, Revenge, Execute, Counterattack...** light up from the game's glow events too, which stay readable in combat.
- **The column grows upward** from its place (above the cast bar) as you learn spells: it no longer runs onto the cast bar and the swing timers.
- **Free UI layout**: the class column (one-column packs) moves to the place the Free UI layout keeps for it, above the cast bar.
- **Windows**: the Free Auras window closes when a fight starts and opens again after it.
- Packs updated: Rogue 1.1.5, Shaman 1.0.11, Rogue and Shaman columns 1.0.11, the seven other classes 1.0.10 (Update in Free Auras).

## Free Auras 1.2.0

- **Seven new class packs** (new), one aura each: a column under your character, built on one shared engine, with a Demo mode that plays a fake fight:
  - **Warrior**: stances to click, Sunder Armor as hand-drawn strokes on your target, rage showing what a queued Heroic Strike or Cleave will take, main-hand and off-hand swing timers, the main row of your stance (Overpower, Revenge and Execute light up, with blades on both sides), cooldowns with their effect, and a Battle Shout bar;
  - **Paladin**: your seal in a medallion (gold ring: the seal's time; pink ring: your Judgement on the target; dashed ring: Seal echo), mana with the 5-second rule, swing, the main row, defensives, and your auras to click;
  - **Hunter**: Auto Shot as a bow drawn tight, red at the end where an Aimed Shot or Multi-Shot would clip it; mana, your pet's health, focus and happiness, stings and Hunter's Mark on one time scale, shots, traps, aspects to click and the ammo left;
  - **Mage**: Forever's four arcane charges as runes on an arc, mana with the 5-second rule, procs lighting their spell (Heating Up, Fingers of Frost, Missile Barrage) with cold and fire glows on the sides, and defensives;
  - **Priest**: Power Word: Shield as a bubble that cracks as it runs out, Weakened Soul as a dark ring, your damage over time on one scale, who has your Shield and your Renew, the main row and utility;
  - **Warlock**: your damage over time as burning fuses on one time scale (red when less than a cast is left), soul shards with Healthstone and Soulstone, mana, your demon, Nightfall and Decimation lighting their spell;
  - **Druid**: forms to click, a column that follows your form (combo points or Lacerate as strokes, the power of the form with your real mana under it, leaves for the form changes your mana still allows), Clearcasting, Nature's Grace and Eclipse on the sides.
- **Range** for the ranged classes (Hunter, Mage, Priest, Warlock): the distance to your enemy target, green in range of your main spell, red out of range (orange in the hunter's dead zone), and icons turning red when their spell is out of range; both can be turned off.
- **Preview** (new): a Preview button on each pack card (and `/fauras preview <pack>`, `/fauras preview off`) shows the pack moving in its Demo mode, whatever your class, without installing it; drag the bar over it to move it, click it to close. Every pack, the Rogue one included (its six real auras run on a simulated game).
- **Rogue column** and **Shaman column** (new): two more packs built the same way, next to the existing Rogue and Shaman packs: combo points or Maelstrom Weapon as strokes, energy or mana, swing timers, buffs, bleeds and shocks on one time scale, your shield, the main row and cooldowns.
- **The packs window** is now a row of class tiles (a dot shows an installed pack, orange when an update is ready); the packs of the chosen class are shown side by side, with Install, Reinstall and Preview. No more scrolling.
- Your buffs are also recognised by name out of combat, so the packs follow them in combat even when Forever uses its own spell ids.
- In combat, when the game hides numbers from addons, the packs only hand them to the game (bars, curves) and follow your own casts for cooldowns and effects.
