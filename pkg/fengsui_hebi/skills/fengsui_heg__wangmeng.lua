-- 梁绿珠·惘梦
-- 出牌阶段，你可从三个描述中有"出牌阶段"且你武将牌上没有的技能中选择一个发动，
-- 若描述中不含有"易位"或"变更副将"，此技能本回合失效。
-- 技能池：当前环境所有国战武将（含官方 hegemony）现役挂载的技能。
local wangmeng = fk.CreateSkill {
  name = "fengsui_heg__wangmeng",
}

-- 收集所有国战武将现役技能（去重），只取"出牌阶段主动技"
local function buildSkillPool(player)
  local pool = {}
  local seen = {}
  for _, general in pairs(Fk.generals) do
    local ok, names = pcall(function()
      return general:getSkillNameList()
    end)
    if ok and names then
      for _, name in ipairs(names) do
        if not seen[name] then
          seen[name] = true
          local skel = Fk.skills[name]
          if skel and not player:hasSkill(name, true, true) and
            (skel:isInstanceOf(ActiveSkill) or skel:isInstanceOf(ViewAsSkill)) then
            local desc = Fk:translate(":" .. name)
            if desc:find("出牌阶段", 1, true) then
              table.insert(pool, name)
            end
          end
        end
      end
    end
  end
  return pool
end

wangmeng:addEffect("active", {
  anim_type = "special",
  prompt = "#fengsui_heg__wangmeng",
  can_use = function(self, player)
    return #buildSkillPool(player) > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local pool = buildSkillPool(player)
    if #pool == 0 then return end
    local picks = table.random(pool, math.min(3, #pool))
    if type(picks) ~= "table" then picks = { picks } end

    -- 补一份中文名供选项展示
    local choices = {}
    for _, name in ipairs(picks) do
      table.insert(choices, name)
    end
    local chosen = room:askToChoice(player, {
      choices = choices,
      skill_name = wangmeng.name,
      prompt = "#fengsui_heg__wangmeng-choose",
      detailed = true,
    })
    if not chosen or chosen == "" then return end

    local desc = Fk:translate(":" .. chosen)
    local available = desc:find("易位", 1, true) or desc:find("变更副将", 1, true)

    -- 临时授予该技能，走引擎正常发动流程
    room:handleAddLoseSkills(player, "+" .. chosen, nil, false)
    if available then
      room:askToUseActiveSkill(player, {
        skill_name = chosen,
        cancelable = true,
        prompt = "#fengsui_heg__wangmeng-use:::" .. Fk:translate(chosen),
      })
    else
      -- 描述不含易位/变更副将：此技能本回合失效，仅提示不实际发动
      room:sendLog{
        type = "#WangmengInvalid",
        from = player.id,
        arg = chosen,
      }
    end
    room:handleAddLoseSkills(player, "-" .. chosen, nil, false)
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__wangmeng"] = "惘梦",
  [":fengsui_heg__wangmeng"] = "出牌阶段，你可从三个描述中有“出牌阶段”且你武将牌上没有的技能中选择一个发动，若描述中不含有“易位”或“变更副将”，此技能本回合失效。",
  ["#fengsui_heg__wangmeng"] = "惘梦：从三个技能中选择一个发动",
  ["#fengsui_heg__wangmeng-choose"] = "惘梦：选择一个技能发动（含“易位”或“变更副将”的技能可正常发动）",
  ["#fengsui_heg__wangmeng-use"] = "惘梦：发动 %arg",
  ["#WangmengInvalid"] = "%from 借来的技能不含“易位”或“变更副将”，于本回合失效",
}

return wangmeng
