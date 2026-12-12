local fudao = fk.CreateSkill{
  name = "fengsui_heg__fudao",
  tags = { Skill.Limited },
}

local function getFudaoUse(player)
  local event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
  if not event then return end
  local use = event.data
  local extra = use.extra_data or {}
  if extra.fengsui_heg__fudao_from == player.id then return use end
end

fudao:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fudao.name) and
      player:usedSkillTimes(fudao.name, Player.HistoryGame) == 0 and not player:isKongcheng() and
      data.card.is_damage_card and not data.card.multiple_targets and data:isOnlyTarget(data.to)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = fudao.name,
      prompt = "#fengsui_heg__fudao-invoke::" .. data.to.id .. ":1",
    }) then
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(player:getCardIds("h"), fudao.name, player, player)
    data.extra_data = data.extra_data or {}
    data.extra_data.fengsui_heg__fudao_from = player.id
    data.extra_data.fengsui_heg__fudao_to = data.to.id
  end,
})

fudao:addEffect(fk.DamageCaused, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local use = getFudaoUse(player)
    return target == player and use and data.to.id == use.extra_data.fengsui_heg__fudao_to and
      data.card == use.card
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

fudao:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    local extra = data.extra_data or {}
    if extra.fengsui_heg__fudao_from ~= player.id or not extra.fengsui_heg__fudao_to then return false end
    local to = player.room:getPlayerById(extra.fengsui_heg__fudao_to)
    return target == player and player:isAlive() and to and to:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(data.extra_data.fengsui_heg__fudao_to)
    if player.dead or to.dead then return end
    -- 结算后若目标存活，其视为对你使用此牌。取此牌实体牌，避免虚拟牌无法使用。
    local card = data.card
    local ids = room:getSubcardsByRule(card, { Card.Processing, Card.DiscardPile })
    if #ids > 0 then card = Fk:getCardById(ids[1]) end
    room:useCard{
      from = to, tos = { player }, card = card,
      extraUse = true, bypass_times = true, bypass_distances = true,
    }
  end,
})

return fudao
