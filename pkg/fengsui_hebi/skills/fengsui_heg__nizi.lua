local H = require "packages.fengsui.hegemony_util"
local nizi = fk.CreateSkill { name = "fengsui_heg__nizi" }
local marks = {"yinyangfish", "vanguard", "companion", "wild", "fengsui_heg_ascend", "fengsui_heg__descend", "fengsui_heg__fan"}

nizi:addEffect(H.HegMarkChanged, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    if not (target and target ~= player and data and data.action == "use" and
      player:hasSkill(self.name) and table.contains(marks, data.markName)) then
      return false
    end
    local mark = data.markName
    return player:getMark("@!!" .. mark) > 0 or
      player:getMark("fengsui_heg__nizi_got-" .. mark) == 0
  end,
  on_cost = function(self, _, _, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name,
      prompt = "#fengsui_heg__nizi-invoke::" .. data.markName,
    })
  end,
  on_use = function(self, _, _, player, data)
    local room = player.room
    local mark = data.markName
    if player:getMark("@!!" .. mark) > 0 then
      room:drawCards(player, 2, self.name)
    elseif player:getMark("fengsui_heg__nizi_got-" .. mark) == 0 then
      room:setPlayerMark(player, "fengsui_heg__nizi_got-" .. mark, 1)
      H.addHegMark(room, player, mark)
    end
  end,
})

Fk:loadTranslationTable {
  ["#fengsui_heg__nizi-invoke"] = "拟字：是否响应 %arg 的弃置？",
}
return nizi
