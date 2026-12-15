local qushi = fk.CreateSkill {
  name = "fengsui_heg__qushi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["fengsui_heg__qushi"] = "趋势",
  [":fengsui_heg__qushi"] = "锁定技，当你的牌每回合首次进入弃牌堆后，若此时为你的：回合内，你摸一张牌；回合外，你可以将之交给一名其他角色。",
  ["#fengsui_heg__qushi-give"] = "趋势：是否将进入弃牌堆的牌交给一名其他角色？",
  ["$fengsui_heg__qushi1"] = "将军天人之姿，可令四海归心。",
  ["$fengsui_heg__qushi2"] = "小小锦上之花，难表一腔敬意。",
}

-- 记录本次进入弃牌堆的牌（取最后一张），供回合外交给他人使用
local function enteredDiscardIds(data, player)
  local ids = {}
  for _, move in ipairs(data) do
    if move.from == player and move.toArea == Card.DiscardPile then
      for _, info in ipairs(move.moveInfo) do
        table.insertIfNeed(ids, info.cardId)
      end
    end
  end
  return ids
end

qushi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(qushi.name) then return false end
    -- 每回合首次：用 -turn 标记限制
    if player:getMark("fengsui_heg__qushi-turn") > 0 then return false end
    return #enteredDiscardIds(data, player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "fengsui_heg__qushi-turn", 1)
    if room.current == player then
      player:drawCards(1, qushi.name)
      return
    end
    local ids = enteredDiscardIds(data, player)
    if #ids == 0 then return end
    local id = ids[#ids]
    if room:getCardArea(id) ~= Card.DiscardPile then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = others, min_num = 1, max_num = 1, cancelable = true,
      skill_name = qushi.name, prompt = "#fengsui_heg__qushi-give",
    })
    if #tos > 0 then
      room:obtainCard(tos[1], id, true, fk.ReasonGive, player, qushi.name)
    end
  end,
})

return qushi
