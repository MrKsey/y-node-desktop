# Changelog

## 1.6.2

- **The bundled Yggdrasil core is 0.5.16.** The new release fixes routing when several links reach the same peer, restores broken paths and stale coordinates, cuts memory use in packet queues, and fixes races when peers are added and removed quickly; the local fixes of the project (keepalive, peer and path timeouts, route resets and the overlay deadlock fix) are rebased onto it.
- **A peer counts as connected only after its handshake.** The core now reports a link as up only when the overlay session is established, so the peer list and the supervisor stop treating a socket that is still dialling as a live peer.
- **Removing a link the core does not have configured is not an error.** Yggdrasil 0.5.16 answers "peer is not configured" for incoming or temporary links, and the peer list update ignores that answer instead of reporting a failure.

## 1.6.1

- **The resolver check asks the system resolvers at the same time.** The in-network list was already probed in parallel, but the ordinary resolvers of System DNS mode were checked one after another, so a silent entry held the whole check for its full timeout; every server is now asked at once.

## 1.6.0

- **A link that goes quiet for a moment keeps its connection.** The bundled core declared a peer dead after three seconds without an answer, a wired-link figure: a laptop on Wi-Fi answers slower after a power-save pause, and the link was redialled although the peer was fine; the deadline is now a minute, and a peer that really went away is still caught by the health check.
- **A cached route no longer outlives the traffic that kept it fresh.** The bundled core never invalidated a route when a remote node moved in the tree, so a stale path carried packets into nothing until its timer expired; the path timeout is now three minutes instead of fifteen, and the table is reset when the parent changes or a link goes away.
- **A resolver that stopped answering is dropped alone.** A DNS lookup with no answer now forgets the route to that resolver and asks again on a fresh one, while the exit path and the routes of every other destination stay; before, only a reconnect brought a red resolver back.
- **The resolver check asks every server at the same time.** A sequential walk spent a full timeout on each silent server before it reached the live one, so one dead entry made the whole check look slow.
- **"No such name" from the exit resolver is a real answer.** Treating it as a failure sent the query to the local network, a leak the exit is meant to prevent, and wrote a warning per lookup for every .onion and _https challenge name.
- **The exit card shows the distance to the exit, not the route lookup.** The first status request on a fresh tunnel paid for building the path, and that time appeared as the latency; a slow first answer is now measured again on the built path.
- **The UDP relay of the exit stays warm between lookups.** The exit closes an association that stays silent for two minutes, so the next exit DNS lookup paid for a fresh control connection over the overlay; the keepalive now touches a live relay with one small query.
- **The first UDP association waits for the route to the exit.** A datagram that arrived at the moment the tunnel came up opened the control connection before the multi-hop route existed, spent its whole budget on the lookup and logged "context deadline exceeded" for an exit that answered a second later.

## 1.5.22

- **A lost DNS datagram is retried over TCP instead of failing the lookup.** A machine that just woke up loses the first packet while the overlay builds its route, and the lookup gave up on that single miss; it now repeats the query over TCP, the same way the resolver check already does.
- **A resolver is no longer declared dead after one lost UDP packet.** The check marked a server unreachable when its first datagram went missing, so a working resolver could stay red until the next manual check; the query is repeated over TCP before the verdict, and a red mark now needs both transports to fail.

## 1.5.21

- **The route to the exit survives a sleep of the machine.** ironwood dropped an idle path after a minute, and the first connection after a wake waited for a new lookup while the exit looked unreachable; the bundled copy now keeps a path for fifteen minutes, and a route that is really dead is still caught by the exit probe.
- **The keepalive setting now keeps the exit route alive.** The slider sent frames on every peer link, which the fixed 25-second frame keepalive already does; it now sends a SOCKS greeting to the exit every N seconds, so an idle tunnel keeps its route and a machine that just woke up reaches the exit at once.
- **The exit keepalive slider is disabled without an exit node.** Settings → Connection greys the slider out and says that an exit node has to be chosen first, instead of saving a value that does nothing.

## 1.5.20

- **"Check now" asks only the selected exit and answers in seconds.** The button checked every stored profile one after another on one shared budget, so a silent profile made the selected node wait for the whole timeout; the card now checks the active profile alone, and the background health poll runs the profiles in parallel with eight seconds each.
- **A check that ran out of budget no longer marks the exit unreachable.** A status call that expired before the exit could be asked is not a verdict about the exit, and the previous state now stays until a real answer or a failed probe.
- **The exit card stops showing a stale verdict while a check is in flight.** The selected profile is marked as "Connecting" when a manual check starts, so a slow exit no longer reads as dead until the answer arrives.
- **A keepalive is on by default.** A router or carrier NAT forgets a silent mapping in tens of seconds, and the default of zero left every link without one; a fresh install now sends a frame every 25 seconds, and the node log names the interval it started with.

## 1.5.19

