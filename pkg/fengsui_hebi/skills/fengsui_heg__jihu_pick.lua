-- 石崇·击瑚 专用选牌子技能：手牌+装备区，按类别互斥（每类最多选一张）
-- 由 jihu.lua 通过 askToUseActiveSkill 调用，动态上下限通过 @@ 标记同步给客户端
local jihuPick = fk.CreateSkill {
  name = "fengsui_heg__jihu_pick",
}

local pick_min = "@@fengsui_heg__jihu_pick_min"
local pick_max = "@@fengsui_heg__jihu_pick_max"

jihuPick:addEffect("active", {
  card_filter = function(self, player, to_select, selected)
    if not table.contains(player:getCardIds("he"), to_select) then return false end
    local maxn = player:getMark(pick_max)
    if maxn > 0 and #selected >= maxn then return false end
    local t = Fk:getCardById(to_select).type
    for _, id in ipairs(selected) do
      if Fk:getCardById(id).type == t then return false end
    end
    return true
  end,
  min_card_num = function(self, player)
    local minn = player:getMark(pick_min)
    return minn > 0 and minn or 1
  end,
  max_card_num = function(self, player)
    local maxn = player:getMark(pick_max)
    return maxn > 0 and maxn or 999
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__jihu_pick"] = "击瑚",
}

return jihuPick
