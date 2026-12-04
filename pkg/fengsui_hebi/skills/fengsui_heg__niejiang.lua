local niejiang = fk.CreateSkill{
  name = "fengsui_heg__niejiang",
  tags = {Skill.Compulsory},
}

-- 全场唯一最低的「其他」角色：target 存活、不是技能拥有者，且全场最低
-- 体力值只属于 target 一人（并列最低不算）。
local function isUniqueLowestOther(room, target, player)
  if not target or target == player or not target:isAlive() then return false end
  local min_hp = 99
  for _, p in ipairs(room.alive_players) do
    if p.hp < min_hp then min_hp = p.hp end
  end
  if target.hp ~= min_hp then return false end
  for _, p in ipairs(room.alive_players) do
    if p ~= target and p.hp == min_hp then return false end
  end
  return true
end

-- 你与体力值全场唯一最低的其他角色的距离始终为 1
niejiang:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from == to or not from:hasSkill(niejiang.name) then return end
    local room = Fk:currentRoom()
    if not room then return end
    if isUniqueLowestOther(room, to, from) then return 1 end
  end,
})

-- 其受到伤害后，若伤害来源为你，你摸一张牌
niejiang:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(niejiang.name) then return false end
    if not data.from or data.from ~= player then return false end
    return isUniqueLowestOther(player.room, target, player)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, niejiang.name)
  end,
})

return niejiang
