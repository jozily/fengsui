local H = require "packages.fengsui.hegemony_util"

local jietu = fk.CreateSkill{
  name = "fengsui_heg__jietuRemake2",
}
jietu:addEffect("active", {
  anim_type = "support",
  prompt = "#fengsui_heg__jietuRemake2-active",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(jietu.name, Player.HistoryPhase) == 0 and
      H.inFormationRelation(player, player)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local formation = table.simpleClone(H.getFormationRelation(player))
    table.insert(formation, player)
    room:sortByAction(formation)

    for _, p in ipairs(formation) do
       if not p:isNude() and p:isAlive() then
          local cid = room:askToChooseCard(p, {
             target = p,
             flag = "he",
             skill_name = jietu.name,
             prompt = "#fengsui_heg__jietuRemake2-recast",
          })
          if cid then
             local cobj = Fk:getCardById(cid)
             local isEquip = cobj.type == Card.TypeEquip
             room:recastCard(cid, p, jietu.name)
             if isEquip and p:isAlive() then
                p:drawCards(1, jietu.name)
                room:addPlayerMark(p, "@fengsui_heg__jietuRemake2", 1)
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
      player:getMark("@fengsui_heg__jietuRemake2") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@fengsui_heg__jietuRemake2")
    room:setPlayerMark(player, "@fengsui_heg__jietuRemake2", 0)
    room:setPlayerMark(player, "@fengsui_heg__jietuRemake2-phase", n)
  end,
})

jietu:addEffect("targetmod", {
  global = true,
  residue_func = function(self, player, skill, scope)
    local total = player:getMark("@fengsui_heg__jietuRemake2-phase")
    if total > 0 and skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return total
    end
  end,
})
return jietu
