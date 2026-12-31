# Casino Royale relay

The Windows game already uses **royale-relay-production.up.railway.app**. Players only need the game. Invite codes belong to a single relay and expire when the casino closes.

## What runs where

- The server handles room codes, public listings, matchmaking, membership and directed messages. It reserves seat 1 for the host and admits seven guests. Private rooms never appear in the listing. A full casino drops out of discovery until a seat opens.
- The game host deals the cards, runs the clocks, validates actions and sends per-player snapshots. A guest sends actions only to that host. Relay clients use JSON with a versioned WebSocket endpoint at `/royale/v1`. The application stores no persistent room or profile data.
- This is a single-process service. Use one replica. Restarting, sleeping or replacing that process ends its rooms. The hosting provider may keep network and service logs. The host controls outcomes and the relay can read messages. Use only simulated bets.

## Run locally

Run `bun royale.ts` from this directory with Bun 1.4.4 or later. With no environment overrides the process listens on 127.0.0.1 port 8787. Check `http://127.0.0.1:8787/health`. Run `node test.mjs` with Node 22+ against an empty local instance to exercise discovery, invite privacy, message routing, invalid routes, disconnects and the room limit.

In the game use **Party → Online**, enter `127.0.0.1:8787` as the relay, then press **Refresh**. This exact loopback endpoint is the only plaintext exception.

To test from source, start the local relay, then run the following commands in two terminals from the Godot project directory.

```
godot --headless --script dev/party_check.gd -- host online
godot --headless --script dev/party_check.gd -- guest online
```

Append `tour` to both commands for private invite, movement and disconnect checks. Replace `party_check.gd` with `shared_check.gd` to exercise the four other tables. Omitting `online` runs the LAN tests. The optional `remote` argument after `online` uses the deployed relay and can list a public test casino. Reserve it for controlled deployment tests.

## Hosting another instance

The complete server is `royale.ts`. To reproduce the Railway setup, create a single Bun function with this source, generate a service domain, and enable idle sleep. Verify the workspace plan and usage allowance before deploying. The service uses the injected PORT and has no package installation, database or credential requirements. A first connection after sleep may take a few seconds.

For other providers run `bun royale.ts` behind a TLS reverse proxy that supports WebSocket upgrades. Set PORT and BIND_HOST for the chosen network interface. Route both `/health` and `/royale/v1` to the same instance. Block direct access to the unencrypted backend from the internet. Keep the WebSocket idle timeout longer than the eight-second heartbeat.

Enter the secure server domain under **Party → Online**. A successful discovery or join remembers it locally. Distributors can also put the domain in a one-line `relay.txt` beside the executable, or set the ROYALE_RELAY environment variable for initial selection. The environment variable takes priority. Use **Reset** in the game to return to the bundled relay.
