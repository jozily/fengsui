local heyi = fk.CreateSkill { name = "fengsui_heg__heyi" }

local function revealAndGain(room, player, source, target)
  local fromId = table.random(source:getCardIds(Player.Hand), 1)[1]
  local toId = table.random(target:getCardIds(Player.Hand), 1)[1]

  -- 依次展示：先来源、后目标，各自标明手牌所属
  room:showCards(fromId, source, player)
  room:showCards(toId, target, player)

  if Fk:getCardById(fromId).suit == Fk:getCardById(toId).suit then
    room:obtainCard(player, fromId, true, fk.ReasonPrey, player, heyi.name)
    if toId ~= fromId then
      room:obtainCard(player, toId, true, fk.ReasonPrey, player, heyi.name)
    end
  end
end

-- 每回合限一次，当你即将造成或受到伤害时，你可以依次展示伤害来源和目标
-- 各一张手牌，若两张牌花色相同，你获得这两张牌。
heyi:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(heyi.name) and
      player:getMark("fengsui_heg__heyi-turn") == 0
  end,
  on_cost = function(self, event, target, player, data)
    if #player:getCardIds(Player.Hand) == 0 or
      not data.to or not data.to:isAlive() or #data.to:getCardIds(Player.Hand) == 0 then
      return false
    end
    local room = player.room
    if not room:askToSkillInvoke(player, {
      skill_name = heyi.name,
      prompt = "#fengsui_heg__heyi-invoke",
    }) then return false end
    room:setPlayerMark(player, "fengsui_heg__heyi-turn", 1)
    return true
  end,
  on_use = function(self, event, target, player, data)
    revealAndGain(player.room, player, player, data.to)
  end,
})

heyi:addEffect(fk.DamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(heyi.name) and
      player:getMark("fengsui_heg__heyi-turn") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local source = data.from
    if not source or not source:isAlive() or #source:getCardIds(Player.Hand) == 0 or
      #player:getCardIds(Player.Hand) == 0 then return false end
    local room = player.room
    if not room:askToSkillInvoke(player, {
      skill_name = heyi.name,
      prompt = "#fengsui_heg__heyi-invoke",
    }) then return false end
    room:setPlayerMark(player, "fengsui_heg__heyi-turn", 1)
    return true
  end,
  on_use = function(self, event, target, player, data)
    revealAndGain(player.room, player, data.from, player)
  end,
})

return heyi
