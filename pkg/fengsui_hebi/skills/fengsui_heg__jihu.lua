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

-- 从 player 手里挑出"类别各不相同"的一组牌的候选 id（每个类别至多取一张）
-- 返回按类别去重后的可选牌 id 表：{ basic = id, trick = id, equip = id }
local function categoryRepresentatives(player)
  local reps = {}
  for _, id in ipairs(player:getCardIds("h")) do
    local card = Fk:getCardById(id)
    if reps[card.type] == nil then
      reps[card.type] = id
    end
  end
  local ids = {}
  for _, id in pairs(reps) do
    table.insert(ids, id)
  end
  return ids
end

-- 递归询问一名角色重铸至少 min_num 张类别不同的牌
-- 返回实际重铸的牌数；不可行返回 nil
local function askRecastDifferent(room, chooser, min_num, source, prompt, skill_name)
  local reps = categoryRepresentatives(chooser)
  if #reps < min_num then return nil end
  local ids = room:askToChooseCards(chooser, {
    target = chooser,
    flag = { card_data = { { "$Hand", reps } } },
    min = min_num,
    max = #reps,
    skill_name = skill_name,
    prompt = prompt,
    cancelable = false,
  })
  if #ids < min_num then return nil end
  room:recastCard(ids, chooser, skill_name)
  return #ids
end

-- 链式选择：令 chooser 在"重铸至少 need 张"与"受 source 1 点伤害"间选择
local function chainChoice(room, chooser, source, need, skill_name, depth)
  if not chooser or not chooser:isAlive() then return end
  if depth > 20 then return end -- 防御性上限

  local reps = categoryRepresentatives(chooser)
  local choices = {}
  if #reps >= need then
    table.insert(choices, "fengsui_heg__jihu_recast")
  end
  table.insert(choices, "fengsui_heg__jihu_damage")
  local choice = room:askToChoice(chooser, {
    choices = choices,
    skill_name = skill_name,
    prompt = "#fengsui_heg__jihu-choice:::" .. need .. ":" .. source.id,
  })

  if choice == "fengsui_heg__jihu_recast" then
    local reps2 = categoryRepresentatives(chooser)
    local ids = room:askToChooseCards(chooser, {
      target = chooser,
      flag = { card_data = { { "$Hand", reps2 } } },
      min = need,
      max = #reps2,
      skill_name = skill_name,
      prompt = "#fengsui_heg__jihu-recast:::" .. need,
      cancelable = false,
    })
    if #ids < need then return end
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
  room:addPlayerMark(player, mark_name, 1)
  -- 发起者先重铸至少一张类别不同的牌
  local reps = categoryRepresentatives(player)
  if #reps == 0 then return end
  local ids = room:askToChooseCards(player, {
    target = player,
    flag = { card_data = { { "$Hand", reps } } },
    min = 1,
    max = #reps,
    skill_name = self.name,
    prompt = "#fengsui_heg__jihu-first",
    cancelable = true,
  })
  if #ids == 0 then return end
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
