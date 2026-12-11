local H = require "packages.fengsui.hegemony_util"

local shenqing = fk.CreateSkill { name = "fengsui_heg__shenqing" }

-- X = 场上所有角色持有的珠联璧合标记总数，至少为 1；
-- 且至多为「同势力角色数」（与申情持有者同势力的存活角色数）。
local function companionMarkCount(room)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    n = n + (tonumber(p:getMark("@!!companion")) or 0)
  end
  return n
end

local function sameKingdomCount(room, player)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    if H.compareKingdomWith(p, player) then n = n + 1 end
  end
  return n
end

local function shenqingX(room, player)
  return math.min(math.max(companionMarkCount(room), 1), sameKingdomCount(room, player))
end

-- 桌面表定稿：同势力角色的出牌阶段开始时，你重铸 X 张牌，
-- 令其选择一项：1.摸 X 张牌；2.合璧。
shenqing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target:isAlive() and player:hasSkill(shenqing.name) and
      target.phase == Player.Play and H.compareKingdomWith(player, target)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = shenqingX(room, player)
    if #player:getCardIds("he") < x then return false end
    local cards = room:askToCards(player, {
      min_num = x,
      max_num = x,
      include_equip = true,
      skill_name = shenqing.name,
      prompt = "#fengsui_heg__shenqing-recast:::" .. x,
      cancelable = true,
    })
    if not cards or #cards == 0 then return false end
    local drawChoice = ("fengsui_heg__shenqing_draw:::%d"):format(x)
    local choices = { "fengsui_heg__shenqing_hebi", drawChoice }
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = shenqing.name,
      prompt = "#fengsui_heg__shenqing-choice:::" .. x,
      cancelable = false,
    })
    if not choice then return false end
    event:setCostData(self, { to = target, choice = choice, cards = cards, x = x })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local cost = event:getCostData(self)
    local to = cost.to
    if not to or not to:isAlive() then return end
    player.room:recastCard(cost.cards, player, shenqing.name)
    if cost.choice == "fengsui_heg__shenqing_hebi" then
      H.askToHebiOrTransform(player.room, to, shenqing.name, true)
    else
      to:drawCards(cost.x, shenqing.name)
    end
  end,
})

return shenqing
