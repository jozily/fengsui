local H = require "packages.fengsui.hegemony_util"
local fan = fk.CreateSkill { name = "fengsui_heg__fan_skill&" }

fan:addEffect("active", {
  anim_type = "draw",
  prompt = "#fengsui_heg__fan_skill&-active",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp > 1
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    H.removeHegMark(room, player, "fengsui_heg__fan", 1)
    room:damage { from = nil, to = player, damage = 1, skillName = fan.name }
    if player:isAlive() then room:drawCards(player, 2, fan.name) end
  end,
})

fan:addEffect("viewas", {
  pattern = "peach",
  prompt = "#fengsui_heg__fan_skill&-peach",
  card_filter = Util.FalseFunc,
  view_as = function(self, player)
    local card = Fk:cloneCard("peach")
    card.skillName = fan.name
    return card
  end,
  before_use = function(self, player)
    H.removeHegMark(player.room, player, "fengsui_heg__fan", 1)
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark("@!!fengsui_heg__fan") > 0 and player.hp <= 1
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__fan_skill&"] = "泛",
  ["@@fengsui_heg__fan"] = "泛",
  [":@@fengsui_heg__fan"] = "若你的体力值大于1，出牌阶段你可以弃置此标记，受到1点无来源伤害并摸两张牌；否则你可以将之当【桃】使用（回合外可以使用）。",
  ["#fengsui_heg__fan_skill&-active"] = "泛：弃置此标记，受到1点无来源伤害并摸两张牌",
  ["#fengsui_heg__fan_skill&-peach"] = "泛：弃置此标记，当【桃】使用",
  [":fengsui_heg__fan_skill&"] = "若你的体力值大于1，出牌阶段你可以弃置此标记，受到1点无来源伤害并摸两张牌；否则你可以将之当【桃】使用（回合外可以使用）。",
}

return fan
