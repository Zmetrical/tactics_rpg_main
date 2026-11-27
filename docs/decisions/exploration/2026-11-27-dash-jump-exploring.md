# Dash and Jump while exploring; nobody left behind

## Dash and Jump

Owner, 2026-11-27: usable outside a fight.

- Same rules as combat (`Battle.dash_path_on`, `Battle.can_jump_on`), with no AP cost.
- Pick the slot on the bar (J also picks Jump), then a tile. Picking it again, Esc or right click cancels.
- Dash walks its straight line at double pace. Followers jump a gap the leader jumped.
- Neither can land on or cross an exit strip: exits are left by walking.
- Disengage and Pass Energy leave their cells blank outside a fight.
- Dash shows no key while exploring, because H is the flask there.

## Nobody left behind

A split member inside `TRAIL_GATHER_DIST` counted as gathered, so the party left without calling them back and
every later exit waited for them. Leaving now regroups, a member not on the path at arrival is moved onto it, and a
saved cell off the map is replaced on load.

## Jump motion

A jump has its own motion, in fights and exploring (`Stage3D._pose_jump`): a 0.07 s crouch, a 0.32 s arc over the
higher tile while the shadow stays on the ground, a 0.1 s landing squash. Input is not blocked.

## Dash motion

In fights and exploring (`Stage3D._pose_sprint`): the sprite runs low and stretched, leaning toward where it runs on
screen, and skids with a rock back on the last step. Followers run behind a dashing leader.

## Placing units before a fight

- The decision panel (the attack confirm's) says "Place your units", names the member a blue tile would take, and has one
  button: Start fight (Enter). The hotbar steps back, as for a confirm.
- SKL is disabled whenever the bag is. The old "Deploy: ..." line was wiped by the same refresh that followed it, so
  nothing showed.

## Keys, later the same day

While exploring, Dash and Jump sit in the cells keyed 3 and 4 (the old bar cells are blank) and answer those keys, not J.
So 3 and 4 no longer select a party member (click the chip or Tab). The H flask key is removed. Fights keep H and J. (The flask itself was removed later: see `../party/2026-11-27-no-flask.md`.)
