local H = require "packages.fengsui.hegemony_util"
local buge = fk.CreateSkill { name = "fengsui_heg__buge" }
local marks = {"yinyangfish", "vanguard", "companion", "wild", "fengsui_heg_ascend", "fengsui_heg__descend", "fengsui_heg__fan"}

local function availableMarks(player)
  local ret = {}
  for _, mark in ipairs(marks) do
    if player:getMark("@!!" .. mark) > 0 then table.insert(ret, mark) end
  end
  return ret
end

buge:addEffect(fk.Damage, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    return player:hasSkill(self.name) and data and data.from and data.to and
      (player == data.from or player == data.to) and player:isAlive()
  end,
  on_cost = function(self, _, _, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name,
      prompt = "#fengsui_heg__buge-invoke",
    })
  end,
  on_use = function(self, _, _, player, data)
    local room = player.room
    local victim, source = data.to, data.from
    if not victim or victim.dead or not source or source.dead then return end
    local list = availableMarks(source)
    if #list == 0 then
      room:drawCards(victim, 1, self.name)
      return
    end
    local choices = {}
    for _, mark in ipairs(list) do
      table.insert(choices, "@!!" .. mark)
    end
    local picked = room:askToChoice(victim, {
      choices = choices,
      skill_name = self.name,
      prompt = "#fengsui_heg__buge-choose",
    })
    local mark = picked:sub(4)
    H.removeHegMark(room, source, mark, 1)
    H.addHegMark(room, victim, mark)
  end,
})

Fk:loadTranslationTable {
  ["#fengsui_heg__buge-invoke"] = "不隔：是否令受伤角色选择并获得伤害来源的一枚标记？",
  ["#fengsui_heg__buge-choose"] = "不隔：选择一枚标记获得",
}
return buge
