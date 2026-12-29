local H = require "packages.fengsui.hegemony_util"

local jietu = fk.CreateSkill{
  name = "fengsui_heg__jietu",
}

jietu:addEffect(fk.AfterCardsMove, {
  global = true,
  can_trigger = function(self, _, _, player, data)
    if not (player:hasSkill(jietu.name) and player:isAlive()) then return false end
    for _, move in ipairs(data) do
      if move.from and move.moveReason == fk.ReasonRecast and
          H.inFormationRelation(player, move.from) then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId)
          if card and card.type == Card.TypeEquip then return true end
        end
      end
    end
    return false
  end,
  on_use = function(self, _, _, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.from and move.from:isAlive() and move.moveReason == fk.ReasonRecast and
          H.inFormationRelation(player, move.from) then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId)
          if card and card.type == Card.TypeEquip then
            room:drawCards(move.from, 1, jietu.name)
            room:addPlayerMark(move.from, "@fengsui_heg__jietu", 1)
          end
        end
      end
    end
  end,
})

jietu:addEffect(fk.EventPhaseStart, {
  global = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:getMark("@fengsui_heg__jietu") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@fengsui_heg__jietu")
    room:setPlayerMark(player, "@fengsui_heg__jietu", 0)
    room:setPlayerMark(player, "@fengsui_heg__jietu-phase", n)
  end,
})

jietu:addEffect("targetmod", {
  global = true,
  residue_func = function(self, player, skill, scope)
    local total = player:getMark("@fengsui_heg__jietu-phase")
    if total > 0 and skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return total
    end
  end,
})
return jietu
