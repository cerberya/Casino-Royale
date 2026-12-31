# Casino Royale

A first-person casino set in Las Vegas in 1966. The game opens in the back of a limousine. Choose a mode with the mouse or the arrow keys and Enter. Follow the red carpet into the grand foyer or press **Space** to skip the arrival.

## Play

Open **release/Casino Royale.exe** on 64-bit Windows. The game uses play money. Single-player modes run offline. A graphics driver that supports Godot Forward+ is recommended. To edit it, extract the source archive, import **project.godot** in Godot 4.6.3 and press **F5**. The rooms are built when the scene runs.

- **Run the gambit** starts a single-player night with $20,000 and unlimited withdrawals at the ATMs on the casino floor, in the Billiards & Darts lounge and inside the poker room.
- **Party** lets you host or join a casino for up to eight players. Each guest starts with $20,000.
- **Survive** starts with $10,000 and disables withdrawals. Reach $20,000 to win. If a settled round leaves you below the $50 minimum, the run ends. An all-in wager stays live until it settles.
- **Continue** appears after you save. It restores your mode, balance, selected wager and any unfinished drink in the suite.

## Party

Use the same build on every PC. Select **Party** in the limo and set a display name. You can use up to 14 letters, digits, spaces, hyphens or underscores. The casino adds a number to duplicate names.

### Online

The game comes configured for the hosted relay. Both PCs connect out over secure WebSockets. No router setup or IP address exchange is needed.

- **Play with friends** — Leave **Host visibility** on **Invite only** and select **Host casino**. Once inside, press **Esc → Copy invite**. Share that text privately. Friends can paste it into **Join by code** and click **Join casino**. The eight-character code alone works on the same relay. Codes ignore case.
- **Meet other players** — Select **Quick match** to enter the busiest open casino with a seat, or start a public casino if none are open. Select **Refresh** to browse instead. Click a room and choose **Join casino**.
- **Host publicly** — Switch **Host visibility** to **Public** before hosting. The room browser shows your display name, occupancy and code until the room fills or you leave.
- **Reconnect** — Rooms last until the host leaves, loses connection or the relay restarts. A returning guest joins as a new player. If the relay is asleep, give it a moment and try **Refresh**. The **Reset** button next to a custom relay restores the included service.

### Local network

Select **Local network** for LAN play. Set an optional room code of up to 12 letters or digits. Click **Host casino**. Keep **List hosted casino on LAN** on for discovery. Guests select a room or enter its reachable IPv4 address, type the code if needed and select **Join casino**. LAN codes only check entry to the selected address.

### Shared floor

Meet in the foyer. Choose the casino floor for blackjack, roulette, baccarat or Coin Toss or the Poker door for Hold’em. Use **E** to sit together between rounds.

You can see other guests’ watches, pocket watches opening, smoke, drinks and hand gestures on LAN and online. Other players see your selected lighter and cigarette pack designs when you take them out. The cosmetic coin lands on the same side for everyone watching.

**Cheers** works on foot in Party. With drinks in hand, stand about an arm’s length apart in the same room. The **Y   CHEERS** prompt shows the other guest’s name. Press **Y** to offer a toast. The guest has five seconds to press **Y** to join you. You briefly turn toward each other, raise your glasses and clink rims. Neither glass loses a sip. Walking away before accepting cancels the invitation.

### Texas Hold’em

The first player seated can click Isla herself or **Talk to Isla** to add or dismiss computer opponents. The same player sets the big blind. The table starts with no NPCs. When you’re alone, ask Isla to seat at least one.
Press **Space** to ready up. Changing seats or stakes clears readiness. Once all humans are ready, the host deals. Use **Space**, **B** and **F** on your turn. If the 30-second clock expires, you check when possible and otherwise fold. **E** during a live hand forfeits your seat, including an all-in. New players join between hands. The host can walk away from the table and keep the casino running.

### Blackjack, roulette, baccarat and Coin Toss

Set your own bets and press **Space** to ready up. Press it again before play begins to unlock your choices. The host starts the round when everyone is ready. The first ready bet starts a 30-second clock. Anyone still choosing when time expires leaves the table without placing a wager. Press **E** during play to leave after settlement. Your blackjack hand stands automatically if you choose to leave.

- **Blackjack** uses one shared deck and one dealer hand. Follow the highlighted player and the cards in the left panel. Hit with **H**, stand with **S** or double with **D**. A 30-second timeout stands on your current hand.
- **Roulette** shows colored chips and a running total for every player. Click a name for a breakdown by spot, then click the name or the × to close. Everyone sees the same spin.
- **Baccarat** seats four. Find the gold ring around your chips. Click **P**, **B** or **T** at that seat, or press **1**, **2** or **3** to choose Player, Banker or Tie. Press **Space** to ready up. Vivienne deals two shared hands. The panels beside her show the cards and totals as they arrive. Each numbered seat shows its guest, bet and result. A Tie bet shows both hands. A fifth player can join once a seat opens between rounds.
- **Coin Toss** shares one flip. Choose Heads or Tails. **R** restores the last call and amount and marks you ready.

The host runs each table independently. Everyone in your Party shares the penthouse and patio. Call the elevator with **E** and wait for everyone to step inside. When any rider presses **E** on a floor button, everyone inside travels together. Anyone on the landing stays behind. Leaving the suite does not move other guests. Each player has a separate balance, watch box, skin collection, slot play and bar order. Party progress lasts for the session. Leaving the host game ends the party. Opening the menu does not pause multiplayer play.

This is a play-money demo with host-controlled outcomes. Use an invite-only room with people you trust for private games. Anyone with a valid invite can enter. Gameplay and player names pass through the relay, which keeps rooms in memory. There are no player accounts or permanent rankings. LAN sessions use unencrypted UDP 29666 and local discovery on UDP 29667. Avoid reusing passwords for codes.

See [relay/README.md](relay/README.md) for hosting details, local tests and relay configuration.

## PELIDES rooftop lounge

Call the elevator with **E**, walk inside, then aim at button **4** and press **E**. Walk up to a chair or couch by the bonfire and press **E** to sit. Look around with the mouse and press **E** to stand. The rose garden and fountain overlook the skyline. With a glass in hand, use **Q** by a fireside table or while seated to put it down or pick it up. Each table has three coaster positions. Walking away or standing up retrieves the glass.

At **Nectar**, press **E** to talk to Iris. Choose a complimentary drink with **1–4**, wait for the pour and press **E** to take your glass. Press **G** to sip.

