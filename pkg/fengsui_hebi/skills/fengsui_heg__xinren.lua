local H = require "packages.hegemony.util"
local s = fk.CreateSkill { name = "fengsui_heg__xinren", tags = { Skill.Compulsory, Skill.Limited } }

local function damageCard(card)
  return card and (card.is_damage_card or card.trueName == "fire_attack" or card.name == "fire_attack")
end
local function damageIds(player)
  return table.filter(player:getCardIds("h"), function(id)
    return damageCard(Fk:getCardById(id))
  end)
end

-- 状态技注册在房间级 status_skills 上，引擎会对每个角色调用回调，
-- 必须自己判定归属，否则会变成全场共享衅刃。
local function hasXinren(player)
  return player ~= nil and player:hasSkill(s.name)
end

-- 新描述：伤害类卡牌普通阶段可正常使用，不再有红色禁用的限制，
-- 只是不计入手牌上限。故移除原 prohibit_use 效果。
s:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return hasXinren(player) and damageCard(card)
  end,
})

-- 新描述：伤害类卡牌无距离限制（不再只限黑色）。
s:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return hasXinren(player) and damageCard(card)
  end,
})

-- 衅刃改为“确定势力且已有誓者后”触发：
-- 魇誓的誓本局首次造成/受到伤害后才结，晚于明置，
-- 故只在 GeneralRevealed 上判定会错过。这里监听 Damage/Damaged 结算后，
-- 一旦有誓者且势力已定即爆发；换将时也保留一次机会。
local function canTriggerAfterOath(self, _, target, player)
  local targetId = tonumber(player:getMark("fengsui_heg__yanshi_target"))
  return target == player and player:hasSkill(s.name) and
    player:getMark(s.name .. "_used") == 0 and player.kingdom ~= "unknown" and
    targetId ~= nil and targetId ~= player.id
end

local function useAgainstOath(self, _, target, player)
  local room = player.room
  -- 由伤害事件直接触发，不经过 SkillEffect，手动补齐限定技记录与大招特效。
  player:addSkillUseHistory(s.name, 1)
  room:notifySkillInvoked(player, s.name)
  room:setPlayerMark(player, s.name .. "_used", 1)
  local targetId = tonumber(player:getMark("fengsui_heg__yanshi_target"))
  local victim = targetId and room:getPlayerById(targetId) or nil
  room:showCards(player:getCardIds("h"), player, player)
  if victim and victim:isAlive() then
    for _, id in ipairs(damageIds(player)) do
      if player:isAlive() and room:getCardArea(id) == Card.PlayerHand then
        local card = Fk:getCardById(id)
        room:useCard{
          from = player, tos = { victim }, card = card,
          extraUse = true, bypass_times = true, bypass_distances = true,
        }
      end
    end
  end
  local place = H.inGeneralSkills(player, s.name)
  if place then
    H.removeGeneral(player, place == "d", s.name)
    room:setPlayerMark(player, "fengsui_heg__yanshi_target", 0)
    if victim then room:setPlayerMark(victim, "@fengsui_heg__yanshi_target", 0) end
  end
end

-- 结誓发生在 fk.Damage/fk.Damaged 的 on_use，衅刃的 trigger 在同一事件
-- 的稍后阶段判定，此时 TARGET 已写入，能立即抓到誓者。
s:addEffect(fk.Damage, {
  global = true,
  can_trigger = canTriggerAfterOath,
  on_use = useAgainstOath,
})
s:addEffect(fk.Damaged, {
  global = true,
  can_trigger = canTriggerAfterOath,
  on_use = useAgainstOath,
})

-- 若结誓时势力尚未确定，之后明置/换将确定势力时再补一次触发机会。
s:addEffect(fk.GeneralRevealed, {
  can_trigger = canTriggerAfterOath,
  on_use = useAgainstOath,
})
s:addEffect(H.GeneralTransformed, {
  can_trigger = canTriggerAfterOath,
  on_use = useAgainstOath,
})

return s
