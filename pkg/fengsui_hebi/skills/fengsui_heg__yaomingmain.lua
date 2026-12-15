local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local yaomingmain = fk.CreateSkill { name = "fengsui_heg__yaomingmain", tags = { Skill.MainPlace } }
local countMark = "fengsui_heg__chuguang_count-round"

yaomingmain:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, _, target, player, data)
    return player:hasSkill(self.name) and U.getSkillPlace(player, self.name) == false and data and data.from and
      data.from ~= player and not U.compareActualKingdom(player, data.from) and data.card and data.to and
      U.compareActualKingdom(player, data.to) and (not data.use or #data.use.tos == 1) and
      -- 黜光失效边界：本轮发动次数未达到同势力角色数时才可发动
      player:getMark(countMark) < U.getChuguangSameCount(player)
  end,
  on_cost = function(self, _, _, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = self.name,
      prompt = "#fengsui_heg__yaomingmain-invoke::" .. data.to.id })
  end,
  on_use = function(self, _, _, player, data)
    player.room:setPlayerMark(player, "fengsui_heg__chuguang_target-round", data.to.id)
    player.room:addPlayerMark(data.to, "fengsui_heg__yaomingmain_target", 1)
    player.room:addPlayerMark(player, countMark, 1)
    U.refreshChuguangMark(player)
    U.swapGenerals(player.room, player)
    data:cancelTarget(data.to)
  end,
})
return yaomingmain