**Putting** is on the right as you arrive. Press **E** by the green to start. Aim with the mouse, hold the left button to build power and release to putt. Right-click to cancel a charge. Bank shots off the rails to get around obstacles. After sinking a putt, press **Space** to advance or replay the round. **R** restarts all three holes and **E** steps away. Par is nine. Solo rounds track your best score for the session.

**Party putting** supports two competitors and spectators. Use **− / +** to set a stake, then **Challenge**. A second guest at the green selects **Accept wager**. Both stakes are collected on acceptance. Choose Friendly for no stake or Solo practice for a private round.

The scorecard shows both players’ strokes per hole and the running totals. The white ball is active. Gold marks the other player's lie. Alternate strokes until you hole out, then wait for your opponent to finish. Play advances automatically and the opening player alternates by hole. Fewest total strokes takes the pot and a tie returns both stakes. There are 45 seconds per stroke. Timing out, disconnecting or pressing **E** twice to leave forfeits the match.

## The Royale Library

Aim at **2** in the elevator and press **E** and go through the Library doors opposite the lift. You arrive on a balcony. Take either red-carpeted staircase down to the fireside chairs. Go back up to leave through the Level II doors.

Press **E** facing a bookcase or table to browse. To read by the fire, face a leather chair, press **E** to sit and **B** to open the collection. While seated in a lounge chair or on foot, **B** and the center of the **Tab** wheel open the same collection anywhere in the resort.

**Borrow a book** by pressing **E** at a library shelf or the reading table. Open a volume and press **B** or click **Take book**. Outside the stacks, **B** or the center of the pocket wheel opens your borrowed books first. Use **All books** to see the full collection. To return a book, open it at a shelf and press **B** again. Loans are saved locally with bookmarks, so they survive a restart and never lock a title for another reader.

**Chess and checkers** are on the two desks flanking the fireplace. Face a desk and press **E**. Play both sides, challenge the librarian or invite a second Party player. Your friend joins from the same desk and other guests can watch. Click a piece and a green destination on the physical board. Right-click cancels the selection. Watch for the hand to finish placing the piece before moving again. The first player has ivory in chess and red in English checkers. Chess includes promotion choices, castling, en passant, checkmate and stalemate. Checkers requires available captures and continuing jumps until the chain ends or a man is crowned. **Esc** or **E** leaves the game and ends a shared match if you are playing.

**Library darts** are under the balcony. Throw a three-dart practice round or play double-out 501 against Mae or a Party opponent. The board and scores are independent of the two boards in Billiards & Darts.

**Royale Records** has two stereo consoles, one under the library balcony and one beside the suite elevator. Press **E** and use the wheel, arrow keys or on-screen arrows to flip through the crate. Choose *After the Last Hand* for soft jazz, *Ipanema Terrace* for bossa nova or *The Velvet Strut* for funk. Press **Enter** or click **Play record** to set the LP on the platter. The record spins at 33⅓ RPM as the tonearm moves inward. The arm cues the next play when the track loops. **Stop** parks the arm and returns the LP to its sleeve. **Esc** steps away and leaves the record playing.

Each room has its own selection and you hear only the player in your room. In Party, guests share the record and timing in each room. Your volume and **M** mute are personal.

| Reader control | Action |
| --- | --- |
| Click a cover, or use **1–9** or **0** | Open or resume a volume |
| Click a page, scroll, or use **← / →** | Turn back or forward. Space also advances. |
| **I** | Filter the chapter index by typing a title or number, such as John 3. Press Enter to open the first match. |
| **F** | Type a phrase and press Enter. Use F3 for the next occurrence or Shift + F3 for the previous one. |
| **− / +** | Choose among five type sizes |
| **Home / End** | Jump to the start or end of the volume |
| **G / C / X** | Sip, smoke or put out a cigarette while reading |
| **Esc** | Dismiss the current search or chapter list, then close the reader |

The collection includes the World English Bible, The Odyssey, The Art of War, Meditations, The Divine Comedy, Dracula, Frankenstein, The Count of Monte Cristo, The Republic and Moby-Dick. All ten [editions](art/editions.md) are stored offline. Each chapter has its own page count. The percentage tracks your position in the volume. The game stores each book’s place and your type setting in `user://royale_library.cfg`, independently of the hotel telephone and Party host.

## Level II sports club

Face the gold elevator doors on the far right of the foyer and press **E**. When the doors slide open, walk inside. Aim at a numbered button on the back wall and press **E**. Turn around and walk out when the doors reopen. Choose **1** for the foyer, **2** for the club, **3** for the suite, **4** for PELIDES or **5** for Cinema & Galleria. You can also walk up the cinema stairs from the foyer.

- **Starlite ten-pin bowling.** Walk up to any of five lanes and press **E**. Aim with the mouse or arrow keys, adjust hook with **A / D**, hold the left mouse button or **Space** for power, then release. The dotted guide estimates a medium-speed roll. Strikes count the next two rolls, spares count the next one, and bonus balls are included in frame ten. In single player, step away with **E** to finish your roll and resume at another lane.
- **The Golden Six.** Face the center of the shooting range counter. Press **E**, then **Space**. Click eight moving targets within 20 seconds and 12 shots. The revolver is a cosmetic prize that stays unlocked on this PC. Use **Tab**, then **9** for a quick draw, two forward spins, a reverse spin and a catch. Friends can see the flourish in Party. Right click to put it away.
- **Royale Sportsbook.** Visit the counter and press **E**. Pick a basketball or American football team, or a runner at Royale Downs. Each sport has ten entrants with individual win–loss records. Check the current score, quarter, game clock or race countdown and the return multiplier. Adjust your stake with **+ / −** or the mouse wheel. In single player, click **Place bet** or press **Space**. Watch the simulated result or leave to settle it immediately. The next board offers new matchups, scores and clocks. Returns include the stake.
- **Playoffs.** Each cup seeds eight teams by record. Choose a side in each highlighted game to advance through four quarterfinals, two semifinals and the championship. The winner advances regardless of your wager. Start a fresh bracket when the cup ends. Telephone saves include sporting records and both brackets.

### Party on Level II

