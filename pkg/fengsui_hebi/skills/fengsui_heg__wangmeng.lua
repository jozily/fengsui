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
    return player:getMark("fengsui_heg__wangmeng-invalid-turn") == 0 and
      #buildSkillPool(player) > 0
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
    local invalid_after = not (desc:find("易位", 1, true) or desc:find("变更副将", 1, true))

    local skill = Fk.skills[chosen]
    if not skill then return end

    -- 临时授予该技能（无前缀，走引擎正常获得流程），再直接发动
    room:handleAddLoseSkills(player, chosen, nil, false)
    local ok, ret = room:askToUseActiveSkill(player, {
      skill_name = chosen,
      cancelable = true,
      prompt = "#fengsui_heg__wangmeng-use:::" .. Fk:translate(chosen),
    })
    if ok and ret and skill:isInstanceOf(ViewAsSkill) and ret.cards and #ret.cards > 0 then
      -- askToUseActiveSkill 对视作技只回传选牌与目标，需要自行生成转化牌并使用
      local vcard = skill:viewAs(player, ret.cards)
      if vcard then
        pcall(function()
          room:useCard({
            from = player,
            tos = ret.targets or {},
            card = vcard,
          })
        end)
      end
    end
    room:handleAddLoseSkills(player, "-" .. chosen, nil, false)

    -- 所选技能描述不含“易位”或“变更副将”：惘梦本回合失效
    if invalid_after then
      room:setPlayerMark(player, "fengsui_heg__wangmeng-invalid-turn", 1)
      room:sendLog{
        type = "#WangmengInvalid",
        from = player.id,
        arg = chosen,
      }
    end
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__wangmeng"] = "惘梦",
  [":fengsui_heg__wangmeng"] = "出牌阶段，你可从三个描述中有“出牌阶段”且你武将牌上没有的技能中选择一个发动，若描述中不含有“易位”或“变更副将”，此技能本回合失效。",
  ["#fengsui_heg__wangmeng"] = "惘梦：从三个技能中选择一个发动",
  ["#fengsui_heg__wangmeng-choose"] = "惘梦：选择一个技能发动（含“易位”或“变更副将”的技能可正常发动）",
  ["#fengsui_heg__wangmeng-use"] = "惘梦：发动 %arg",
  ["#WangmengInvalid"] = "%from 所选技能描述不含“易位”或“变更副将”，“惘梦”本回合失效",
}

return wangmeng
