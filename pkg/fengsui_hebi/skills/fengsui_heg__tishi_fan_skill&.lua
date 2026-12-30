local H = require "packages.fengsui.hegemony_util"
local fan = fk.CreateSkill { name = "fengsui_heg__tishi_fan_skill&" }
fan.audio_index = 0

fan:addEffect("active", {
  anim_type = "negative",
  prompt = "#fengsui_heg__tishi_fan_skill&",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp > 1
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke("fengsui_heg__fuyang")
    H.removeHegMark(room, player, "fengsui_heg__fan", 1)
    room:damage { from = nil, to = player, damage = 1, skillName = fan.name }
    if player:isAlive() then room:drawCards(player, 2, fan.name) end
  end,
})

return fan
