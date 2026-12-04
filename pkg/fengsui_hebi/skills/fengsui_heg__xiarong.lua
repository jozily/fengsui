local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local xiarong = fk.CreateSkill {name = "fengsui_heg__xiarong"}
xiarong:addEffect(fk.Damaged, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    return player:hasSkill(self.name) and target and target:isAlive() and data.from and
      not data.from:inMyAttackRange(target) and
      H.allGeneralsRevealed(player)
  end,
  on_cost = function(self, _, target, player)
    return player.room:askToSkillInvoke(player, {skill_name = self.name, prompt = "#fengsui_heg__xiarong-invoke::" .. target.id})
  end,
  on_use = function(self, _, target, player)
    local room = player.room
    local place = U.getSkillPlace(player, self.name)
    if place == nil then return end
    player:hideGeneral(place)
    if target:isAlive() then
      room:recover{who = target, num = 1, recoverBy = player, skillName = self.name}
    end
  end,
})
return xiarong
