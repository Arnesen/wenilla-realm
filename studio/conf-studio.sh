#!/usr/bin/env bash
# conf-studio.sh — the studio realm's settings, applied on every start on top of what
# conf-defaults.sh seeded. Only ever runs against the studio project's own config volume.
set -euo pipefail
DST="${CONFIG_DIR:-/config}"

# Set `key = value` in a conf file, adding the key when the file does not have it.
put() {
  local file="${DST}/$1" key="$2" value="$3"
  if grep -qE "^${key//./\\.} *=" "${file}"; then
    sed -i -E "s|^${key//./\\.} *=.*|${key} = ${value}|" "${file}"
  else
    printf '%s = %s\n' "${key}" "${value}" >> "${file}"
  fi
}

# Bots only when asked for: the module on, no random population, and nobody idles because no
# player is near. Autologin is the module's whole scheduler, which also logs in the bots a scene
# makes; the population is what the two counts hold at zero.
put aiplayerbot.conf AiPlayerbot.Enabled 1
put aiplayerbot.conf AiPlayerbot.RandomBotAutologin 1
put aiplayerbot.conf AiPlayerbot.RandomBotAutoCreate 0
put aiplayerbot.conf AiPlayerbot.MinRandomBots 0
put aiplayerbot.conf AiPlayerbot.MaxRandomBots 0
put aiplayerbot.conf AiPlayerbot.RandomBotAccountCount 0
put aiplayerbot.conf AiPlayerbot.DisableActivityPriorities 1
# A bot keeps on what a scene had it wear, though it has better in its bags.
put aiplayerbot.conf AiPlayerbot.AutoEquipUpgradeLoot 0

# The recorder sees the whole room, from the first moment, without the intro film.
put mangosd.conf Visibility.Distance.Instances 300
put mangosd.conf SkipCinematics 2
put mangosd.conf Instance.IgnoreRaid 1
# The director is one character and leads casts of either side.
put mangosd.conf AllowTwoSide.Interaction.Group 1
put mangosd.conf AllowTwoSide.Interaction.Chat 1

chmod 0660 "${DST}"/*.conf
echo "==> conf-studio done"