- **Bowling and shooting range.** Press **E** at a lane or at the range. Choose a stake with **− / +**, or lower it to Friendly. Select **Challenge** and have a friend choose **Accept wager**. Any lane joins the same Party match. The range can host a second match at the same time. Choose **Solo practice** for an individual game.
- Bowling alternates complete frames, with 45 seconds to roll each ball. Everyone at the lanes can follow the current scorecard. At the range, a three-second countdown starts a simultaneous 20-second round. You each have 12 shots at the same sequence of targets. Hits knock the targets down and raise the next one. Eight hits still unlock the revolver.
- Both players pay when the challenge starts. The higher score wins both stakes. A tie refunds both players. Press **E** twice within three seconds to forfeit. A guest disconnect or bowling turn timeout forfeits the match. Closing the host ends the entire Party.
- **Sportsbook.** Pick an event and click **Open betting** to commit the first ticket. Everyone sees the featured event and gets 15 seconds to join. Select a team or horse, choose your stake, then press **Place bet**. The counter shows each guest’s pick and stake. One event runs at a time, with one ticket per guest. Guests can watch without betting. The shared clock, scores, races and cup brackets are controlled by the host. Leaving the counter keeps your bet live. Winnings that arrive while seated at a shared casino table are credited when you stand up.

## Nico's missions

Find the concierge desk under the sunset mural on the angled wall to your right as you enter the foyer. Face Nico and press **E**. Click a job or use **1–3**. Nico hands you a sealed envelope, then the letter opens. Click **Accept mission** or press **Enter**. You can choose another letter before accepting.

| Mission | Assignment | Reward |
| --- | --- | ---: |
| The Lost Reel | Take the gold film reel beside the aquarium in Billiards & Darts to the Film Return beside the cinema exit. | $1,250 |
| A Martini for Ruby | Order a martini at the poker room bar. Deliver it untouched to Ruby in the red hat inside Chronos. | $1,750 |
| The House Test | Win at blackjack and Coin Toss in either order. Any stake counts. | $2,500 |

Use **E** to collect or deliver an item. Press **J** while walking to reread the current letter. When the objective is complete, return to Nico and select **Turn in** or press **Enter**. Only the desk pays the reward. You can complete each assignment once per run, one at a time, in any order. Mission rewards count toward Survive. Hotel telephone saves include your current job, progress and paid rewards. In Party each player takes their own assignments for that session.

## Find your way around

Walk around the marble statue of Artemis and face a signed door. Click or press **E** when the prompt appears. Walk up to the central **Casino** doors and they swing open. Follow the center aisle halfway down the casino and turn right for **Billiards & Darts**. Both entrances open automatically from either side.

### Royale Galleria and Cinema on Level V

Walk up the **Cinema** stairs behind you on the left as you enter the grand foyer. Follow the carpet straight to the cinema or turn left or right into the mall. You can walk from the foyer to any shop, the cinema or the balcony without a screen change. To return, take the stairs marked **Grand Foyer** opposite the marquee.

**Frank** stands beside the foot of the cinema stairs. Face him and press **E** to talk. Click the question or press **1** to hear his electronic reply and read the subtitle. When he asks for a cigarette, press **1** to hand him a fresh one or **2** to decline. He lights it himself. Press **E** or **Esc** to leave at any time.

The **West Arcade** has shops **01–06** and the **East Arcade** has **07–12**. In each wing, three shops face three more across the walkway. Each odd number faces the next even number. The twelve 10 × 9 metre spaces are open and empty for future tenants. Press **E** at a bench by the palms to sit and **E** again to stand.

**Box office.** Inside the lobby, face Otto at the counter across from concessions, to the left of the stalls doors, and press **E** for a free numbered ticket. You can also walk straight in. The marquee follows the current film, house reel or YouTube video. It shows the video ID until a title is available.

**Poster cases** flank the entrance. Face a lit poster and press **E** to advance it by one title. All four cases cycle independently through the twelve prints. In Party everyone sees the same posters.

**Seating.** Walk through the snack lobby to the brass double doors marked **STALLS** on the same wall as concessions. Press **E** to open them from either side. Follow the footlights through the dark passage to the center aisle. The doors close behind you. There are 40 seats in the stalls. Turn to either side just inside the entrance and climb the illuminated stairs for 20 more seats in the balcony. Face a chair and press **E** to sit, move the mouse to look around and press **E** again to stand.

**Projection room.** Follow the side aisle behind the balcony seats and enter from either side. The twelve film cans are on the wall opposite the projection window. Face one and press **E** to take it. Press **E** at its slot to put it back or at a different slot to trade it. Carry it to the green projector on the left as you face the screen. Press **E** to load it. Facing the projector empty-handed, press **E** to return the current film to its slot. Press **U** to pause, seek or toggle available English captions. In Party the host loads the projector. Stop a running YouTube screening before loading a canister.

**Lighting and pause.** At the right end of the projection console, press **E** on the house dimmer to cycle through Auto, 100%, 75%, 50%, 25% and Off. Auto fades the lights when a feature starts and raises them when you pause the projector. The aisle lights stay on. In Party the host sets the dial. **Esc** opens the game menu while playback continues. Use **U** and the projector’s pause button to stop the picture and sound together.

**Film collection.** The [print list and sources](dev/FilmArchive.md) document all twelve titles. Print 06 uses the original sound edition of *All Quiet on the Western Front*. Print 04, *His Girl Friday*, includes original dialogue and effects during the music-free sections. Prints 01, 02, 07, 09 and 10 also have selected scenes with original dialogue and effects. Most of these five films are still silent. Press **U** to see mint marks above the timeline. Use **Next sound scene** to jump just before the next one. The other five films are silent features. Ten stream on demand. Keep the **Films** folder, including both **.intro.ogg** files, with the executable for *House on Haunted Hill* and *Carnival of Souls*. Playback uses Microsoft Edge WebView2 on Windows. Each Party viewer needs the same local prints. To use your own authorized edition, place the corresponding numbered MP4 or WebM file in **Films** next to the executable. A local copy takes priority over the stream. You can also use a separate matching audio track with the same number, such as **01.m4a**.

**Listening distance.** The film plays at your selected volume in the auditorium and projection room. It sounds quieter and muffled behind the stalls doors. Opening the doors lets more sound through. Movie audio stops at the cinema entrance. Each Party viewer hears the mix for their own position.

**House reels.** Face a control and press **E**. The left and right controls start *Grand Prix 1966* and *Moon Cheese*. The center control opens the YouTube player. During a YouTube screening, stop and clear the queue before switching to a house film. In Party the host cues the house reels. The 56-second program includes two whiskey spots and follows the system clock.

**YouTube in the cinema** works from a seat or the aisle. Press **U**, paste a watch link, short link or video ID and press **Enter**. **Esc** closes the panel. The picture stays on the room's big screen as you walk, sit or buy snacks. Press **U** again for pause, resume, ten-second skips, the seek bar and the original player controls. The house reels return when the queue ends or the host chooses **Stop and clear queue**.

