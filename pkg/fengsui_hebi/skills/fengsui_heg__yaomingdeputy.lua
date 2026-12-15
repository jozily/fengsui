local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local yaomingdeputy = fk.CreateSkill { name = "fengsui_heg__yaomingdeputy", tags = { Skill.DeputyPlace } }
local countMark = "fengsui_heg__chuguang_count-round"

yaomingdeputy:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, _, target, player, data)
    return player:hasSkill(self.name) and U.getSkillPlace(player, self.name) == true and data and data.from and
      U.compareActualKingdom(player, data.from) and data.card and data.to and not U.compareActualKingdom(player, data.to) and
      (not data.use or #data.use.tos == 1) and
      -- 黜光失效边界：本轮发动次数未达到同势力角色数时才可发动
      player:getMark(countMark) < U.getChuguangSameCount(player)
  end,
  on_cost = function(self, event, _, player, data)
    local candidates = table.filter(data:getExtraTargets(), function(p) return data.from:canUseTo(data.card, p) end)
    if #candidates == 0 then return false end
    local chosen = player.room:askToChoosePlayers(player, { targets = candidates, min_num = 1, max_num = 1,
      skill_name = self.name, prompt = "#fengsui_heg__yaomingdeputy-add", cancelable = true })
    if chosen[1] then event:setCostData(self, chosen[1]); return true end
  end,
  on_use = function(self, event, _, player, data)
    local added = event:getCostData(self)
    player.room:setPlayerMark(player, "fengsui_heg__chuguang_target-round", added.id)
    player.room:addPlayerMark(added, "fengsui_heg__yaomingdeputy_target", 1)
    player.room:addPlayerMark(player, countMark, 1)
    U.refreshChuguangMark(player)
    U.swapGenerals(player.room, player)
    data:addTarget(event:getCostData(self))
  end,
})
return yaomingdeputy
