local H = require "packages.fengsui.hegemony_util"
local tishi = fk.CreateSkill {
  name = "fengsui_heg__tishi",
  tags = { Skill.Compulsory },
  related_skills = { "fengsui_heg__fan_skill" },
}

local MARK_BY_LEN = {
  [1] = "fengsui_heg__fan",
  [2] = "vanguard",
  [3] = "yinyangfish",
  [4] = "companion",
}

local function checkReset(room, player)
  local max_n = math.min(player.maxHp or 3, 4)
  for n = 1, max_n do
    if player:getMark("fengsui_heg__tishi-" .. n .. "-game") == 0 then return end
  end
  player:clearSkillHistory("fengsui_heg__zhuiji", Player.HistoryGame)
  room:setPlayerMark(player, "fengsui_heg__zhuiji-disabled", 0)
  room:setPlayerMark(player, "fengsui_heg__zhuiji-damage", 0)
  room:setPlayerMark(player, "@fengsui_heg__zhuiji", 0)
end

local U = require "packages.fengsui.pkg.fengsui_hebi.util"

tishi:addEffect(fk.GeneralRevealed, {
  can_trigger = function(self, _, target, player, data)
    if not (target == player and player:hasShownSkill(self.name) and
        player:getMark("fengsui_heg__tishi_fan") == 0) then return false end
    local place = U.getSkillPlace(player, self.name)
    if place == nil then return false end
    return not data or (place == true and data.d) or (place == false and data.m)
  end,
  on_use = function(self, _, _, player)
    local room = player.room
    room:setPlayerMark(player, "fengsui_heg__tishi_fan", 1)
    H.addHegMark(room, player, "fengsui_heg__fan")
  end,
})

tishi:addEffect(fk.HpChanged, {
  can_trigger = function(self, _, target, player, data)
    return target == player and player:hasShownSkill(self.name) and data and
      player.hp >= 1 and player.hp <= math.min(player.maxHp or 3, 4) and
      player:getMark("fengsui_heg__tishi-" .. player.hp .. "-game") == 0
  end,
  on_use = function(self, _, _, player)
    local room, n = player.room, player.hp
    room:setPlayerMark(player, "fengsui_heg__tishi-" .. n .. "-game", 1)
    local nums = {}
    for i = 1, math.min(player.maxHp or 3, 4) do
      if player:getMark("fengsui_heg__tishi-" .. i .. "-game") ~= 0 then
        table.insert(nums, tostring(i))
      end
    end
    room:setPlayerMark(player, "@fengsui_heg__tishi", table.concat(nums, " "))
    local mark = MARK_BY_LEN[n]
    if mark then H.addHegMark(room, player, mark) end
    checkReset(room, player)
  end,
})

return tishi
