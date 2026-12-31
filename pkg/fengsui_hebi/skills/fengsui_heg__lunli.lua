local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local lunli = fk.CreateSkill { name = "fengsui_heg__lunli" }

lunli:addEffect(fk.GeneralRevealed, {
  anim_type = "control",
  can_trigger = function(self, _, target, player, data)
    if target ~= player or not player:hasSkill(self.name) or not data then return false end
    -- 前置：沦离拥有者武将牌均明置时才触发。
    if not H.allGeneralsRevealed(player) then return false end
    -- 只响应沦离所在的那张武将牌由暗转明，另一张明置时不触发。
    local place = U.getSkillPlace(player, self.name)
    if place == nil then return false end
    local general_name = H.getActualGeneral(player, place)
    return data.m == general_name or data.d == general_name
  end,
  on_cost = function()
    return true
  end,
  on_use = function(self, _, _, player)
    local room = player.room
    local cur = room.current
    if not cur or not cur:isAlive() then return end
    if H.allGeneralsRevealed(cur) then
      local place = room:askToChoice(cur, {
        choices = { "fengsui_heg__lunli_main", "fengsui_heg__lunli_deputy" },
        skill_name = self.name, prompt = "#fengsui_heg__lunli-place",
      })
      local hideDeputy = place == "fengsui_heg__lunli_deputy"
      cur:hideGeneral(hideDeputy)
      U.prohibitReveal(cur, hideDeputy, self.name, "turn")
    else
      room:damage { from = player, to = cur, damage = 1, skillName = self.name }
    end
  end,
})

Fk:loadTranslationTable{
  ["fengsui_heg__lunli_main"] = "暗置主将",
  ["fengsui_heg__lunli_deputy"] = "暗置副将",
  ["#fengsui_heg__lunli-place"] = "沦离：选择暗置的武将牌",
}

return lunli
