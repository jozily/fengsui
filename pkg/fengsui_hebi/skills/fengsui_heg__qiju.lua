local H = require "packages.fengsui.hegemony_util"
local qiju = fk.CreateSkill { name = "fengsui_heg__qiju", tags = { Skill.Limited } }
local function getOwner(room)
  if not room or not room.alive_players then return nil end
  return table.find(room.alive_players, function(p)
    return p:hasShownSkill(qiju.name) and H.inGeneralSkills(p, qiju.name) ~= nil and
      p:usedSkillTimes(qiju.name, Player.HistoryGame) > 0
  end)
end
qiju:addEffect("active", {card_num=0,target_num=0,can_use=function(self,p) return p:hasShownSkill(self.name) and p:usedSkillTimes(self.name, Player.HistoryGame)==0 end,card_filter=Util.FalseFunc,target_filter=Util.FalseFunc,on_use=function(self,room,effect)
 local p=effect.from;

-- 戚举是 Limited 技能，引擎在 on_use 前已自动记录 HistoryGame 使用次数；
-- 用引擎次数而非自定义 mark，朝华的重置（setSkillUseHistory 0）才能生效。

local n=H.getGeneralsRevealedNum(p);

-- 戚举新版：不再改为未确定势力，明置数相同的角色依次对明置数不同的角色用杀
local users = table.filter(room.alive_players, function(x)
  return H.getGeneralsRevealedNum(x) == n
end)
room:sortByAction(users, p)
for _, user in ipairs(users) do
  if user:isAlive() then
    -- 戚举是「使用一张【杀】」，必须是实体杀（含技能转化，如武圣把红牌
    -- 当杀）：用 askToUseCard 走正常出牌，玩家手里没有可用的杀就拿不出来。
    -- 杀的 mod_target_filter 直接读 extra_data.bypass_distances 决定是否
    -- 跳过距离判定，不会去调 targetmod 的 bypassDistancesCheck，所以这里
    -- 必须显式传 bypass_distances，否则选不到远距离目标（无距离失效）。
    local use = room:askToUseCard(user, {
      skill_name = qiju.name,
      pattern = "slash",
      prompt = "#fengsui_heg__qiju-slash", cancelable = true,
      extra_data = { bypass_distances = true },
    })
    if use then
      use.extra_data = use.extra_data or {}
      use.extra_data.bypass_distances = true
      room:useCard(use)
    end
    room:setPlayerMark(user, "fengsui_heg__qiju-turn", 1)
  end
end
end}
)
qiju:addEffect("targetmod", {
  global = true,
  mod_target_filter = function(self, player, to_select, selected, card)
    local owner = getOwner(player.room)
    return owner and H.getGeneralsRevealedNum(player) == H.getGeneralsRevealedNum(owner) and
      player:getMark("fengsui_heg__qiju-turn") == 0 and card and (card.name == "slash" or card.trueName == "slash") and
      H.getGeneralsRevealedNum(to_select) ~= H.getGeneralsRevealedNum(owner)
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    local owner = getOwner(player.room)
    return owner and H.getGeneralsRevealedNum(player) == H.getGeneralsRevealedNum(owner) and
      player:getMark("fengsui_heg__qiju-turn") == 0 and card and
      (card.name == "slash" or card.trueName == "slash") and to and
      H.getGeneralsRevealedNum(to) ~= H.getGeneralsRevealedNum(owner)
  end,
  bypass_distances = function(self, player, skill, card, to)
    local owner = getOwner(player.room)
    return owner and H.getGeneralsRevealedNum(player) == H.getGeneralsRevealedNum(owner) and
      player:getMark("fengsui_heg__qiju-turn") == 0 and card and
      (card.name == "slash" or card.trueName == "slash") and to and
      H.getGeneralsRevealedNum(to) ~= H.getGeneralsRevealedNum(owner)
  end,
})
-- 原来这里有个 fk.CardUseFinished 的 global trigger，杀用完后弹一次
-- 「是否发动戚举」并设 qiju-turn=1。但 active 的 on_use 循环里每个 user
-- 用完杀后已经设过同一个 mark，这个 trigger 纯属重复，还会在莫名其妙的
-- 时间点弹二次询问，故删除。
return qiju
