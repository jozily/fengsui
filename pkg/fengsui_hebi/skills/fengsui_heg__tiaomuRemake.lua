-- 【迢目】旧版存档技能，不挂载任何武将，只留作版本回溯。
-- 对应旧描述：锁定技，当你成为一张非装备牌的目标后，若使用者与此武将牌对应位置的
-- 武将牌已明置、勾玉相同且你的武将牌均明置，你暗置另一张武将牌取消此目标，然后
-- 使用者摸一张牌。
local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_liwu.util"
local tiaomu = fk.CreateSkill {
  name = "fengsui_heg__tiaomuRemake",
  tags = { Skill.Compulsory },
}
local target_mark = "@fengsui_heg__tiaomuRemake"

tiaomu:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, _, target, player, data)
    return player:isAlive() and target == player and player:hasShownSkill(tiaomu.name) and data.use and data.from and
      data.use.card and data.use.card.type ~= Card.TypeEquip and
      H.allGeneralsRevealed(player) and
      player.maxHp == data.from.maxHp and
      ((U.getSkillPlace(player, tiaomu.name) and data.from.deputyGeneral ~= "anjiang") or
        (not U.getSkillPlace(player, tiaomu.name) and data.from.general ~= "anjiang")) and
      not data.from:inMyAttackRange(player)
  end,
  on_use = function(self, _, target, player, data)
    local room = player.room
    local place = U.getSkillPlace(player, tiaomu.name)
    if place == nil then return end
    player:hideGeneral(not place)
    room:drawCards(data.from, 1, tiaomu.name)
    data:setNullified(player)
    room:setPlayerMark(data.from, target_mark, "")
  end,
})

local function clearAllTiaomuMarks(room)
  for _, p in ipairs(room.alive_players) do
    if p:getMark(target_mark) ~= 0 then
      room:setPlayerMark(p, target_mark, 0)
    end
  end
end

tiaomu:addEffect(fk.Death, {
  global = true,
  can_trigger = function(self, _, target, player)
    return target == player and player:hasSkill(tiaomu.name, true, true)
  end,
  on_use = function(self, _, target, player)
    clearAllTiaomuMarks(player.room)
  end,
})

tiaomu:addEffect(H.GeneralRemoved, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    return target == player and data and
      (data.origName == "fengsui_heg__zhupeilan" or
        (data.origName and Fk.generals[data.origName] and
          table.contains(Fk.generals[data.origName]:getSkillNameList(true), tiaomu.name)))
  end,
  on_use = function(self, _, target, player)
    clearAllTiaomuMarks(player.room)
  end,
})

return tiaomu
