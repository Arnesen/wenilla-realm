# The studio realm

A second game server for making scenes with bots and recording them. It runs on your own machine,
next to a normal local realm, and shares nothing with it but the extracted maps, which it reads and
never writes. The tools that use it are in wenilla: `crates/wenilla-studio` (stages and records)
and `crates/wenilla-film` (films the recording).

```bash
./studio/studioctl up        # first run: 5 to 10 minutes, to install the world database
./studio/studioctl status
./studio/studioctl logs mangosd
./studio/studioctl stop      # keeps its characters
./studio/studioctl destroy   # deletes its database, settings and logs; the maps stay
```

It needs the maps of a realm that has been set up on this machine. They are looked for in the
Docker volume `wenilla-realm_gamedata`; set `STUDIO_GAMEDATA` before the first `up` for another.

What differs from the realm people play on:

- **Local only.** The game ports (3724, 8085) and the console (7878) are published on 127.0.0.1.
  Never run this overlay on a server.
- **No website.** There is no login page, admin panel or Caddy. The native client and the tools
  connect directly.
- **Bots on, none by themselves.** The bot module runs, but only bots a scene asks for exist. Its
  tables are not in the realm's image, so `up` installs them from the commit `upstreams.env` pins.
- **Its own passwords**, in `studio/.env`, written on the first `up` and ignored by git.

Settings that differ are in `conf-studio.sh` and applied on every `up`.

| symptom | cause |
|---|---|
| every bot command answers nothing, the log says "currently disabled" | the bot module did not find its settings; the link in `studio/compose.yaml`'s `mangosd` command makes them visible |
| bots appear without gear, the log says `ai_playerbot_random_bots` doesn't exist | the bot tables are missing; run `./studio/studioctl up` again |
| `up` says a port is taken | another game server is running on 3724, 8085 or 7878 |
