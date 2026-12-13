-- 玄刻：每回合限一次，当你成为其他角色使用牌的目标后，若你与其均有手牌，
-- 你可令你与其同时展示一张手牌，其中点数较小方横置。
local xuanke = fk.CreateSkill {
  name = "fengsui_heg__xuanke",
}

xuanke:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    local from = data.from
    return target == player
      and player:hasSkill(self.name)
      and from ~= nil and from ~= player
      and player:usedSkillTimes(self.name, Player.HistoryTurn) == 0
      and not player:isKongcheng()
      and not from:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name,
      prompt = "#fengsui_heg__xuanke-invoke::" .. data.from.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    -- 双方各秘密选一张手牌，随后同时展示
    local myCards = room:askToChooseCards(player, {
      target = player,
      skill_name = self.name,
      flag = "h",
      min = 1,
      max = 1,
      prompt = "#fengsui_heg__xuanke-show",
    })
    local hisCards = {}
    if from:isAlive() and not from:isKongcheng() then
      hisCards = room:askToChooseCards(from, {
        target = from,
        skill_name = self.name,
        flag = "h",
        min = 1,
        max = 1,
        prompt = "#fengsui_heg__xuanke-show",
      })
    end
    if #myCards == 0 or #hisCards == 0 then return end
    local myId, hisId = myCards[1], hisCards[1]
    room:showCards({ myId, hisId }, player)
    if player.dead or from.dead then return end
    local myNum = Fk:getCardById(myId).number
    local hisNum = Fk:getCardById(hisId).number
    if myNum < hisNum then
      player:setChainState(true)
    elseif hisNum < myNum then
      from:setChainState(true)
    end
  end,
})

return xuanke
