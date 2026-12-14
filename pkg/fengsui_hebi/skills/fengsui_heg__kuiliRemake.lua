-- 【睽离】旧版存档技能，不挂载任何武将，只留作版本回溯。
-- 对应旧描述：锁定技，当因“迢目”获得过牌的其他角色死亡后，若此武将牌为副将，
-- 你变更之，否则你移除之。
local H = require "packages.fengsui.hegemony_util"

local kuili = fk.CreateSkill {
  name = "fengsui_heg__kuiliRemake",
  tags = { Skill.Compulsory },
}

kuili:addEffect(fk.Death, {
  can_trigger = function(self, _, target, player)
    local mark = target and target:getMark("@fengsui_heg__tiaomuRemake")
    return target and target ~= player and mark ~= nil and mark ~= 0 and
      player:hasSkill(kuili.name, true)
  end,
  on_use = function(self, _, target, player)
    local room = player.room
    local place = H.inGeneralSkills(player, kuili.name)
    if not place then return end
    if place == "d" then
      H.transformGeneral(room, player, false, false, 1, kuili.name)
    else
      H.removeGeneral(player, false, kuili.name)
    end
  end,
})

return kuili
