-- 洄觞：锁定技，当你受到有来源的伤害后，你复原武将牌。若伤害来源横置状态与你不同，
-- 你摸两张牌且本回合不能成为其使用牌的目标。
local huishang = fk.CreateSkill {
  name = "fengsui_heg__huishang",
  tags = { Skill.Compulsory },
}

huishang:addEffect(fk.Damaged, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(self.name)
      and data.from and data.from ~= player and data.from:isAlive()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    -- 先复原武将牌（翻至正面、解除连环状态）
    if player:isAlive() then
      player:reset()
    end
    -- 复原后你必为竖置，故来源横置即视为横置状态不同
    if player.dead or from.dead then return end
    if from.chained ~= player.chained then
      player:drawCards(2, self.name)
      room:addTableMark(player, "fengsui_heg__huishang-turn", from.id)
    end
  end,
})

-- 本回合不能成为来源角色使用牌的目标
huishang:addEffect("prohibit", {
  global = true,
  is_prohibited = function(self, from, to, card)
    return from and to and card
      and table.contains(to:getTableMark("fengsui_heg__huishang-turn"), from.id)
  end,
})

return huishang