**Queue and voting** are available on the **U** panel. Anyone in the cinema can add a link. The first submission starts the screening. Subsequent requests play in order, up to 24 pending videos. Click **Queue** to see the links and submitters, remove your own requests or manage the list as host. Each person in the cinema has one vote per video. A strict majority of current attendees skips to the next request. Votes expire when a viewer leaves the room or the video changes.

In Party the host controls shared pause and seeking. Guests join the current screening automatically in the cinema. Everyone gets personal volume and mute, **Switch off for me** and **Rejoin screening**. Leaving the room closes your local player. Party time continues even if the host leaves the theatre. Each PC streams directly from YouTube via its own Microsoft Edge WebView2 Runtime on Windows. The game sends the video ID and clock through Party. It does not relay the picture or sound. The player uses its own local browser profile. YouTube and online archive prints require an internet connection. Use a video that allows embedding. Ads and buffering can temporarily put viewers out of sync. If the browser blocks autoplay, open **U** and click play in the preview. Live streams, playlists and videos requiring sign-in are outside the synchronized video mode.

**Concessions** are immediately on your right inside the cinema, before the stalls. Press **E** and click or press **1** for popcorn ($250), **2** for soda ($150) or **3** for candy ($100). Finish your current drink before buying soda. Prices use chips from your bank, including in Survive.

Press **E** to step away. In the cinema or at your seat, press **1** for popcorn (six handfuls), **G** for soda (four sips, no intoxication) and **3** for candy (five pieces). Suite saves include leftover snacks.

**Sharing popcorn in Party**. Buy a tub and sit in the same row, directly next to a guest. Turn toward them and press **Y** to offer popcorn. They can press **Y** to take and eat one handful. The sender can press **Y** again to cancel. The offer expires after eight seconds or when either guest stands up. Only a taken handful comes out of your tub. There is no extra charge. Everyone in the cinema can see the tub, candy box and eating animations. Use the same game build on all computers.

### Billiards & Darts

**The Green Room** is through the Billiards & Darts door. There are two pool tables in the center, dartboards on each side toward the windows and five couches. **The Break**, on the right wall, serves whiskey, vodka, tequila and martinis. Press **E** to order from Lou, select **1–4**, then press **E** after the pour to take the glass. Press **E** near a couch to sit, look around with the mouse and press **E** to stand again. Look back toward the entrance for the reef aquarium and ATM.

- **Billiards practice** uses a 15-ball practice rack. Point the mouse in the direction you want the white ball to travel. Hold the left mouse button to build power and release to shoot. Right-click cancels. The first clean pot sets the practice group for the table, solids (1–7) or stripes (9–15). Clear it and make the 8 on a separate shot. An early 8 loses the rack, including on the break. After a scratch, move the preview anywhere on clear felt and click to place the cue ball. Red marks a blocked spot. Press **Q** to put a drink on the rail or pick it back up.
- **Darts practice** gives you three throws per round. Time your click with the moving aiming ring. The thin outer band doubles the number and the thin inner band triples it. The outer bull scores 25 and the center scores 50.
- In free practice press **R** between shots to reset or **E** to leave. Party guests at the same station can take turns or reset the rack or round.

**Playing a match**. At either table or dartboard, use **− / +** to select Free or a wager of $50 to $100,000 per player. Solo players can choose **8-BALL vs Jules** or **501 vs Mae**. In Party, choose **Offer** and have your opponent accept at the same station. Each player puts up the displayed stake when the match starts. The winner takes both stakes. Canceling an open offer costs nothing.