- **An idle link keeps its NAT mapping with a keepalive.** A home router or a carrier NAT forgets a silent mapping in tens of seconds, so the next packet was dropped and the link reported a reset; Settings → Connection now has a keepalive slider (0, 5-300 seconds, 25 recommended) that sends one frame per interval on every link, and a change reaches a running tunnel at once.
- **One DNS line per failed query instead of two.** The datagram attempt of each exit resolver wrote its own debug line, so a group of two resolvers buried the single line of the race; the failure is now reported once per query.

## 1.5.18

- **A UDP lookup leaves time for its TCP fallback.** The datagram attempt took the whole stage budget and the TCP attempt then started with an expired context, so a resolver that never answered killed the query that TCP could have served; the datagram attempt now has its own shorter budget.
- **The first seconds after a start no longer look like an outage.** A lookup or a connection that raced the peer handshake while the path was warming up is logged at debug instead of a warning, so a normal start stops filling the log with "the exit node is not reachable".

## 1.5.17

- **A cached answer reaches the client that asked.** The entry kept the transaction id of the lookup that filled the cache, and a client drops a reply whose id does not match the question, so a name that was already in the cache looked unresolvable until the entry expired; the answer is now renumbered for every query, the same fix the Android client got in 1.5.49.

## 1.5.16

- **The forum of the network opens without an exit node.** The resolver of the provider refused `forum.yggdrasil.link` and the system resolver does not know the name, so the page failed even though the address exists as an AAAA record of Yggdrasil; without an exit the public resolver list of the app is now asked directly, the same path the Android client takes.
- **Adding a peer raises "Peers in the tunnel" in Settings at once.** The core already lifted the target when the list grew, but the page kept the old configuration; the peer list is followed by a fresh read of the settings.
- **The exit DNS line disappears when the chain is practically loaded.** The panel percentage is rounded down, so a resolver that was one block behind read 99% and the loading line stayed on the exit card forever.

## 1.5.15

- **A peer tells its story on click.** Every row of the active peer list, on the tunnel screen and on the peers page, opens a dialog with the URI, scheme, port, direction, latency, cost, Yggdrasil address, public key, uptime, traffic and the last error of the link, so a peer that looks slow can be inspected without reading the log.
- **Adding a peer raises the active peer count.** The count is the number of links the node keeps, and a list longer than it used to leave the new peers unused until the slider was moved by hand; adding a peer now lifts the count to the size of the list.
- **The exit DNS shows how far its chain download has got.** While the Alfis resolver of the exit node downloads the chain, the DNS tile and the exit card read "Starting…" or "Initializing: N%" instead of "Not working", and the tunnel checks the resolver again once the chain is ready.
- **The peer count stops at 20 and says what is enough.** The slider is capped at twenty peers and the hint under it says that three to five peers are enough for a healthy tree.

## 1.5.14

- **The core no longer freezes under a busy video feed.** Ironwood applied backpressure to a session while its packet reader was waiting for the consumer, and that consumer could be inside a write to the same session: every actor of the overlay stopped answering at once, the exit looked dead and the DNS resolvers timed out until the node was restarted. The bundled copy of ironwood breaks that cycle, so a long browsing session keeps the core responsive. This is the same defect that made the Android client rebuild its tunnel under Reels.

## 1.5.13

- **The client no longer runs out of local ports after a few minutes of browsing.** Every connection that goes through the exit node is an endpoint of the node's own userspace stack, and a closed one held its port for the default 60-second TIME_WAIT; a browser opened short connections faster than a range of 900 ports could release them, and the dial then failed for the exit health poll, the DNS check and every new proxied connection alike, which looked like a dead core although every link was up. The range is now 4000 ports (61000-64999), the stack chooses the port itself so a lingering one can be reused, and TIME_WAIT is 5 seconds.
- **A link whose socket is alive but whose overlay session is gone is replaced.** The core reports such a peer as "up" because the TCP connection is open, while ironwood has already dropped it and nothing is routed through it; the peer supervisor now counts only a link with a measured overlay latency as live, so a silent one is swapped for a fresh peer from the pool.
- **A failed internal dial names its cause in the log.** The number of connected endpoints and of opened and closed connections is logged with the port failure, so the next report shows whether the range was exhausted or something else broke.

## 1.5.12

- **A plain SOCKS5 exit no longer shows as "Unreachable".** A profile added without an invite and token has no status API, so the missing answer was read as a dead node while every connection went through it; the bridge now checks the SOCKS port when the API stays silent, marks such a profile online with a "socks5" label and keeps "unreachable" for a node whose SOCKS port does not answer either.

## 1.5.11

- **The peer list is ranked from the nearest country, not the farthest one.** The comparator of the catalogue had its two distance branches swapped, so after the home country the list went from the far end of the world towards the border, and the quarter of the discovery window kept for the closest foreign countries was spent on the most distant ones: a search from Moscow tested Brazil while Finland was never asked. The countries now follow the distance from the detected location, nearest first, both on the Peers page and in the round itself.

