local H = require "packages.fengsui.hegemony_util"
local D = require "packages.fengsui.pkg.fengsui_hebi.daoli_util"
local daoli = fk.CreateSkill {
  name = "fengsui_heg__daoli",
  tags = {Skill.Limited},
}

-- 描述写「死亡后」，代码仍挂在 fk.Death：引擎在 fk.Deathed 之前会执行
-- BuryVictim（player:bury() 清空死者全部牌），挂 fk.Deathed 就拿不到牌。
-- 用低于悲秋的优先级保证同一死亡时机的结算顺序：悲秋先弃牌，悼离后取牌。
daoli:addEffect(fk.Death, {
  global = true,
  priority = 0.5,
  can_trigger = function(self, _, target, player)
    return target and target ~= player and
      player:hasSkill(self.name) and
      H.compareKingdomWith(player, target) and
      player:usedSkillTimes(self.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, _, _, player)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name, prompt = "#fengsui_heg__daoli-invoke",
    })
  end,
  on_use = function(self, _, target, player)
    D.prepare(player.room, player, target)
  end,
})

return daoli