-- 当其他角色的攻击范围变化后，若你因此进入其攻击范围内，你可令其摸至多其
-- 攻击范围数张牌且其本回合攻击范围减去等量值。旧版存档见 kuiliRemake.lua。
local kuili = fk.CreateSkill {
  name = "fengsui_heg__kuili",
}

local function rangeMark()
  return "fengsui_heg__kuili_atkrange-turn"
end

local function inRangeMark(other)
  return "fengsui_heg__kuili_inrange_" .. other.id
end

-- 攻击范围修正：按本回合累计的减量修正该角色的攻击范围
kuili:addEffect("atkrange", {
  correct_func = function(self, from)
    return -(from:getMark(rangeMark()) or 0)
  end,
})

local function syncInRange(player, other)
  local now = other:inMyAttackRange(player) and 1 or 0
  local old = player:getMark(inRangeMark(other))
  player.room:setPlayerMark(player, inRangeMark(other), now)
  return old, now
end

local function checkOne(self, player, other)
  if other == player or other.dead or player.dead then return end
  local old, now = syncInRange(player, other)
  if old == 1 or now ~= 1 then return end
  local room = player.room
  local range = other:getAttackRange()
  if range <= 0 then return end
  if not room:askToSkillInvoke(player, {
    skill_name = self.name,
    prompt = "#fengsui_heg__kuili-invoke::" .. other.id,
  }) then return end
  local choices = {}
  for i = 1, range do table.insert(choices, tostring(i)) end
  local choice = room:askToChoice(player, {
    choices = choices,
    skill_name = self.name,
    prompt = "#fengsui_heg__kuili-choice::" .. other.id .. "::" .. range,
    cancelable = true,
  })
  local n = tonumber(choice)
  if not n or n <= 0 then return end
  room:drawCards(other, n, self.name)
  room:addPlayerMark(other, rangeMark(), n)
end

local function checkAll(self, player)
  for _, other in ipairs(player.room.alive_players) do
    checkOne(self, player, other)
  end
end

-- 开局先记录一次当前是否已在各角色攻击范围内，避免刷新时误触发
kuili:addEffect(fk.GamePrepared, {
  global = true,
  can_trigger = function(self, _, target, player)
    return player:isAlive() and player:hasSkill(self.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, _, target, player)
    for _, other in ipairs(player.room.alive_players) do
      syncInRange(player, other)
    end
  end,
})

-- 装备、技能、明置状态等变化均可能改变攻击范围，统一复核
local check_events = {
  fk.AfterCardsMove,
  fk.EventAcquireSkill,
  fk.EventLoseSkill,
  fk.GeneralShown,
  fk.GeneralRevealed,
  fk.GeneralHidden,
  fk.TurnStart,
}

for _, event in ipairs(check_events) do
  kuili:addEffect(event, {
    global = true,
    can_trigger = function(self, _, target, player)
      return player:isAlive() and player:hasSkill(self.name)
    end,
    on_cost = Util.TrueFunc,
    on_use = function(self, _, target, player)
      checkAll(self, player)
    end,
  })
end

return kuili
