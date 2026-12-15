local H = require "packages.fengsui.hegemony_util"

local gaofan = fk.CreateSkill{
  name = "fengsui_heg__gaofan",
  attached_skill_name = "fengsui_heg__gaofan_response&",
}

-- 把当前要响应的牌型固化成具体牌名。核心在客户端点击之后、服务端校验之前
-- 会清空 Fk.currentResponsePattern 并移除临时技能，因此必须在挂载阶段就把牌名
-- 存进 mark，供服务端 view_as 重新生成转化牌时使用。
local function responseNameByPattern(pattern)
  if not pattern then return end
  local exp = Exppattern:Parse(pattern)
  return table.find(Fk:getAllCardNames("bt"), function(name)
    return exp:match(Fk:cloneCard(name))
  end)
end

-- 新版不再要求副将易位，只需双方同势力即可把响应技能挂给响应方。
local function findOwner(room, responder, source)
  if not responder or not source or responder == source or not responder:isAlive() or not source:isAlive() then
    return
  end
  return table.find(room.alive_players, function(owner)
    local counterpart = owner == responder and source or responder
    return owner:hasSkill(gaofan.name) and
      (owner == responder or owner == source) and
      H.compareKingdomWith(owner, counterpart)
  end)
end

local function attachToResponder(room, responder, source, pattern)
  local owner = findOwner(room, responder, source)
  if not owner then return end
  room:setPlayerMark(responder, "fengsui_heg__gaofan_owner", owner.id)
  room:setPlayerMark(responder, "fengsui_heg__gaofan_source", source.id)
  room:setPlayerMark(responder, "fengsui_heg__gaofan_counterpart", owner == responder and source.id or responder.id)
  room:setPlayerMark(responder, "fengsui_heg__gaofan_responsename", responseNameByPattern(pattern) or "")
  if not responder:hasSkill(gaofan.attached_skill_name) then
    room:handleAddLoseSkills(responder, gaofan.attached_skill_name, nil, false, true)
  end
end

gaofan:addEffect(fk.HandleAskForPlayCard, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    if data.afterRequest or not data.eventData or not data.eventData.from then return false end
    local source = data.eventData.from
    if data.user then return findOwner(player.room, data.user, source) ~= nil end
    return table.find(player.room.alive_players, function(responder)
      return findOwner(player.room, responder, source) ~= nil
    end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local source = data.eventData.from
    if data.user then
      attachToResponder(room, data.user, source, data.pattern)
    else
      for _, responder in ipairs(room.alive_players) do
        attachToResponder(room, responder, source, data.pattern)
      end
    end
  end,
})

-- 请求结束后只移除临时技能。owner/source/counterpart/responsename 这些 mark
-- 必须保留到服务端 handleUseCardReply 里的 view_as 执行完毕，否则 view_as
-- 取不到牌名与伤害来源，表现为点了告返却没有任何效果。
-- 这些 mark 会在下一次挂载时被重新覆盖，留在此处不会累积。
gaofan:addEffect(fk.HandleAskForPlayCard, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return data.afterRequest and table.find(player.room.alive_players, function(p)
      return p:hasSkill(gaofan.attached_skill_name)
    end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, responder in ipairs(room.alive_players) do
      if responder:hasSkill(gaofan.attached_skill_name) then
        room:handleAddLoseSkills(responder, "-" .. gaofan.attached_skill_name, nil, false, true)
      end
    end
  end,
})

return gaofan