- **8-ball** uses house rules with no called shots. Break by pocketing a ball or driving at least four object balls to rails. An early 8 loses immediately, even on the break or on the same stroke as the last group ball. After an illegal dry break the house re-racks for the opponent. The first legal pot after the break assigns solids (1–7) to one player and stripes (9–15) to the other.
- For a straight break, aim at the front ball and hold the left mouse button until the power display reaches **100%**, then release. Right-click cancels the shot. You can watch your opponent line up the cue, draw back and shoot. After the break, choose **Play a safety** to yield the turn after your shot. Hit a legal ball first, then pocket a ball or reach a rail. After a foul, click clear felt to place the cue ball. Every scratch, including on the break, gives the next shooter ball in hand anywhere on clear felt. Clear your group, then sink the eight in any pocket. Pocketing it early or on a foul loses the rack.
- **501** uses [straight-in, double-out scoring](https://www.pdc.tv/play-darts/rules-of-darts). Each player throws up to three darts per visit. Reach exactly zero on a double or the inner bull. Going below zero, leaving one or reaching zero without a double wipes out the entire visit and passes play.
- Press **E** twice within three seconds to forfeit. A guest disconnect during a match also forfeits it. The host leaving ends the Party session. Once a match ends, choose a new challenge or press **R** for practice.

**Restroom and vending machines** are on the left wall, across from the watch shop. Hold **P** while on foot and look down to aim. Release it to stop. This works anywhere you can walk, including the restroom. Taking a seat or changing rooms stops it.

**Lighters** and **Cartons, Cases & Pipes** flank the restroom doors. Walk up to either machine and press **E**. Use the mouse, arrows or **1–5** to preview a lighter or carton. The carton machine also has three hinged metal cases. Press **6** for Sterling ($3,000), **7** for Black Tie ($5,500) or **8** for Sovereign ($9,500). Wait a moment to see the hinge open in the preview.

Press **9** at the carton machine to preview the **Bent Briar** ($4,000). This reusable pipe replaces your cigarette pack until you switch back at the machine or in the penthouse. **Tab → 2** draws it unlit. **C** lights it with a match, shakes out the flame and flicks the match away. Tap **C** for each of five puffs or hold for a continuous draw. **X** empties and stows the pipe. The next bowl is free. A carried drink lowers while you puff. The combined grip works with cigarettes only.

Select **Buy & equip** and confirm to spend your current chips. Owned finishes are free to re-equip. Your selections and unlocks save immediately in `user://pocket_finishes.json` on this computer and carry over across runs. Purchases count toward your balance in Survive. Step away, then press **Tab** and **2** to open the equipped case or pack and take out a cigarette. **C** lights it and **X** discards it. Party guests see the equipped finish and pickup animation.

**Chronos Fine Watches** is through the sliding glass doors on the right side of the foyer. Press **E** at the entrance, then **E** at the main counter or any of the six wall displays. Each display opens its own page of eight watches.

Browse 72 models across nine pages. Use **1–5** to filter by All, Metal, Leather, Pocket or Skeleton, the mouse wheel or **Page Up / Page Down** to change pages, and arrows to choose a model. Drag the preview to turn the watch. The watch box uses the same controls. Existing collections retain their original watch IDs.

Press **5** at the counter to see all 16 skeleton watches. The first page features metal bracelets and the second features leather straps. The exposed wheels move in the preview and on your wrist. Each model also appears under its strap type.

**Buy & equip** shows the remaining balance before you confirm. Spending counts toward your current bankroll, including in Survive.

| Model | Bracelet or case | Price |
|---|---|---:|
| Royale | Gold links and emerald dial | Included |
| Mariner | Brushed steel and navy dive dial | $2,500 |
| Riviera | Two-tone links and garnet dial | $6,800 |
| Ambassador | Cognac leather and Roman numerals | $1,500 |
| Palm Springs | White leather and seafoam dial | $3,200 |
| Midnight | Black leather and an octagonal rose gold case | $5,200 |
| Imperial | Gold pocket watch with engraved cover | $9,000 |
| Celeste | Silver pocket watch with a moon and stars | $14,500 |
| Laguna | Steel bracelet · Sunray | $800 |
| Bel Air | Champagne links · Roman enamel | $1,700 |
| Corsair | Rose gold links · Dive bezel | $2,300 |
| Mercury | Gunmetal bracelet · Pilot dial | $3,200 |
| Sorrento | Platinum links · Guilloché | $4,050 |
| Fremont | Gold links · Art Deco | $5,500 |
| Monaco | Steel bracelet · Racing dial | $7,100 |
| Astral | Champagne links · Star chart | $8,900 |
| Mirage | Rose gold links · Sunray | $11,000 |
| Commodore | Gunmetal bracelet · Roman enamel | $13,800 |
| Nautilus | Platinum links · Dive bezel | $14,900 |
| Alpine | Gold links · Pilot dial | $17,500 |
| Cannes | Steel bracelet · Guilloché | $21,000 |
| Broadway | Champagne links · Art Deco | $26,000 |
| Long Beach | Rose gold links · Racing dial | $34,000 |
| Polaris | Gunmetal bracelet · Star chart | $45,000 |
| Sahara | Onyx leather · Sunray | $1,150 |
| Regent | Saddle leather · Roman enamel | $2,050 |
| Navigator | Oxblood leather · Dive bezel | $2,650 |
| Aviator | Pine leather · Pilot dial | $3,550 |
| Portofino | Tan leather · Guilloché | $4,400 |
| Soho | Navy leather · Art Deco | $5,850 |
| Daybreak | Espresso leather · Racing dial | $7,450 |
| Luna | Ivory leather · Star chart | $9,250 |
| Sonora | Pine leather · Sunray | $11,350 |
| Vendôme | Tan leather · Roman enamel | $14,150 |
| Clipper | Navy leather · Dive bezel | $15,250 |
| Summit | Espresso leather · Pilot dial | $17,850 |
| Florence | Ivory leather · Guilloché | $21,350 |
| Savoy | Onyx leather · Art Deco | $26,350 |
| Grand Prix | Saddle leather · Racing dial | $34,350 |
| Eclipse | Oxblood leather · Star chart | $45,350 |
| Borealis | Rose gold pocket watch · Sunray | $4,000 |
| Sovereign | Gunmetal pocket watch · Roman enamel | $4,900 |
| Odyssey | Platinum pocket watch · Dive bezel | $5,500 |
| Da Vinci | Gold pocket watch · Pilot dial | $6,400 |
| Arcadia | Steel pocket watch · Guilloché | $7,250 |
| Ritz | Champagne pocket watch · Art Deco | $8,700 |
| Union Pacific | Rose gold pocket watch · Racing dial | $10,300 |
| Orion | Gunmetal pocket watch · Star chart | $12,100 |
| Aurora | Platinum pocket watch · Sunray | $14,200 |
| Versailles | Gold pocket watch · Roman enamel | $17,000 |
| Poseidon | Steel pocket watch · Dive bezel | $28,100 |
| Galileo | Champagne pocket watch · Pilot dial | $30,700 |
| Olympia | Rose gold pocket watch · Guilloché | $34,200 |
| Metropolis | Gunmetal pocket watch · Art Deco | $39,200 |
| Silver Arrow | Platinum pocket watch · Racing dial | $47,200 |
| Andromeda | Gold pocket watch · Star chart | $58,200 |
| Escapade | Steel links · Lagoon skeleton | $1,800 |
| Gatsby | Champagne links · Deco skeleton | $3,900 |
| Tempest | Titanium links · Storm skeleton | $6,200 |
| Rosetta | Rose gold links · Garnet skeleton | $8,800 |
| Glacier | Platinum links · Ice skeleton | $13,500 |
| Volcan | Black steel links · Ember skeleton | $19,750 |
| Solstice | Gold bracelet · Solar skeleton | $29,500 |
| Majestic | Two-tone links · Imperial skeleton | $52,000 |
| Tempo | Tan leather · Bronze skeleton | $2,450 |
| Marais | Pine leather · Jade skeleton | $4,750 |
| Cobalt | Navy leather · Marine skeleton | $7,400 |
| Belladonna | Plum leather · Violet skeleton | $11,900 |
| Cortina | Ivory leather · Alpine skeleton | $16,500 |
| Matador | Oxblood leather · Ruby skeleton | $23,800 |
| Équinoxe | Espresso leather · Lunar skeleton | $36,500 |
| Minuit | Onyx leather · Midnight skeleton | $59,500 |

**Your watch box** sits on the dresser to the right as you enter the suite. Press **E** to examine your collection. Select a watch to equip it or select the current one and choose **Store in box** to wear none. Equipping a new watch stores the previous one automatically. Changes save immediately to `user://timepieces.json` on this PC and carry across single-player runs and Party sessions. Your bank and game progress still use the telephone save.

**The Vesper** is through the **Poker** door on the left. In single player, seat one is yours at the Texas Hold’em table. For cash, turn back toward the entry doors. The ATM is beside them. Walk down either side to reach the bar at the back. Face any of the eight window booths and press **E** to sit. Use the mouse to look around and press **E** again to stand. Walk up to Félix and choose whiskey, vodka, tequila or a martini. He mixes and pours each order. The drinks are complimentary. When the drink is ready, press **E** to take it with you. Press **G** to sip while walking or playing. Each drink lasts four sips. Ordering another replaces your current drink. The glass lowers automatically when you check the watch or take a drag.

**The elevator** on the right offers the sports club, penthouse, PELIDES and Cinema & Galleria. Step inside and press **E** on button **3** for the suite. Turn left and use the red telephone by the bed to save. Each save replaces the previous one in `user://royale.json`, normally under `%APPDATA%\Godot\app_userdata\Casino Royale` on Windows. Walk straight ahead onto the patio. The elevator back to the foyer is behind the suite entrance point.

**Dressing room.** On Level 3, turn left as you step out of the elevator. Walk under the illuminated sign beside the phone. The wide mirror at the back reflects your character and the suite. Face it and press **E** to change skin tone, undertone, eye color and eye brightness. Drag a slider or use **Up / Down** to select it and **Left / Right** to adjust.

**Wardrobe.** Press **E** at a clothes rail or **Tab** in the mirror. Mix jackets, shirts, pants, neckwear, hats and sunglasses independently. Click a swatch, or use **Up / Down** to pick a row and **Left / Right** to cycle its options. The slashed circle clears an optional piece. Select **Preview walk** to see the outfit in motion and drag to turn. For a matching suit, choose the same column for jacket and pants.

**Sunglasses.** Choose aviators or classic frames in the bottom row and press **E** to save. Press **K** during play to take them off or put them back on. Press it again mid-gesture to reverse the motion. Your character grips the frame at the hinge and uses the left hand if the right is holding a drink or cigarette. Other players see the gesture in Party. The pair and its on/off setting are saved together. In the wardrobe, **K** previews that change before you apply it. The Appearance tab temporarily hides the frames so you can see your eyes. Lenses add a subtle tint to the first-person view, leaving the controls unchanged.

**Hair.** Choose a hairstyle and facial hair independently. The eight colors tint your hair, brows and facial hair together. When you open this tab, the mirror temporarily hides your hat. Use **Preview with hat** to check the fit. Removing a hat in Wardrobe brings back the full hairstyle.

Drag the preview to turn. Use **Face**, **Torso** or **Full length** to inspect your outfit and **Face front** to straighten up. **Tab** cycles through the three sections. **E** or **Enter** applies all changes and **Esc** discards the preview. **Reset** restores just the current tab. Your look carries into Party and new games on this PC. It saves in `user://appearance.json`, separately from the telephone save.

**Bedside case** is on the nightstand opposite the red telephone. Press **E** to open it, **Tab** to switch between smokes and lighters, and **Enter** to equip an owned item. You can preview locked items and purchase them in the foyer.

**Suite record player.** On Level 3, turn back toward the elevator. The console is between the lift and the dressing room. Press **E** to browse the three records and **Enter** to play.

**Suite drinks cart** is on the right near the patio. Press **E** at the cart, then **1** for champagne or **2** for whiskey. A fresh glass is complimentary and replaces any drink already in hand. Use **G** to sip it anywhere.

**Drink effects** apply to both cart and bar orders. The meter rises as you sip, progressing through Buzzed, Tipsy and Drunk. Camera sway and soft focus on buttons build gradually and fade over time. At maximum strength recovery takes about 170 seconds of play. To disable sway and blur, press **Esc** and switch **Drink effects** off. Single-player telephone saves preserve the meter and remaining sips.

Table controls and the slot machine interface are 20% smaller at standard desktop sizes. Smaller windows reduce that change to keep labels readable. Betting on the felt and grabbing the slot lever still use the 3D table and lever positions.

**Leaving** through the foyer's front doors returns you to the menu. You can also choose Main menu from the pause screen. Save at the telephone before leaving to keep your progress.

## Controls

| Control | Action |
|---|---|
| WASD or arrow keys | Walk |
| Mouse | Look around |
| Shift | Move faster |
| E or left click | Use a door, table, bar, ATM or save phone. E also leaves a station. |
| Esc | Open Pause, back out of a submenu or resume. Options includes Audio, Display and Controls. |
| Mouse wheel or − and + | Change the wager or chip size from $50 through $100,000. The highest denominations are $25,000, $50,000 and $100,000. |
| Space or Enter | Deal, spin, pull a slot lever, flip a coin or sip at the bar or on foot |
| Space / B / F at poker | Deal or check/call, bet/raise, fold |
| Tab | Open or close Pockets. Click an action, use arrows and Enter, or press a number key. Esc or right click cancels. |
| Tab then 1 | Flip the lighter open. Click to close or reopen it before it automatically closes and goes away. |
| Tab then 2 | Draw the equipped cigarette or pipe. Press C to light it or X to put it away. |
| Tab then 3 | Shuffle a personal deck. This has no effect on table cards. |
| Tab then 4, 5 or 6 | Check the time, sip a drink or light up and take a drag. |
| Tab then 7 | Toss and catch a coin. Heads or tails appears on landing. No chips are wagered. The coin uses the same two faces as Coin Toss. |
| Hold P | Pee while on foot. Aim with the mouse. |
| Tab then 8 | Open the hip flask, take a swig and cap it again. It affects the drink meter and leaves your glass untouched. |
| Tab then G | Open beer. Flick off the cap, finish a Royale Lager in two seconds and toss the empty bottle. Counts as one drink. |
| Tab then 9 | Spin the Golden Six after winning the shooting gallery prize. |
| Tab then 0, or K | Put on or take off the sunglasses selected in the suite wardrobe. |
| G | Tap for one sip. Hold for one continuous drink, release to finish the current sip and lower the glass. A glass on a coaster comes back to your hand first. |
| Y | Offer or accept a toast with another nearby player holding a drink |
| Q | Set your glass on a coaster or pick it up at blackjack, roulette, baccarat, Coin Toss, Hold’em, either pool table or the PELIDES fireside tables. Leaving the table automatically retrieves it. |
| Z | Toggle the combined grip for a drink and cigarette. It starts off. Use C to take a drag and G to sip. |
| R at Coin Toss | Repeat your last side and stake and immediately flip again |
| 1 / 2 at Coin Toss | Select Heads or Tails |
| 1 through 4 at the bar | Order whiskey, vodka, tequila or a martini |
| H / S / D at blackjack | Hit, stand or double |
| 1 / 2 / 3 at baccarat | Bet on Player, Banker or Tie |
| Left / Right at roulette | Choose a type of bet |
| Up / Down on a number bet | Change the number |
| B at roulette | Add a chip to the chosen bet |
| Backspace / Delete / R | Undo, clear or repeat the previous roulette bets |
| 1 / 2 / 3 / 4 at the ATM | Withdraw $500, $2,000, $10,000 or $100,000. Click **ATM sound** to mute the dispenser. |
| T | Check the equipped watch or put it away. Pocket watches open in your left hand. Every model reads system time and wristwatches also display the date. You can look around while checking the time. |
| C | Tap to light, then tap once per drag. Hold for one continuous draw until the spent cigarette is automatically put out. Release early to stop after the current drag. |
| A or click the ashtray | At blackjack, roulette, baccarat, Coin Toss, Texas Hold’em and both pool tables, tap off the ash without using a drag. |
| X | Tap twice and stub out the cigarette in the table ashtray. Away from the tables, flick it away. Party guests see both animations. With a pipe, empty and stow it. |
| V / N | Toggle background chatter or the drag sound independently |
| M / F11 | Toggle music or fullscreen |

**Options** are saved locally in `user://royale_options.cfg`. Audio controls music, chatter, the ATM, drag sounds and footstep volume. Footsteps vary with pace and surface. Display controls fullscreen, vertical sync and drink effects. Controls has a shortcut guide, mouse sensitivity and vertical inversion.

## Games

**Texas Hold’em** seats you and seven computer opponents in single player. In Party the seats are shared with friends and optional NPCs. Choose the big blind before the deal. Each player starts the hand with the same stack, capped at the smaller of 24 big blinds and the shortest human stack in whole dollars. Only your contributions come out of your bank. The button moves clockwise each hand. Small and big blinds post automatically.

Isla calls the action by seat, including opening bet amounts and the new total on raises. Click **Isla / Voice** to silence her. This also speeds up single-player hands. On your turn press **Space** to check or call, **B** to bet or raise, or **F** to fold. Fixed bets are one big blind before and on the flop, then two on the turn and river. Each round allows a bet and three raises. The best five cards from your two private cards and the five community cards win. Tied hands split the pot, with odd chips awarded clockwise from the button. In single player **E** resolves the hand immediately, folding at your next decision. An all-in hand stays eligible for the pot.

**Coin Toss** is on the left as you enter the casino. The ATM is at the far end of the center aisle. Set your wager, click Heads or Tails on the felt, then click the coin to flip it. A correct call pays **3 to 1**. A $100 win earns $300 profit and returns your $100 stake. Each flip draws one of two equally likely results, and your call is locked once the coin is in the air. **R** repeats the previous wager and flips the coin in one step.

**Olympus slots** are on both walls. Choose your stake, then click the red knob or drag it down. Read the middle row between the two red marks. Three matching thunderbolts return 50 times your stake, three tridents 25, three owls or temples 16, three amphorae 12 and three lyres 8. Two owls return three times your stake. A single owl on the left returns your stake. Only the best combination pays. Each of the eight machines keeps its own reel positions.

**Baccarat** uses eight freshly shuffled decks for each round. Choose Player, Banker or Tie, then deal. Vivienne deals any necessary third cards automatically. Aces count as one, tens and face cards as zero. The last digit of each hand's total is its score. The higher score wins. Player pays 1 to 1, Banker pays 19 to 20 after the 5% commission, and Tie pays 8 to 1. A tie returns Player and Banker bets.

**Roulette** has a single zero. Each left-click on the felt or a bet button adds the current chip. Click Red, then Odd, to cover both on one spin. Change the chip size between clicks for different stakes. Drag a stack on the felt to move its entire value to a different spot before you spin or mark yourself ready. Drop it off the betting grid to cancel. Right-click a spot to remove its latest chip. The total is deducted when you spin. Each selection pays independently. A number pays 35 to 1, a dozen or column pays 2 to 1, and even-money bets pay 1 to 1. Only a direct bet on zero wins when zero lands. After the spin, Rebet restores the same chips. Adding a fresh chip starts a new set instead.

**Blackjack** uses one shuffled deck per hand. A natural pays 3 to 2. The dealer stands on all 17s. Hit signals René with two taps of your fingers. Double is available on the first two cards when you can cover the extra stake. A double gives you one more card. Ties return your wager. There is no splitting or insurance.

Leaving during a round settles the current bet immediately. Leaving blackjack finishes a requested hit, stands on your total and settles the dealer's hand. Leaving roulette before spinning discards the uncommitted chips at no cost.

## Source

The foyer uses `art/foyer_artemis.obj` with marble and gold shading in `scripts/foyer.gd`. The original Tripo Studio mesh and prompt are in `art/foyer/source/`, which Godot skips during import. To rebuild the game mesh with Blender 5.1, run `blender --background --factory-startup --python dev/foyer_artemis.py` from the project root and reimport the OBJ in Godot. The builder fits the sculpture to the pedestal, repairs the bow and diadem, and bakes soft shadows into the mesh. The rooftop statues still use `art/foyer_caesar.obj`.

Run `godot --headless --script dev/roof_check.gd` for the elevator routes, lounge seating, cocktails and three holes of putting. Use `-- --preview --roof` for the PELIDES tour. Run `dev/roof_party_check.gd` with `-- host` and `-- guest` in two instances to test shared glasses, putting wagers, scorecards, a tie and a forfeit. Use `-- --preview --clubhouse` for the visual tour and `godot --headless --script dev/clubhouse_check.gd` for the bedside case, controls, audio, drinks and pool animation checks.

Use `-- --preview --library` to tour the library. Run `godot --headless --script dev/library_check.gd` for movement, navigation and bookmarks, and `godot --headless --script dev/volumes_check.gd` for a text comparison across all pages of all ten volumes.

Use `godot --headless --script dev/level_check.gd --quit-after 450` for the elevator, bowling, range, wagers and playoffs. Use `-- --preview --level` for the Level II tour and `-- --preview --club` for the cocktail bar, draw and Party examples. Run `dev/club_party_check.gd` with `-- host` and `-- guest` to verify head-to-head play and shared tickets. The test shortens waiting periods.

The prebuilt Windows cinema helper and its Microsoft license and notices are in `art/projector.bin`. The game unpacks them into a versioned folder under `user://projection` on first playback. To rebuild the helper, run `dev/build_cinema.ps1` in PowerShell with .NET Framework 4.8. The script gets the Microsoft WebView2 SDK from NuGet. Its sources are `dev/Projection.cs`, `dev/Cinema.html` and `dev/Archive.html`. The player uses the [YouTube IFrame API](https://developers.google.com/youtube/iframe_api_reference) and [WebView2 preview rendering](https://learn.microsoft.com/en-us/dotnet/api/microsoft.web.webview2.core.corewebview2.capturepreviewasync). Run `dev/screening_check.gd` headless for offline control checks. The optional `-- --preview --projection --test-youtube` checks moving video with a muted speech clip. For a two-player test run `dev/screening_party_check.gd` headless in separate instances with `-- host` and `-- guest`.

Use `-- --preview --parlour` for the physical board games, record crate, books and queue. Run `dev/parlour_check.gd` and `dev/salon_check.gd` headless for rules and room interactions. Two local copies of `dev/salon_party_check.gd` with `-- host` and `-- guest` test the queue, voting, records, shared move animations and 501 without opening YouTube. The three game-ready tracks are in `art/record_0.wav` through `art/record_2.wav`. They were generated with Sound and prepared using `dev/press_records.py`.

Run `dev/duels_check.gd`, `dev/cinema_check.gd` and `dev/concessions_check.gd` with the headless command below for the match rules, payouts, the continuous staircase route, all 12 shop entrances, the six crossings, mall benches, all 60 cinema seats, timed marquee, projection controls and concessions. Use `-- --preview --mall` for both shopping arcades, `-- --preview --cinema` for the theatre tour, `-- --preview --premiere` for the cinema and match screenshots and `-- --preview --snacks` for sharing. Run `dev/snack_party_check.gd` in two instances with `-- host` and `-- guest` to test the seat and sharing rules. Append `balcony` to both commands to test upstairs.

Run `godot --headless --script dev/pipe_check.gd` for the pipe purchase, lighting and five-puff checks. Render the close-ups and cue placement with `-- --preview --pipe`. Both first-person hands use the player’s hand mesh, with 21 bones per hand and 28 grip profiles. Run `godot --headless --script dev/hand_check.gd` to check the skin weights, finger articulation, gestures and elevator landings. Use `-- --preview --hands` for a visual tour.

To rebuild the first-person mesh and grip profiles from the player, run `python dev/player/fit_grips.py` with NumPy and SciPy installed. See [the player guide](dev/player/README.md) for the animation and contact checks. All five elevator landings share `scripts/lift_brass.gdshader` and `scripts/lift_trim.gd`.

Run `godot --headless --script dev/lounge_check.gd --quit-after 430` to test both racks, dart scores, couches, fish movement, chip dragging, tap and hold controls and the flask. Render the floor and lounge with `-- --preview --lounge`.

The shared toast animation lives in `cheers.gd` and uses the same Party snapshots as the other hand gestures. Coaster locations are in `table_drinks.gd`. Run `godot --headless --script dev/table_drinks_check.gd --quit-after 420` for all 35 combinations of glass and table. Use `dev/cheers_check.gd` with the host and guest commands below to verify multiplayer invitations, rim contact, grip toggles and table drinks. The offline preview switch is `-- --preview --cheers`. Run `dev/vingt_et_un.py` to generate the blackjack felt.

Run `godot --headless --script dev/suite_check.gd --quit-after 200` to check cart drinks, intoxication, recovery, visual settings and saving. Render the showroom with `-- --preview --watches`, the cart and compact HUD with `-- --preview --suite-tour`, or test smaller layouts with `--resolution 800x450 -- --preview --suite-tour --small`. New dial art and model records are generated by `dev/editions.py`. The drinks cart and visual effects are in `drinks_cart.gd`, `intoxication.gd` and `soft_focus.gdshader`.

The wheel and prop animations are in `actions.gd` and `pocket_props.gd`. The room, stream and cosmetic shops use `restroom.gd`, `stream.gd` and `vending.gd`. `gestures.gd` validates cosmetic snapshots and `visitor.gd` animates remote players.

Run `godot --headless --script dev/vending_check.gd --quit-after 160` to check purchases, switching, persistence, navigation and the stream. For LAN testing, run `--headless --script dev/gestures_check.gd -- host` and `--headless --script dev/gestures_check.gd -- guest` in two processes in the same project folder. This tests suite and patio visibility, gestures, cosmetics and seated play. Append `online remote` to both commands to run in a private room on the configured internet relay. Use `-- --preview --gestures` for an offline visual tour with a simulated guest.

The entry point and controls are in `scripts/casino.gd`. Navigation, modes and saving live in `resort.gd`. The limousine and rotunda are in `limo.gd` and `foyer.gd`. The bar, drinks and suite are in `hospitality.gd` and `service.gd`. Party networking and shared poker are in `party.gd`, `relay.gd` and `table_session.gd`. The other shared games use `house_table.gd` for host rules and `live_table.gd` for client actions, animations and display. The table and poker rules are in `poker.gd` and `holdem.gd`. The Coin Toss table is in `oracle.gd`. The Green Room uses `lounge.gd`, `billiards.gd`, `darts.gd`, `aquarium.gd` and `lounge_party.gd`. Hold controls and moving roulette bets are in `quick_controls.gd`. The original casino uses `room.gd`, `tables.gd`, `salon.gd` and `set.gd`. The boutique and collection use `watch_shop.gd` and `collection.gd`. The watch, hands and cigarette use `wristwatch.gd`, `hands.gd` and `ambience.gd`. Rules and accounting are in `bank.gd`. The interface uses `front.gd` and `hud.gd`.

The project includes the meshes, textures and audio. Optional procedural art generators in `dev/` use Python 3, Pillow, NumPy and Windows fonts. OpenAI Sound generated Isla’s speech, the instrumental lounge track and the original crowd recording. The crowd loop uses a filtered crossfade. Other sound effects are synthesized in Godot.

Run `godot --headless --script dev/watch_check.gd --quit-after 160` to verify watch purchases, persistence, switching, animation and high stakes. The watch test uses a temporary collection. Use `-- --preview --watches` to render a tour. Append `high` to both multiplayer test processes for high-value wagers. The watch art generator is `dev/horology.py`.

Run `godot --headless --script dev/check.gd --quit-after 400` from the project folder with your Godot executable to test the games, navigation, modes and save round trip. The tests use a separate temporary save. Run `godot --headless --script dev/poker_check.gd --quit-after 2800` to test hand rankings, 1,600 simulated deals and spoken calls. To test a local Party, launch two headless processes with `--script dev/party_check.gd -- host` and `--script dev/party_check.gd -- guest`. Append `tour` to both commands for an unlisted room and host-disconnect test. For two-player blackjack, roulette, baccarat and Coin Toss, use the same host and guest commands with `dev/shared_check.gd`. The eight-seat simulations are in `dev/table_rules.gd`. Additional checks are in `dev/limo_check.gd`, `dev/foyer_check.gd`, `dev/hotel_check.gd` and `dev/mix_check.gd`. Launch with `-- --preview` to render an automated tour to the previews folder and exit. Add `--quick` after `--preview` to stop after the suite.


