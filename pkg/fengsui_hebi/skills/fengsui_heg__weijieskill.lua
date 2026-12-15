local weijie = fk.CreateSkill { name = "fengsui_heg__weijieskill" }

Fk:loadTranslationTable{
  ["fengsui_heg__weijieskill"] = "诿解",
  [":fengsui_heg__weijieskill"] = "每回合限一次，当你需要使用或打出一张【杀】或【闪】时，你可以弃置一张基本牌视为使用或打出之。",
  ["#fengsui_heg__weijieskill-invoke"] = "诿解：弃置一张基本牌，视为使用或打出【杀】或【闪】",
  ["$fengsui_heg__weijieskill1"] = "败战之罪在你，休要多言！",
  ["$fengsui_heg__weijieskill2"] = "纵汝舌灿莲花，亦难逃死罪。",
}

local function basicPattern()
  return table.concat(Fk:getAllCardNames("b"), "|")
end

local function needSlashOrJink(data)
  if not data or not data.pattern then return false end
  local exp = Exppattern:Parse(data.pattern)
  return exp:matchExp("slash") or exp:matchExp("jink")
end

local weijie_spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weijie.name) and
      player:usedSkillTimes(weijie.name, Player.HistoryTurn) == 0 and
      needSlashOrJink(data) and
      #table.filter(player:getCardIds(Player.Hand), function(id)
        return Fk:getCardById(id).type == Card.TypeBasic
      end) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if not room:askToSkillInvoke(player, {
      skill_name = weijie.name, prompt = "#fengsui_heg__weijieskill-invoke",
    }) then return false end
    local ids = room:askToChooseCards(player, {
      target = player, flag = "h", min = 1, max = 1,
      pattern = basicPattern(), skill_name = weijie.name,
    })
    if #ids == 0 then return false end
    event:setCostData(self, { tos = ids })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = event:getCostData(self).tos
    room:throwCard(ids, weijie.name, player, player)
    local exp = Exppattern:Parse(data.pattern)
    local name = exp:matchExp("jink") and "jink" or "slash"
    local card = Fk:cloneCard(name)
    card.skillName = weijie.name
    card:addSubcards(ids)
    local result = { from = player, card = card }
    if event == fk.AskForCardUse then result.tos = {} end
    data.result = result
  end,
}

weijie:addEffect(fk.AskForCardUse, weijie_spec)
weijie:addEffect(fk.AskForCardResponse, weijie_spec)

return weijie