## 1.5.10

- **Find peers ranks the answers by access time, not by country.** The results were grouped by country: every server of the detected country came first, so a node in Vladivostok was shown above a faster one in Finland, and the replacement pool kept the same order. The country is only a prior now: the round still starts with the local servers, the list follows the measured latency alone, and a quarter of the discovery window is always kept for the closest foreign countries, so a large home country cannot hide a faster neighbour across the border.

## 1.5.9

- **The pinned exit peer and its resolver can be removed while the exit is off.** With the exit switch off, the pinned peer of the exit node shows a cross instead of the lock, and the cross takes the peer out of the active list; the resolver of the **DNS exit node** switch does the same in the tunnel DNS list. Switching the exit on brings the peer and the resolver back and the crosses turn into locks again. The **DNS exit node** switch keeps its position, so the choice is not lost.

## 1.5.8

- **A resource added by hand is never shown as built in.** The "built in" badge belongs to the catalogue, but it was decided by the entry id: editing a built-in entry into another address kept its `builtin:` id, and an older build could leave a `builtIn` flag in `config.json`, so `https://2ip.io` appeared with the badge. Editing the address of a built-in entry now turns it into a plain user resource and hides the original default; a configuration written by an older build is repaired on start, so an existing entry loses the badge after the update.
- **The idle client no longer spins the CPU or grows in memory.** The pulse animation on the tunnel card ran in a loop even while the tunnel was off, repainting the page sixty times a second, and every status tick rebuilt the whole window even when nothing had changed. The animation now runs only while the link is coming up or up and the page is on screen, and a status or list refresh that produced the same data no longer notifies the UI.
- **About shows the source code of this client.** The **Source code** line opens `https://github.com/MrKsey/y-node-desktop`.

## 1.5.7

- **The Results card is sorted by latency.** The list now shows the fastest answer first, in the same order "Add the best N" ranks it, so the peers the button keeps are the rows at the top of the card instead of one that was hidden below the fold.

## 1.5.6

- **A second disconnect no longer leaves the client on the network.** Connect closed the stop channel of the previous session, and after a disconnect that channel was already closed: the second connect panicked inside the HTTP handler, the window showed "disconnected" while the node, the exit polling and the local proxy kept running, and the next connect answered "node is already running". Every session now owns a fresh stop channel, Disconnect clears it, and a stale node is released before a new one starts. The node is stopped before the status loop is awaited, so a stuck call cannot keep the client online.
- **Auto mode keeps IPv4.** A name that has an IPv4 address is never switched to IPv6: the AAAA query is asked only when the name has no A record. **Prefer** still puts IPv6 first; **Off** uses IPv4 only.
- **Faster and more reliable DNS.** The resolvers of one group are queried in parallel and the first usable answer wins, so one dead Yggdrasil resolver no longer delays every `.ygg` name by its timeout. Each group (exit, local, system) has its own three-second budget instead of one shared timeout.
- **The client reports its version on every connect.** The exit node keeps the device name and the app version from the last registration, so X-Node kept showing the version from the day the invite was redeemed. A registered client now registers once per session with an empty invite, which the server accepts for an allowlisted address.
- **"Add the best N" adds the rows from the top of the list.** A candidate added by the call was treated as infinitely slow because the live peer list did not know it yet, so every next row replaced it and the button ended with a peer from the bottom of the list.
- **Quieter proxy log.** A browser that closes a tab or cancels a download no longer writes "wsasend: An existing connection was forcibly closed" as a tunnel warning; the line is kept in the debug log.
- **Installers for every platform.** macOS releases now include a `.pkg` that installs into **Applications**, Linux releases include a `.deb` that installs into `/opt` with a menu entry, and the Windows installer restores the system proxy when it has to stop a running copy before an update.

## 1.5.5

- **A complete disconnect.** Disconnecting the tunnel now cancels the exit health check and any peer probe that is already running, closes the exit UDP association and releases the Yggdrasil node before the window says "disconnected". The core no longer keeps polling the exit or holding a Yggdrasil link after the button is pressed.
- **IPv6 follows the exit node.** With the IPv6 mode on **Auto**, a name is resolved to IPv4 first and to IPv6 only when the exit reports a working IPv6 path; **Prefer** puts IPv6 first and falls back to IPv4; **Off** uses IPv4 only.
- **Exit node card.** The card shows the "IPv6 off" state and explains why the client stopped sending IPv6 traffic.
- **Automatic update check.** **Settings → Update** now checks GitHub for a newer release on launch (optional) and on demand, and opens the release page.

## 1.0.0

- First public desktop build: Yggdrasil node, local HTTP and SOCKS5 proxy, system proxy switch, peers, DNS, exit nodes, services catalogue, logs and tray.
