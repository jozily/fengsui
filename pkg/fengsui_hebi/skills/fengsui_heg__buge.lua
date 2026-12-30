local H = require "packages.fengsui.hegemony_util"
local buge = fk.CreateSkill { name = "fengsui_heg__buge" }
local marks = {"yinyangfish", "vanguard", "companion", "wild", "fengsui_heg_ascend", "fengsui_heg__descend", "fengsui_heg__fan"}

local function availableMarks(player)
  if not player then return {} end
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
      (player == data.from or player == data.to) and
      player:isAlive() and data.to:isAlive() and data.from:isAlive()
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
    local sourceMarks = availableMarks(source)
    local choices = { "fengsui_heg__buge_draw" }
    if #sourceMarks > 0 then table.insert(choices, "fengsui_heg__buge_mark") end
    local choice = room:askToChoice(victim, {
      choices = choices,
      skill_name = self.name,
      prompt = "#fengsui_heg__buge-choice",
    })
    if choice == "fengsui_heg__buge_mark" then
      local markChoices = {}
      for _, mark in ipairs(sourceMarks) do
        table.insert(markChoices, "@!!" .. mark)
      end
      local picked = room:askToChoice(victim, {
        choices = markChoices,
        skill_name = self.name,
        prompt = "#fengsui_heg__buge-choose",
      })
      H.addHegMark(room, victim, picked:sub(4))
    else
      room:drawCards(victim, math.max(1, #availableMarks(victim)), self.name)
    end
  end,
})

Fk:loadTranslationTable {
  ["#fengsui_heg__buge-invoke"] = "不隔：是否令受伤角色选择一项？",
  ["#fengsui_heg__buge-choice"] = "不隔：请选择一项",
  ["#fengsui_heg__buge-choose"] = "不隔：选择一枚标记获得",
  ["fengsui_heg__buge_draw"] = "摸X张牌（X为其拥有的标记种类且至少为1）",
  ["fengsui_heg__buge_mark"] = "获得任意一枚伤害来源拥有的相同标记",
}
return buge
