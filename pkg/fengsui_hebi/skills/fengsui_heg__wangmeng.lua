-- 梁绿珠·惘梦
-- 出牌阶段限一次，依次亮出剩余武将牌堆顶的武将牌直到出现描述带有"出牌阶段限X次"技能的武将牌，
-- 视为发动其一个"出牌阶段限X次"技能，并将此流程中亮出的所有武将牌置于剩余武将牌堆底。
local wangmeng = fk.CreateSkill {
  name = "fengsui_heg__wangmeng",
}

-- 本局惘梦每次发动已切过的武将牌，之后发动一律剔除，不再重复亮出
local REVEALED_TAG = "fengsui_heg__wangmeng_revealed"

local function getRevealedSet(room)
  return room:getTag(REVEALED_TAG) or {}
end

local function markRevealed(room, names)
  local used = getRevealedSet(room)
  for _, n in ipairs(names) do
    if n and n ~= "" and n ~= "anjiang" then
      used[n] = true
    end
  end
  room:setTag(REVEALED_TAG, used)
end

-- 某张武将牌上可由当前玩家发动的"出牌阶段限X次"技能
local function playPhaseSkills(player, generalName)
  local ret = {}
  local general = Fk.generals[generalName]
  if not general then return ret end
  local ok, names = pcall(function()
    return general:getSkillNameList()
  end)
  if not ok or not names then return ret end
  for _, name in ipairs(names) do
    local skill = Fk.skills[name]
    if skill and not player:hasSkill(name, true, true) then
      local desc = Fk:translate(":" .. name) or ""
      if desc:find("出牌阶段限.-次") then
        table.insert(ret, name)
      end
    end
  end
  return ret
end

local EFFECT_ROOT = "packages/fengsui/pkg/fengsui_effect/qml/"

-- 逐张切换展示亮出的武将牌，最后定格在命中的那张
local function playSwitchAnimation(room, names, found)
  if type(room.doSuperLightBox) ~= "function" or #names == 0 then return end
  local lv = tonumber(Fk._fengsuiEffectLevel)
  if lv == nil and type(room.getSettings) == "function" then
    lv = tonumber(room:getSettings("fengsui_effect_level"))
  end
  if lv == 0 then return end
  room:doSuperLightBox(EFFECT_ROOT .. "WangmengSwitch.qml", {
    names = names,
    found = found,
    finalName = names[#names] or "",
  })
  -- 留出切换动画的主要时间，避免技能弹窗立刻盖住画面
  room:delay(math.min(1600, 380 + #names * 280))
end

-- 从武将牌堆顶逐张亮出，跳过此前已切过的武将牌，
-- 直到找到带有"出牌阶段限X次"技能的武将牌。
-- 途中因已切过而跳过的武将牌按原顺序放回牌堆顶；
-- 此流程中亮出的所有武将牌（含命中的那张）统一置于剩余武将牌堆底。
local function revealUntilPlayGeneral(player)
  local room = player.room
  local used = getRevealedSet(room)
  local revealed = {}
  local passback = {}
  while #(room.general_pile or {}) > 0 do
    local gs = room:getNGenerals(1, "top")
    local g = gs and gs[1]
    if not g then break end
    if used[g] then
      table.insert(passback, g)
    else
      table.insert(revealed, g)
      room:sendLog{ type = "#WangmengReveal", from = player.id, arg = Fk:translate(g) }
      local skills = playPhaseSkills(player, g)
      if #skills > 0 then
        playSwitchAnimation(room, revealed, true)
        markRevealed(room, revealed)
        if #passback > 0 then room:returnToGeneralPile(passback, "top") end
        room:returnToGeneralPile(revealed, "bottom")
        return g, skills
      end
      table.insert(passback, g)
    end
  end
  if #revealed > 0 then
    playSwitchAnimation(room, revealed, false)
    markRevealed(room, revealed)
  end
  if #passback > 0 then room:returnToGeneralPile(passback, "top") end
  if #revealed > 0 then room:returnToGeneralPile(revealed, "bottom") end
  return nil
end

wangmeng:addEffect("active", {
  anim_type = "special",
  prompt = "#fengsui_heg__wangmeng",
  can_use = function(self, player)
    return player:usedSkillTimes(wangmeng.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local _, skills = revealUntilPlayGeneral(player)
    if not skills or #skills == 0 then return end

    local chosen
    if #skills == 1 then
      chosen = skills[1]
    else
      chosen = room:askToChoice(player, {
        choices = skills,
        skill_name = wangmeng.name,
        prompt = "#fengsui_heg__wangmeng-choose",
        detailed = true,
      })
    end

    if chosen and chosen ~= "" then
      local skill = Fk.skills[chosen]
      if skill then
        -- 临时授予该技能（无前缀，走引擎正常获得流程），再直接发动
        room:handleAddLoseSkills(player, chosen, nil, false)
        local ok, ret = room:askToUseActiveSkill(player, {
          skill_name = chosen,
          cancelable = true,
          prompt = "#fengsui_heg__wangmeng-use:::" .. (Fk:translate(chosen) or chosen),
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
      end
    end

  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__wangmeng"] = "惘梦",
  [":fengsui_heg__wangmeng"] = "出牌阶段限一次，你可以依次亮出剩余武将牌堆顶的武将牌直至其上出现描述带有“出牌阶段限X次”的技能，" ..

    "然后你视为发动其中一个并将此流程中亮出的所有武将牌置于剩余武将牌堆底。",

  ["#fengsui_heg__wangmeng"] = "惘梦：亮出武将牌堆顶的武将牌直至出现带有“出牌阶段限X次”技能的武将牌",
  ["#fengsui_heg__wangmeng-choose"] = "惘梦：选择一个“出牌阶段限X次”技能发动",
  ["#fengsui_heg__wangmeng-use"] = "惘梦：发动 %arg",
  ["#WangmengReveal"] = "%from 亮出了武将牌 %arg",
}

return wangmeng
