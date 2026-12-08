local H = require "packages.fengsui.hegemony_util"
local dugui = fk.CreateSkill { name = "fengsui_heg__dugui" }

local function actualGenerals(player)
  local ret = {}
  for _, name in ipairs({ H.getActualGeneral(player, false), H.getActualGeneral(player, true) }) do
    if name and name ~= "anjiang" and not name:startsWith("blank_") and Fk.generals[name] then
      table.insert(ret, Fk.generals[name])
    end
  end
  return ret
end

local function companionDraws(players)
  local matched = {}
  local generals = table.map(players, actualGenerals)
  for i, owner in ipairs(players) do
    local count = 0
    for _, mine in ipairs(generals[i]) do
      local paired = false
      for _, theirs in ipairs(generals) do
        for _, other in ipairs(theirs) do
          if mine:isCompanionWith(other) or other:isCompanionWith(mine) then
            paired = true
            break
          end
        end
        if paired then break end
      end
      if paired then count = count + 1 end
    end
    if count > 0 then table.insert(matched, { player = owner, count = count }) end
  end
  return matched
end

-- 目标角色主副将是否已构成珠联璧合：已构成则不再对其发动合璧。
local function hasCompanionPair(target)
  local gs = actualGenerals(target)
  for i = 1, #gs do
    for j = i + 1, #gs do
      if gs[i]:isCompanionWith(gs[j]) or gs[j]:isCompanionWith(gs[i]) then
        return true
      end
    end
  end
  return false
end

dugui:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, _, target, player)
    return target == player and player:hasSkill(self.name)
  end,
  on_cost = function(self, event, _, player)
    return player.room:askToSkillInvoke(player, { skill_name = self.name, prompt = "#fengsui_heg__dugui-invoke" })
  end,
  on_use = function(self, event, _, player)
    local room = player.room
    -- targets 用 room.players（含已阵亡角色）：亡者的武将牌仍可参与珠联璧合。
    local tos = room:askToChoosePlayers(player, {
      targets = room.players, min_num = 1, max_num = 2,
      skill_name = self.name, prompt = "#fengsui_heg__dugui-choose", cancelable = false,
    })
    if #tos == 0 then return end
    local paired = companionDraws(tos)
    -- 只有存活且真正摸到牌才算配对分支成立。若仅亡者自身主副将构成配对，
    -- 不应让空转吞掉下方的合璧分支，故按实际摸牌数判断是否结束。
    local drawn = 0
    if #paired > 0 then
      for _, item in ipairs(paired) do
        if item.player:isAlive() and item.count > 0 then
          item.player:drawCards(item.count, self.name)
          drawn = drawn + item.count
        end
      end
    end
    if drawn > 0 then return end
    -- 新版：不再二次选择。仅当所选角色中恰好一名存活的同势力角色，
    -- 且其主副将尚未构成珠联璧合时，直接令其选择是否合璧。
    local same_kingdom = table.filter(tos, function(p)
      return p:isAlive() and H.compareKingdomWith(player, p)
    end)
    if #same_kingdom == 1 and not hasCompanionPair(same_kingdom[1]) then
      H.askToHebiOrTransform(room, same_kingdom[1], self.name, true)
    end
  end,
})

Fk:loadTranslationTable {
  ["#fengsui_heg__dugui-invoke"] = "渡归：是否发动？",
  ["#fengsui_heg__dugui-choose"] = "渡归：选择至多两名角色（可选择已阵亡角色）",
  ["#fengsui_heg__dugui-hebi"] = "渡归：选择一名角色，令其选择是否合璧",
}
return dugui
