local H = require "packages.fengsui.hegemony_util"
local kangying = fk.CreateSkill { name = "fengsui_heg__kangying" }
local damageMark = "fengsui_heg__kangying_damage-turn"
local damageVisible = "@fengsui_heg__kangying_damage-turn"

kangying:addEffect(fk.DamageCaused, {
  anim_type = "support",
  can_trigger = function(self, _, target, player)
    return target == player and player:isAlive() and
      table.find(player.room.alive_players, function(p) return not p:isNude() end) ~= nil
  end,
  on_cost = function(self, event, _, player)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players, min_num = 1, max_num = 1, cancelable = true,
      skill_name = kangying.name, prompt = "#fengsui_heg__kangying-choose",
    })
    if #tos == 0 then return false end
    local to = tos[1]
    local cid = room:askToChooseCard(to, {
      target = to, flag = "he", skill_name = kangying.name,
      prompt = "#fengsui_heg__kangying-recast",
    })
    if not cid then return false end
    event:setCostData(self, { to = to, card = cid })
    return true
  end,
  on_use = function(self, event, _, player)
    local room = player.room
    local cost = event:getCostData(self)
    local to, cid = cost.to, cost.card
    if not to or not to:isAlive() or room:getCardArea(cid) == Card.Unknown then return end
    room:recastCard(cid, to, kangying.name)
    if to:isAlive() and to ~= player and H.compareKingdomWith(to, player) and
        player.deputyGeneral ~= "anjiang" and to.deputyGeneral ~= "anjiang" then
      if room:askToSkillInvoke(to, {
        skill_name = kangying.name,
        prompt = "#fengsui_heg__kangying-invoke::" .. player.id,
      }) then
        H.swapDeputy(room, to, player)
        room:setPlayerMark(to, damageMark, 1)
        room:setPlayerMark(to, damageVisible, "亢膺 加伤")
      end
    end
  end,
})

kangying:addEffect(fk.DamageCaused, {
  global = true,
  can_trigger = function(self, _, target, player)
    return target == player and player:isAlive() and player:getMark(damageMark) > 0
  end,
  on_use = function(self, _, _, player, data)
    data:changeDamage(1)
    player.room:setPlayerMark(player, damageMark, 0)
    player.room:setPlayerMark(player, damageVisible, 0)
  end,
})

Fk:loadTranslationTable {
  ["#fengsui_heg__kangying-choose"] = "亢膺：选择一名角色重铸一张牌",
  ["#fengsui_heg__kangying-recast"] = "亢膺：选择一张牌重铸",
  ["#fengsui_heg__kangying-invoke"] = "亢膺：是否与 %src 副将易位，并获得本轮下次造成的伤害+1？",
  ["@fengsui_heg__kangying_damage-turn"] = "亢膺 加伤",
}
return kangying
