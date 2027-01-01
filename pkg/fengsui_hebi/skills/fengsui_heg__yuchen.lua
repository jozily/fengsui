local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"

local yuchen = fk.CreateSkill { name = "fengsui_heg__yuchen" }
local bonus_mark = "fengsui_heg__yuchen_bonus"
local reuse_mark = "fengsui_heg__yuchen_reuse-turn"
local owner_key = "fengsui_yuchen_owner"

-- 新版：同势力角色使用单体伤害牌指定他人后，弃一张同花色的牌令此牌伤害+1；
-- 若此牌未造成伤害，原目标视为对技能拥有者使用此牌且伤害+1。
local function sameSuitCards(player, suit)
  return table.filter(player:getCardIds("he"), function(id)
    return Fk:getCardById(id).suit == suit
  end)
end

-- 技能已不在真实武将上（被换将/移除）时才返回假，不受明置/暗置影响。
local function ownsYuchen(player)
  return player and U.getSkillPlace(player, yuchen.name) ~= nil
end

-- 全局效果的 can_trigger 在座次遍历中会被每个玩家各调用一次，
-- target 是该事件的伤害来源/用牌者，不一定是毓尘拥有者。
-- 因此把拥有者 id 同时记在牌标记和本次使用数据的 extra_data 里，
-- 后续按 id 反查拥有者，并限定只在事件 target 座位结算一次。
local function bonusOwner(room, card, use)
  local id = 0
  if card then id = card:getMark(bonus_mark) or 0 end
  if (not id or id == 0) and use and use.extra_data then
    id = use.extra_data[owner_key] or 0
  end
  if not id or id == 0 then return nil end
  local owner = room:getPlayerById(id)
  if not owner or not owner:isAlive() or not ownsYuchen(owner) then return nil end
  return owner
end

yuchen:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(yuchen.name) or player:getMark(reuse_mark) > 0 then return false end
    if not data or not data.card or not data.card.is_damage_card or not data.from then return false end
    if not data.use or #data.use.tos ~= 1 then return false end
    local to = data.to
    if not to or to == data.from or not to:isAlive() then return false end
    if not H.compareKingdomWith(data.from, player) then return false end
    if data.card:getMark(bonus_mark) > 0 then return false end
    return #sameSuitCards(player, data.card.suit) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = sameSuitCards(player, data.card.suit)
    cards = U.chooseCardsFromList(room, player, cards, 1, 1,
      "#fengsui_heg__yuchen-invoke", yuchen.name, true)
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, yuchen.name, player, player)
    room:setCardMark(data.card, bonus_mark, player.id)
    if data.use then
      data.use.extra_data = data.use.extra_data or {}
      data.use.extra_data[owner_key] = player.id
    end
  end,
})

-- 以下两段都是【毓尘】的后续自动结算：只有最开始「弃置一张同花色牌」由玩家
-- 自己选择并提示，伤害+1 与未造成伤害时的反打一律静默。
-- mute 关配音与技能发动播报，no_indicate 关指示线，
-- is_delay_effect 跳过 revealBySkillName（不明置武将），
-- on_cost 直接返回 true 跳过引擎默认的「是否发动」询问框。
yuchen:addEffect(fk.DamageCaused, {
  global = true,
  mute = true,
  no_indicate = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not target or player ~= target then return false end
    if not player or not player.room or not data or not data.card then return false end
    if bonusOwner(player.room, data.card) then return true end
    -- 反打牌不带 bonus_mark，靠反打期间拥有者身上的 reuse_mark 补 +1。
    for _, p in ipairs(player.room.alive_players) do
      if p:getMark(reuse_mark) > 0 and ownsYuchen(p) then return true end
    end
    return false
  end,
  on_cost = function()
    return true
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

yuchen:addEffect(fk.CardUseFinished, {
  global = true,
  mute = true,
  no_indicate = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not target or player ~= target then return false end
    if not player or not player.room or not data or not data.card then return false end
    local owner = bonusOwner(player.room, data.card, data)
    return owner and owner:getMark(reuse_mark) == 0
  end,
  on_cost = function()
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = data.card
    -- bonus_mark 只服务于本次牌的结算，结算完必须清除，
    -- 否则这张实体牌以后每次造成伤害都会再次被 DamageCaused 加伤。
    local function clearBonus()
      room:setCardMark(card, bonus_mark, 0)
    end
    local owner = bonusOwner(room, card, data)
    if not owner then
      clearBonus()
      return
    end
    local dealt = 0
    if data.damageDealt then
      for _, n in pairs(data.damageDealt) do dealt = dealt + (tonumber(n) or 0) end
    end
    if dealt > 0 then
      clearBonus()
      return
    end
    local origin = data.tos and data.tos[1]
    if not origin or not origin:isAlive() or not owner:isAlive() then
      clearBonus()
      return
    end
    local cardName = card.name
    if not cardName then
      clearBonus()
      return
    end
    -- reuse_mark 兼作「伤害+1」凭据与递归保护：反打的牌在 TargetSpecified
    -- 阶段会被跳过，DamageCaused 阶段据此 +1；调用返回后即清除。
    -- 反打属静默结算：不挂技能名，牌的使用日志里不出现「毓尘」。
    clearBonus()
    room:setPlayerMark(owner, reuse_mark, 1)
    room:useVirtualCard(cardName, nil, origin, owner, nil, true)
    room:setPlayerMark(owner, reuse_mark, 0)
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__yuchen"] = "毓尘",
  [":fengsui_heg__yuchen"] = "当一名同势力角色使用单体伤害牌指定其他角色后，你可以弃置一张同花色的牌令此牌伤害+1，若此牌未造成伤害，原目标视为对你使用此牌且伤害+1。",
  ["#fengsui_heg__yuchen-invoke"] = "毓尘：请选择一张与此牌花色相同的牌弃置",
}

return yuchen
