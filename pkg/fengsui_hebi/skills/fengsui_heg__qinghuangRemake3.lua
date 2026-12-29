local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local qinghuang = fk.CreateSkill { name = "fengsui_heg__qinghuangRemake3" }

local last_mark = "fengsui_heg__qinghuangRemake3-last"

-- 副将可能是士兵牌（blank_*），H.hasGeneral 会把士兵排除；易位只看副将位
-- 是否有武将牌，因此这里按槽位判断，暗置时读 __heg_deputy。
local function hasDeputySlot(p)
  local name = p.deputyGeneral
  if not name or name == "" then return false end
  if name == "anjiang" then return p:getMark("__heg_deputy") ~= 0 end
  return Fk.generals[name] ~= nil
end

local function validUse(target, player, data)
  -- global 触发技不校验技能归属；武将牌暗置后技能已移除，仍会弹询问框
  if not player:hasSkill(qinghuang.name) then return false end
  return U.hasGeneralName(player, "fengsui_heg__songyi") and target and target ~= player
    and target.phase == Player.Play and H.compareKingdomWith(player, target)
    and player.room.current == target and data and data.card
end

-- 每张牌结算后都记录颜色与类别，供下一张牌比较。
-- late_refresh 让记录在询问之后执行，不覆盖 can_trigger 读取的「上一张牌」。
qinghuang:addEffect(fk.CardUseFinished, {
  global = true,
  late_refresh = true,
  can_refresh = function(self, _, target, player, data)
    return validUse(target, player, data)
  end,
  on_refresh = function(self, _, target, player, data)
    local key = (data.card.color or 0) * 100 + (data.card.type or 0)
    player.room:setPlayerMark(target, last_mark, key)
  end,
})

-- 只有当前牌与上一张牌颜色相同且类别不同时才询问，避免无效弹窗。
qinghuang:addEffect(fk.CardUseFinished, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    if not validUse(target, player, data) then return false end
    if not hasDeputySlot(player) or not hasDeputySlot(target) then return false end
    local previous = target:getMark(last_mark)
    local color = data.card.color or 0
    local card_type = data.card.type or 0
    return previous ~= 0 and math.floor(previous / 100) == color
      and previous % 100 ~= card_type
  end,
  on_use = function(self, _, target, player)
    local room = player.room
    if not room:askToSkillInvoke(player, {
      skill_name = self.name, prompt = "#fengsui_heg__qinghuangRemake3-swap::" .. target.id,
    }) then return end
    -- 副将易位，不是主将
    H.swapDeputy(room, player, target)
    room:setPlayerMark(player, "fengsui_heg__pinliuRemake2_pending", target.id)
    room:setPlayerMark(target, "fengsui_heg__pinliuRemake2_pending", player.id)
    room:drawCards(player, 1, self.name)
    room:drawCards(target, 1, self.name)
  end,
})

qinghuang:addEffect(fk.TurnStart, {
  global = true,
  can_refresh = function(self, _, target)
    return target and target:getMark(last_mark) ~= 0
  end,
  on_refresh = function(self, _, target)
    target.room:setPlayerMark(target, last_mark, 0)
  end,
})

return qinghuang
