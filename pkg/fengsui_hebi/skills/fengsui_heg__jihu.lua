-- 石崇·击瑚
-- 每轮各限一次，当你受到或造成伤害后，你可以重铸至少一张类别不同的牌并令一名角色选择一项：
-- 1. 重铸至少X+1张类别不同的牌（X为上一名角色以此法重铸的牌数）；
-- 2. 受到来自你的一点伤害。
-- 若其选择1且重铸牌数小于3，其令一名其他角色重复此选择。
local jihu = fk.CreateSkill {
  name = "fengsui_heg__jihu",
}

local out_mark = "fengsui_heg__jihu_out-round"
local in_mark = "fengsui_heg__jihu_in-round"

-- 手牌与装备区中的类别数（基本/锦囊/装备，最多 3 类）
local function categoryCount(player)
  local seen, n = {}, 0
  for _, id in ipairs(player:getCardIds("he")) do
    local t = Fk:getCardById(id).type
    if not seen[t] then
      seen[t] = true
      n = n + 1
    end
  end
  return n
end

-- 所选的牌是否类别各不相同（每个类别至多一张）
local function isDistinctCategory(ids)
  local seen = {}
  for _, id in ipairs(ids) do
    local t = Fk:getCardById(id).type
    if seen[t] then return false end
    seen[t] = true
  end
  return true
end

-- 用带互斥过滤的选牌界面，令 chooser 从手牌与装备区中选至少 min_num 张、至多 max_num 张类别互斥的牌
-- 同一类别选中一张后其余同类牌自动不可选；返回所选牌 id 表或 nil
local function askDistinctCards(room, chooser, min_num, max_num, prompt, skill_name, cancelable)
  local cards = chooser:getCardIds("he")
  local cats = categoryCount(chooser)
  if cats < min_num or #cards < min_num then return nil end
  max_num = math.min(max_num or cats, cats, #cards)
  if max_num < min_num then return nil end
  room:setPlayerMark(chooser, "@@fengsui_heg__jihu_pick_min", min_num)
  room:setPlayerMark(chooser, "@@fengsui_heg__jihu_pick_max", max_num)
  local ok, ret = room:askToUseActiveSkill(chooser, {
    skill_name = "fengsui_heg__jihu_pick",
    prompt = prompt,
    cancelable = cancelable,
    extra_data = { skillName = skill_name },
  })
  room:setPlayerMark(chooser, "@@fengsui_heg__jihu_pick_min", 0)
  room:setPlayerMark(chooser, "@@fengsui_heg__jihu_pick_max", 0)
  if not ok or not ret or not ret.cards then return nil end
  local ids = ret.cards
  if #ids < min_num or not isDistinctCategory(ids) then return nil end
  return ids
end

-- 链式选择：令 chooser 在"重铸至少 need 张"与"受 source 1 点伤害"间选择
local function chainChoice(room, chooser, source, need, skill_name, depth)
  if not chooser or not chooser:isAlive() then return end
  if depth > 20 then return end -- 防御性上限

  local cats = categoryCount(chooser)
  local choices = {}
  if cats >= need then
    table.insert(choices, "fengsui_heg__jihu_recast")
  end
  table.insert(choices, "fengsui_heg__jihu_damage")
  local choice = room:askToChoice(chooser, {
    choices = choices,
    skill_name = skill_name,
    prompt = "#fengsui_heg__jihu-choice:::" .. need .. ":" .. source.id,
  })

  if choice == "fengsui_heg__jihu_recast" then
    local ids = askDistinctCards(room, chooser, need, cats,
      "#fengsui_heg__jihu-recast:::" .. need, skill_name, false)
    if not ids then return end
    room:recastCard(ids, chooser, skill_name)
    local count = #ids
    if count < 3 then
      local others = table.filter(room.alive_players, function(p)
        return p ~= chooser and p:isAlive()
      end)
      if #others > 0 then
        local nxt = room:askToChoosePlayers(chooser, {
          targets = others,
          min_num = 1,
          max_num = 1,
          skill_name = skill_name,
          prompt = "#fengsui_heg__jihu-next",
          cancelable = true,
        })
        if #nxt > 0 then
          chainChoice(room, nxt[1], source, count + 1, skill_name, depth + 1)
        end
      end
    end
  else
    room:damage{
      from = source,
      to = chooser,
      damage = 1,
      skillName = skill_name,
    }
  end
end

local function doJihu(self, event, target, player, data, mark_name)
  local room = player.room
  -- 发起者先重铸至少一张类别不同的牌
  local cats = categoryCount(player)
  if cats == 0 then return end
  local ids = askDistinctCards(room, player, 1, cats,
    "#fengsui_heg__jihu-first", self.name, true)
  if not ids then return end
  room:addPlayerMark(player, mark_name, 1)
  room:recastCard(ids, player, self.name)
  local x = #ids

  local others = table.filter(room.alive_players, function(p)
    return p ~= player and p:isAlive()
  end)
  if #others == 0 then return end
  local tos = room:askToChoosePlayers(player, {
    targets = others,
    min_num = 1,
    max_num = 1,
    skill_name = self.name,
    prompt = "#fengsui_heg__jihu-choose",
    cancelable = true,
  })
  if #tos > 0 then
    chainChoice(room, tos[1], player, x + 1, self.name, 1)
  end
end

jihu:addEffect(fk.Damaged, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jihu.name) and
      player:getMark(in_mark) == 0 and player:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    doJihu(self, event, target, player, data, in_mark)
  end,
})

jihu:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jihu.name) and
      player:getMark(out_mark) == 0 and player:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    doJihu(self, event, target, player, data, out_mark)
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__jihu"] = "击瑚",
  [":fengsui_heg__jihu"] = "每轮各限一次，当你受到或造成伤害后，你可以重铸至少一张类别不同的牌并令一名角色选择一项：1.重铸至少X+1张类别不同的牌（X为上一名角色以此法重铸的牌数）；2.受到来自你的一点伤害。若其选择1且重铸牌数小于3，其令一名其他角色重复此选择。",
  ["#fengsui_heg__jihu-first"] = "击瑚：重铸至少一张类别不同的牌",
  ["#fengsui_heg__jihu-choose"] = "击瑚：选择一名角色做出选择",
  ["#fengsui_heg__jihu-choice"] = "击瑚：选择重铸至少 %arg 张类别不同的牌，或受到伤害",
  ["#fengsui_heg__jihu-recast"] = "击瑚：重铸至少 %arg 张类别不同的牌",
  ["#fengsui_heg__jihu-next"] = "击瑚：选择一名其他角色重复此选择",
  ["fengsui_heg__jihu_recast"] = "重铸类别不同的牌",
  ["fengsui_heg__jihu_damage"] = "受到伤害",
  ["@fengsui_heg__jihu_out-round"] = "击瑚（造成）",
  ["@fengsui_heg__jihu_in-round"] = "击瑚（受到）",
}

return jihu
