-- 每回合限一次，当一名同势力角色的判定牌生效前，你可以用牌堆底的牌替换之，
-- 然后你获得牌堆底的牌并可以将一张牌置入牌堆底。
-- 上一版存档见 zhenchaoRemake3.lua。
local zhenchao = fk.CreateSkill { name = "fengsui_heg__zhenchao" }

local function available(self, player)
  return player:hasSkill(self.name) and
    player:usedSkillTimes(self.name, Player.HistoryTurn) == 0 and
    #player.room.draw_pile > 0
end

local function putBottom(self, player)
  local room = player.room
  if player.dead or player:isNude() then return end
  local cards = room:askToCards(player, {
    min_num = 1, max_num = 1, include_equip = true, cancelable = true,
    skill_name = self.name, prompt = "#fengsui_heg__zhenchao-bottom",
  })
  if #cards > 0 then
    room:moveCards {
      ids = cards, from = player, toArea = Card.DrawPile,
      drawPilePosition = -1, moveReason = fk.ReasonPut,
      skillName = self.name, moveVisible = true,
    }
  end
end

zhenchao:addEffect(fk.AskForRetrial, {
  can_trigger = function(self, _, target, player, data)
    return target and data and data.card and available(self, player) and
      target.kingdom == player.kingdom
  end,
  on_cost = function(self, _, _, player)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name, prompt = "#fengsui_heg__zhenchao",
    })
  end,
  on_use = function(self, _, _, player, data)
    local room = player.room
    local id = room.draw_pile[#room.draw_pile]
    if not id then return end
    -- exchange 为真时，被换下的原判定牌进入手牌；随后询问是否置牌入底。
    room:changeJudge {
      card = Fk:getCardById(id), player = player, data = data,
      skillName = self.name, exchange = true,
    }
    putBottom(self, player)
  end,
})

return zhenchao
