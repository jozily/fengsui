-- 锁定技，当你成为一张牌的目标后，若使用者不为你且你不在其攻击范围内，
-- 此牌对你无效。旧版完整存档见 tiaomuRemake.lua。
local tiaomu = fk.CreateSkill {
  name = "fengsui_heg__tiaomu",
  tags = { Skill.Compulsory },
}

tiaomu:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, _, target, player, data)
    return player:isAlive() and target == player and player:hasSkill(self.name) and
      data.from and data.from ~= player and
      not data.from:inMyAttackRange(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, _, target, player, data)
    data:setNullified(player)
  end,
})

return tiaomu
