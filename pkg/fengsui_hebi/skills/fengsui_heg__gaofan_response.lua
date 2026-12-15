local H = require "packages.fengsui.hegemony_util"

local gaofanResponse = fk.CreateSkill{
  name = "fengsui_heg__gaofan_response&",
}

-- 牌名在挂载阶段由 gaofan 固化进 responsename mark：核心在客户端点击之后、
-- 服务端 handleUseCardReply 之前会清空 Fk.currentResponsePattern，故这里
-- 优先从 mark 读取，仅在 mark 不存在时回退到 pattern（客户端预览用）。
local function responseCardName(player)
  local stored = player:getMark("fengsui_heg__gaofan_responsename")
  if type(stored) == "string" and stored ~= "" then return stored end
  if not Fk.currentResponsePattern then return end
  local pattern = Exppattern:Parse(Fk.currentResponsePattern)
  return table.find(Fk:getAllCardNames("bt"), function(name)
    return pattern:match(Fk:cloneCard(name))
  end)
end

-- 新版：直接视为响应，不再与贾褒副将易位。
gaofanResponse:addEffect("viewas", {
  -- 必须声明 pattern：空串会被 Exppattern:Parse("") 解析成 0 个 matcher，
  -- 导致 skillButtonValidity 的 matchExp 恒为 false，响应按钮永远不亮。
  -- 当前要响应的牌型由挂载时固化的 responsename mark 决定，
  -- 故这里用 "." 匹配任意响应牌型。
  pattern = ".",
  prompt = "#fengsui_heg__gaofan-response",
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards > 0 then return end
    local name = responseCardName(player)
    if not name then return end
    local card = Fk:cloneCard(name)
    card.skillName = "fengsui_heg__gaofan"
    card:setMark("fengsui_heg__gaofan_owner", player:getMark("fengsui_heg__gaofan_owner"))
    card:setMark("fengsui_heg__gaofan_source", player:getMark("fengsui_heg__gaofan_source"))
    card:setMark("fengsui_heg__gaofan_counterpart", player:getMark("fengsui_heg__gaofan_counterpart"))
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local owner = room:getPlayerById(use.card:getMark("fengsui_heg__gaofan_owner"))
    if owner and not owner.dead then
      room:notifySkillInvoked(owner, "fengsui_heg__gaofan", "control")
      owner:broadcastSkillInvoke("fengsui_heg__gaofan")
    end
  end,
  after_use = function(self, player, use)
    local room = player.room
    local source = room:getPlayerById(use.card:getMark("fengsui_heg__gaofan_source"))
    if not source or source.dead then return end
    local choices = {}
    if H.hasGeneral(source, true) then
      table.insert(choices, "fengsui_heg__gaofan_transform")
    end
    if player:isAlive() then
      table.insert(choices, "fengsui_heg__gaofan_damage")
    end
    if #choices == 0 then return end
    local choice = #choices == 1 and choices[1] or room:askToChoice(source, {
      choices = choices,
      skill_name = "fengsui_heg__gaofan",
      prompt = "#fengsui_heg__gaofan-choice::" .. player.id,
    })
    if choice == "fengsui_heg__gaofan_transform" then
      if H.transformGeneral(room, source, false, false, 1, "fengsui_heg__gaofan") then return end
    end
    if player:isAlive() then
      room:damage{
        from = source,
        to = player,
        damage = 1,
        skillName = "fengsui_heg__gaofan",
      }
    end
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player)
    return player:getMark("fengsui_heg__gaofan_owner") ~= 0 and responseCardName(player) ~= nil
  end,
})

return gaofanResponse
