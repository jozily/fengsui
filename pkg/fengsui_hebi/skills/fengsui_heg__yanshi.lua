local H = require "packages.hegemony.util"
local s = fk.CreateSkill { name = "fengsui_heg__yanshi", tags = { Skill.Compulsory } }

-- 本局首次造成/受到伤害后结“誓”，只结一次。
-- SWORN 记录本局已结过誓，避免衅刃结算清掉 TARGET 后再次结誓。
local SWORN = s.name .. "_sworn"
local TARGET = s.name .. "_target"           -- 誓者 id，记在自己身上（隐藏）
local OATH = "@fengsui_heg__yanshi_target"   -- 挂在誓者身上的可见标记

local function isSworn(player, other)
  return other and other:isAlive() and other ~= player and
    tonumber(player:getMark(TARGET)) == other.id
end

-- 结誓：本局首次造成伤害后，令受伤角色获得“誓”
s:addEffect(fk.Damage, {
  global = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:isAlive() and player:hasShownSkill(s.name) and
      player:getMark(SWORN) == 0 and data.to and data.to ~= player and data.to:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, SWORN, 1)
    room:setPlayerMark(player, TARGET, data.to.id)
    room:setPlayerMark(data.to, OATH, 1)
  end,
})

-- 结誓：本局首次受到伤害后，令来源获得“誓”
s:addEffect(fk.Damaged, {
  global = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:isAlive() and player:hasShownSkill(s.name) and
      player:getMark(SWORN) == 0 and data.from and data.from ~= player and data.from:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, SWORN, 1)
    room:setPlayerMark(player, TARGET, data.from.id)
    room:setPlayerMark(data.from, OATH, 1)
  end,
})

-- 每回合对彼此造成的伤害+1：赵娥 → 誓者，且造成伤害后摸两张牌。
-- 用 -turn 后缀，引擎在回合开始时自动清零（沿用 heyi 的 -round 同类写法）。
s:addEffect(fk.DamageCaused, {
  global = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:isAlive() and player:hasShownSkill(s.name) and
      isSworn(player, data.to) and player:getMark(s.name .. "_out-turn") == 0
  end,
  on_use = function(self, event, target, player, data)
    data.damage = data.damage + 1
    player.room:setPlayerMark(player, s.name .. "_out-turn", 1)
    player:drawCards(2, s.name)
  end,
})

-- 每回合对彼此造成的伤害+1：誓者 → 赵娥
s:addEffect(fk.DamageInflicted, {
  global = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:isAlive() and player:hasShownSkill(s.name) and
      isSworn(player, data.from) and player:getMark(s.name .. "_in-turn") == 0
  end,
  on_use = function(self, event, target, player, data)
    data.damage = data.damage + 1
    player.room:setPlayerMark(player, s.name .. "_in-turn", 1)
  end,
})

-- 誓者死亡后清掉配对与可见标记，避免残留
s:addEffect(fk.Deathed, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return player:hasShownSkill(s.name) and isSworn(player, target)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, TARGET, 0)
    player.room:setPlayerMark(target, OATH, 0)
  end,
})

return s
