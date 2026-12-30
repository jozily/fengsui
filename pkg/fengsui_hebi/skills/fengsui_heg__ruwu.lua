local H = require "packages.fengsui.hegemony_util"
local ruwu = fk.CreateSkill {
  name = "fengsui_heg__ruwu",
  tags = { Skill.Compulsory },
}
local CHECKED = "fengsui_heg__ruwu_checked"

local function revealedGeneral(p, isDeputy)
  local name = isDeputy and p.deputyGeneral or p.general
  if not name or name == "" or name == "anjiang" then return nil end
  return Fk.generals[name]
end

local function isCompanionPair(g1, g2)
  return g1 and g2 and (g1:isCompanionWith(g2) or g2:isCompanionWith(g1))
end

local function anyCompanionOnField(room)
  local revealed = {}
  for _, p in ipairs(room.alive_players) do
    for _, isDeputy in ipairs({false, true}) do
      local g = revealedGeneral(p, isDeputy)
      if g then table.insert(revealed, g) end
    end
  end
  for i = 1, #revealed do
    for j = i + 1, #revealed do
      if isCompanionPair(revealed[i], revealed[j]) then return true end
    end
  end
  return false
end

local function check(room, player)
  if not (player and player:isAlive() and player:hasSkill(ruwu.name, true)) then return end
  if player:getMark("@!!companion") > 0 then return end
  local main = revealedGeneral(player, false)
  local deputy = revealedGeneral(player, true)
  if not main or not deputy then return end
  local combo = main.name .. "|" .. deputy.name
  if player:getMark(CHECKED) == combo then return end
  room:setPlayerMark(player, CHECKED, combo)
  if anyCompanionOnField(room) then return end
  player:broadcastSkillInvoke(ruwu.name)
  H.addHegMark(room, player, "companion")
  if type(room.doSuperLightBox) == "function" then
    room:doSuperLightBox("packages/fengsui/pkg/fengsui_effect/qml/Companion.qml")
  end
end

ruwu:addEffect(fk.GeneralRevealed, {
  global = true,
  can_refresh = function() return true end,
  on_refresh = function(self, _, _, player)
    check(player.room, player)
  end,
})

ruwu:addEffect(H.GeneralTransformed, {
  global = true,
  can_refresh = function() return true end,
  on_refresh = function(self, _, _, player)
    player.room:setPlayerMark(player, CHECKED, 0)
    check(player.room, player)
  end,
})

return ruwu
