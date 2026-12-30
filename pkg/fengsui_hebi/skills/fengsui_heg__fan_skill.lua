local H = require "packages.fengsui.hegemony_util"
local fan = fk.CreateSkill { name = "fengsui_heg__fan_skill" }
fan.audio_index = 0

local respondAsPeach = function(self, event, target, player, data)
  local room = player.room
  player:broadcastSkillInvoke("fengsui_heg__fan_skill")
  H.removeHegMark(room, player, "fengsui_heg__fan", 1)
  local peach = Fk:cloneCard("peach")
  peach.skillName = fan.name
  local result = {
    from = player,
    card = peach,
  }
  if event:isInstanceOf(fk.AskForCardUse) then
    result.tos = { player }
  end
  data.result = result
  return true
end

fan:addEffect("active", {
  anim_type = "negative",
  prompt = "#fengsui_heg__fan_skill",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:getMark("@!!fengsui_heg__fan") > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local highHp = player.hp > 1
    player:broadcastSkillInvoke("fengsui_heg__fan_skill")
    H.removeHegMark(room, player, "fengsui_heg__fan", 1)
    if highHp then
      room:damage { from = nil, to = player, damage = 1, skillName = fan.name }
      if player:isAlive() then room:drawCards(player, 2, fan.name) end
    else
      local peach = Fk:cloneCard("peach")
      peach.skillName = fan.name
      room:useCard { from = player, tos = { player }, card = peach }
    end
  end,
})

fan:addEffect(fk.AskForCardUse, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fan.name) and
      player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1 and
      data.pattern and Exppattern:Parse(data.pattern):matchExp("peach|0|nosuit|none") and
      not player:prohibitUse(Fk:cloneCard("peach")) and
      (data.extraData == {} or data.extraData.not_passive ~= true)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = fan.name })
  end,
  on_use = respondAsPeach,
})

fan:addEffect(fk.AskForCardResponse, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fan.name) and
      player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1 and
      data.pattern and Exppattern:Parse(data.pattern):matchExp("peach|0|nosuit|none") and
      not player:prohibitResponse(Fk:cloneCard("peach"))
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = fan.name })
  end,
  on_use = respondAsPeach,
})

return fan
