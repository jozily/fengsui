-- 梁绿珠·玙坠
-- 1. 进入濒死状态时，可移除此武将牌，令一名角色重铸所有牌并获得"惘梦"。
-- 2. 当此武将牌即将失去时（移除 / 变更 / 与其他角色易位），可令一名角色展示所有牌，
--    其重铸其中所有有同名牌的牌和牌名字数最大的牌。
local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"

local yuzhui = fk.CreateSkill {
  name = "fengsui_heg__yuzhui",
}

local remove_mark = "fengsui_heg__yuzhui_remove"
local remove_place = "fengsui_heg__yuzhui_remove_place"

-- 此武将牌是否为玙坠所在的武将牌（技能尚未卸下时的"即将"事件里可判）
local function isYuzhuiGeneral(player, is_deputy)
  if not player or not player:isAlive() then return false end
  local g = Fk.generals[H.getActualGeneral(player, is_deputy)]
  return g and table.contains(g:getSkillNameList(true), yuzhui.name) or false
end

yuzhui:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuzhui.name) and
      player:getMark(remove_mark) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#fengsui_heg__yuzhui-choose",
      skill_name = yuzhui.name,
      cancelable = true,
    })
    if #tos > 0 then
      local is_deputy = U.getSkillPlace(player, yuzhui.name)
      event:setCostData(self, { to = tos[1], is_deputy = is_deputy == true })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    local to = cost.to
    room:setPlayerMark(player, remove_mark, 1)
    room:setPlayerMark(player, remove_place, cost.is_deputy and 2 or 1)
    -- 令目标重铸所有牌，并获得"惘梦"
    if to:isAlive() then
      local ids = to:getCardIds("he")
      if #ids > 0 then
        room:recastCard(ids, to, yuzhui.name)
      end
      room:handleAddLoseSkills(to, "fengsui_heg__wangmeng", nil, false)
    end
  end,
})

-- 濒死结算结束后真正移除此武将牌（避免结算中移除引发异常）
yuzhui:addEffect(fk.AfterDying, {
  global = true,
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark(remove_mark) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, remove_mark, 0)
    if player:isAlive() then
      H.removeGeneral(player, player:getMark(remove_place) == 2)
    end
    room:setPlayerMark(player, remove_place, 0)
  end,
})

-- "即将失去此武将牌"的第二段效果：令一名角色展示所有牌并重铸
local function hasCardTarget(room)
  for _, p in ipairs(room.alive_players) do
    if #p:getCardIds("he") > 0 then return true end
  end
  return false
end

local lose_cost = function(self, event, target, player, data)
  local room = player.room
  local tos = room:askToChoosePlayers(player, {
    targets = table.filter(room.alive_players, function(p)
      return #p:getCardIds("he") > 0
    end),
    min_num = 1,
    max_num = 1,
    prompt = "#fengsui_heg__yuzhui-show",
    skill_name = yuzhui.name,
    cancelable = true,
  })
  if #tos > 0 then
    event:setCostData(self, { to = tos[1] })
    return true
  end
end

local lose_use = function(self, event, target, player, data)
  local room = player.room
  local to = event:getCostData(self).to
  if not to:isAlive() then return end
  local ids = to:getCardIds("he")
  if #ids == 0 then return end
  room:showCards(ids, to)
  -- 统计每个牌名出现的次数
  local nameCount = {}
  for _, id in ipairs(ids) do
    local name = Fk:getCardById(id).name
    nameCount[name] = (nameCount[name] or 0) + 1
  end
  local toRecast = {}
  local maxLen = -1
  for _, id in ipairs(ids) do
    local card = Fk:getCardById(id)
    if nameCount[card.name] >= 2 then
      table.insertIfNeed(toRecast, id)
    end
    local len = utf8.len(Fk:translate(card.name)) or 0
    if len > maxLen then maxLen = len end
  end
  for _, id in ipairs(ids) do
    local card = Fk:getCardById(id)
    local len = utf8.len(Fk:translate(card.name)) or 0
    if len == maxLen then
      table.insertIfNeed(toRecast, id)
    end
  end
  if #toRecast > 0 then
    room:recastCard(toRecast, to, yuzhui.name)
  end
end

-- 移除：走霸权 GeneralRemoving，技能仍在身上，普通 effect 即可
yuzhui:addEffect(H.GeneralRemoving, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (player:isAlive() and target == player) then return false end
    local is_dep
    if type(data) == "table" then
      if data.isDeputy ~= nil then
        is_dep = data.isDeputy == true
      elseif data.isMain ~= nil then
        is_dep = not data.isMain
      end
    end
    if is_dep == nil then
      is_dep = U.getSkillPlace(player, yuzhui.name) == true
    end
    if not isYuzhuiGeneral(player, is_dep) then return false end
    return hasCardTarget(player.room)
  end,
  on_cost = lose_cost,
  on_use = lose_use,
})

-- 变更 / 易位：二者最终都走 room:changeHero → fk.BeforePropertyChange。
-- 易位在 changeHero 前会先 loseSkill，故此处必须用 global effect（不依赖技能是否仍在身上）。
-- 用 data 判断变更的是主将还是副将；性别/势力/身份变更不带武将字段，直接跳过。
yuzhui:addEffect(fk.BeforePropertyChange, {
  global = true,
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (player:isAlive() and target == player) then return false end
    local is_deputy
    if data.deputyGeneral ~= nil then
      is_deputy = true
    elseif data.general ~= nil then
      is_deputy = false
    else
      return false
    end
    -- 明置暗将也会走 changeHero（anjiang -> 原暗置武将），但实际武将牌并未更换，不触发
    local new_name = is_deputy and data.deputyGeneral or data.general
    if not new_name or new_name == "" then return false end
    if new_name == H.getActualGeneral(player, is_deputy) then return false end
    if not isYuzhuiGeneral(player, is_deputy) then return false end
    return hasCardTarget(player.room)
  end,
  on_cost = lose_cost,
  on_use = lose_use,
})

Fk:loadTranslationTable {
  ["fengsui_heg__yuzhui"] = "玙坠",
  [":fengsui_heg__yuzhui"] = "当你进入濒死状态时，你可以移除此武将牌，令一名角色重铸所有牌并获得" ..
    "<a href=':fengsui_heg__wangmeng'>惘梦</a>。当你即将<a href=':fengsui_heg__lose'>失去</a>此武将牌时，你可以令一名角色展示所有牌，" ..
    "其重铸其中所有有同名牌的牌和牌名字数最大的牌。",
  ["fengsui_heg__lose"] = "失去",
  [":fengsui_heg__lose"] = "包含变更、移除或与其他角色易位。",
  ["#fengsui_heg__yuzhui-choose"] = "玙坠：选择一名角色，令其重铸所有牌并获得“惘梦”",
  ["#fengsui_heg__yuzhui-show"] = "玙坠：选择一名角色展示其所有牌，重铸同名牌与牌名字数最大的牌",
}

return yuzhui
