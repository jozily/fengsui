local H = require "packages.fengsui.hegemony_util"

local dexiang = fk.CreateSkill{
  name = "fengsui_heg__dexiang",
}

dexiang:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    local from = data.from
    return player:hasSkill(dexiang.name) and from and from ~= player and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      data.use and not data.use.fengsui_dexiang_used and
      not table.contains(data.use.tos, player) and
      player:distanceTo(from) <= 1 and H.allGeneralsRevealed(player) and
      table.contains(data:getExtraTargets(), player)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = dexiang.name,
      prompt = "#fengsui_heg__dexiang-trigger:::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    data.use.fengsui_dexiang_used = true
    H.doHideGeneral(player.room, player, player, dexiang.name)
    data:addTarget(player)
  end,
})

return dexiang
