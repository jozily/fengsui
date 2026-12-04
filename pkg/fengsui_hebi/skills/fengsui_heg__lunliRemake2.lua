local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local lunli = fk.CreateSkill { name = "fengsui_heg__lunliRemake2" }

-- -turn 后缀由引擎在每个回合结束时清除，对应「每回合限一次」。
local used_mark = "fengsui_heg__lunliRemake2_used-turn"

lunli:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, _, _, player, data)
    return player:isAlive() and player:hasSkill(self.name) and
      player:getMark(used_mark) == 0 and player.phase ~= Player.Draw and
      table.find(data or {}, function(move)
        -- “获得牌”限定为实际进入手牌区；进入装备区、判定区或其他区域
        -- 的移动不再触发沦离。
        return move.to == player and move.toArea == Card.PlayerHand and
          move.moveInfo and #move.moveInfo > 0
      end) ~= nil
  end,
  on_cost = function(self, event, _, player)
    local room = player.room
    -- 沦离可移动你与目标「同一区域内」的一张牌：只要该区域在你或目标
    -- 任一方有牌即可，对方该区域全空时依然可以选为目标。
    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and
        (#player:getCardIds("ej") > 0 or #p:getCardIds("ej") > 0)
    end)
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      targets = targets, min_num = 1, max_num = 1, cancelable = true,
      skill_name = self.name, prompt = "#fengsui_heg__lunliRemake2-choose",
    })
    if #tos > 0 then
      event:setCostData(self, { to = tos[1] })
      return true
    end
  end,
  on_use = function(self, event, _, player)
    local room = player.room
    room:setPlayerMark(player, used_mark, 1)
    local to = event:getCostData(self).to
    if not to:isAlive() then return end
    local moved = room:askToMoveCardInBoard(player, {
      target_one = player,
      target_two = to,
      skill_name = self.name,
    })
    if not moved or not moved.card then return end
    local receiver = moved.to
    if not receiver or not receiver:isAlive() then return end
    local choices = { "fengsui_heg__lunliRemake2_damage" }
    if H.allGeneralsRevealed(receiver) then
      table.insert(choices, "fengsui_heg__lunliRemake2_hide")
    end
    local choice = room:askToChoice(receiver, {
      choices = choices, skill_name = self.name, prompt = "#fengsui_heg__lunliRemake2-choice",
    })
    if choice == "fengsui_heg__lunliRemake2_damage" then
      local current = room.current
      if current and current:isAlive() then
        room:damage { from = current, to = receiver, damage = 1, skillName = self.name }
      end
    else
      local place = room:askToChoice(receiver, {
        choices = { "fengsui_heg__lunliRemake2_main", "fengsui_heg__lunliRemake2_deputy" },
        skill_name = self.name, prompt = "#fengsui_heg__lunliRemake2-place",
      })
      local hidden = place == "fengsui_heg__lunliRemake2_deputy"
      receiver:hideGeneral(hidden)
      U.prohibitReveal(receiver, hidden, self.name, "turn")
    end
  end,
})

return lunli
