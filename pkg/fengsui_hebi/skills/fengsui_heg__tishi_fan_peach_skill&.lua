local H = require "packages.fengsui.hegemony_util"
local fanPeach = fk.CreateSkill { name = "fengsui_heg__tishi_fan_peach_skill&" }
fanPeach.audio_index = 0

fanPeach:addEffect("viewas", {
  pattern = "peach",
  prompt = "#fengsui_heg__tishi_fan_peach_skill&",
  card_filter = Util.FalseFunc,
  view_as = function(self, player)
    local card = Fk:cloneCard("peach")
    card.skillName = fanPeach.name
    return card
  end,
  before_use = function(self, player)
    player:broadcastSkillInvoke("fengsui_heg__fuyang")
    H.removeHegMark(player.room, player, "fengsui_heg__fan", 1)
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1
  end,
})

return fanPeach
