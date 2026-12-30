local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local jincai = fk.CreateSkill { name = "fengsui_heg__jincai" }

jincai:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, _, target, player, data)
    return target and target == player and data and data.from and
      data.card and data.card.color == Card.Red and
      data.card.type ~= Card.TypeEquip and
      H.allGeneralsRevealed(data.from) and
      player:hasSkill(self.name)
  end,
  on_cost = function()
    return true
  end,
  on_use = function(self, _, _, player, data)
    local room = player.room
    local user = data.from
    if not user or not user:isAlive() then return end
    local place = room:askToChoice(user, {
      choices = { "fengsui_heg__jincai_main", "fengsui_heg__jincai_deputy" },
      skill_name = self.name, prompt = "#fengsui_heg__jincai-place",
    })
    local hideDeputy = place == "fengsui_heg__jincai_deputy"
    user:hideGeneral(hideDeputy)
    U.prohibitReveal(user, hideDeputy, self.name, "turn")
  end,
})

Fk:loadTranslationTable{
  ["fengsui_heg__jincai_main"] = "暗置主将",
  ["fengsui_heg__jincai_deputy"] = "暗置副将",
  ["#fengsui_heg__jincai-place"] = "矜才：选择暗置的武将牌",
}

return jincai
